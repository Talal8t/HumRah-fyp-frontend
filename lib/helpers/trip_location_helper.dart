import 'package:fyp/services/humrah_api.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/services/routing_service.dart';

// User pickup ya destination select kar raha hai
enum LocationTarget { pickup, destination }

class TripLocationHelper extends ChangeNotifier {
  // ============================================
  // 1. REUSABLE SERVICES
  // ============================================

  final LocationService _locationService = LocationService();

  final RoutingService _routingService = RoutingService();

  // ============================================
  // 2. TEXT CONTROLLERS
  // ============================================

  final TextEditingController pickupController = TextEditingController();

  final TextEditingController destinationController = TextEditingController();

  // ============================================
  // 3. LOCATION STATE
  // ============================================

  LatLng? currentLocation;
  LatLng? selectedPickup;
  LatLng? destination;

  String locationText = 'Getting your location...';

  // API errors screen par show karne ke liye
  String? lastError;

  // ============================================
  // 4. AUTOCOMPLETE STATE
  // ============================================

  Timer? _searchTimer;

  List<PlaceResult> suggestions = [];

  LocationTarget? activeSearch;

  bool isSearching = false;

  // Purane API responses ignore karne ke liye
  int _searchVersion = 0;

  // Har field ka separate revision
  int _pickupRevision = 0;
  int _destinationRevision = 0;

  // ============================================
  // 5. ROUTING STATE
  // ============================================

  List<RoadRoute> routes = [];

  int selectedRouteIndex = 0;

  bool isLoadingRoutes = false;

  String? routeError;

  int _routeVersion = 0;

  bool _disposed = false;

  // ============================================
  // 6. GETTERS
  // ============================================

  // Dono points ke coordinates available hain
  bool get hasValidLocations {
    return selectedPickup != null && destination != null;
  }

  // Selected route ka actual road path
  List<LatLng> get selectedRoutePoints {
    if (routes.isEmpty || selectedRouteIndex >= routes.length) {
      return const [];
    }

    return routes[selectedRouteIndex].points;
  }

  // Current selected route ki details
  RoadRoute? get selectedRoute {
    if (routes.isEmpty || selectedRouteIndex >= routes.length) {
      return null;
    }

    return routes[selectedRouteIndex];
  }

  // Current field ka revision
  int _getRevision(LocationTarget target) {
    if (target == LocationTarget.pickup) {
      return _pickupRevision;
    }

    return _destinationRevision;
  }

  // Field change hone par uska revision update
  void _changeRevision(LocationTarget target) {
    if (target == LocationTarget.pickup) {
      _pickupRevision++;
    } else {
      _destinationRevision++;
    }
  }

  // setState ke bajaye UI listeners ko notify karo
  void _refresh() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // ============================================
  // 7. GET CURRENT GPS LOCATION
  // ============================================

  Future<void> loadCurrentLocation() async {
    try {
      lastError = null;

      final point = await _locationService.getCurrentLocation();

      if (_disposed) return;

      currentLocation = point;

      locationText =
          '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}';

      _refresh();
    } catch (error) {
      if (_disposed) return;

      lastError = 'Unable to get current location';

      locationText = lastError!;

      debugPrint('GPS error: $error');

      _refresh();
    }
  }

  // ============================================
  // 8. CLEAR PREVIOUS ROUTES
  // ============================================

  void _clearRoutes() {
    // Previous routing request ka result invalidate
    _routeVersion++;

    routes = [];
    selectedRouteIndex = 0;

    isLoadingRoutes = false;
    routeError = null;
  }

  // ============================================
  // 9. FIELD TEXT CHANGED
  // ============================================

  void onLocationChanged(String text, LocationTarget target) {
    _searchTimer?.cancel();

    final version = ++_searchVersion;

    // Is field ke pending geocoding requests invalid
    _changeRevision(target);

    // Typed text ki previous coordinates valid nahi
    if (target == LocationTarget.pickup) {
      selectedPickup = null;
    } else {
      destination = null;
    }

    activeSearch = target;
    suggestions = [];
    isSearching = false;

    _clearRoutes();
    _refresh();

    // Minimum 3 characters par autocomplete search
    if (text.trim().length < 3) return;

    _searchTimer = Timer(const Duration(milliseconds: 600), () {
      unawaited(_fetchSuggestions(text.trim(), version));
    });
  }

  // ============================================
  // 10. FETCH AUTOCOMPLETE SUGGESTIONS
  // ============================================

  Future<void> _fetchSuggestions(String query, int version) async {
    if (_disposed || version != _searchVersion) {
      return;
    }

    isSearching = true;
    _refresh();

    try {
      // Geoapify suggestions; Native backup
      final results = await _locationService.searchSuggestions(query);

      // Naye text ki wajah se old response discard
      if (_disposed || version != _searchVersion) {
        return;
      }

      suggestions = results;
      isSearching = false;

      _refresh();
    } catch (error) {
      if (_disposed || version != _searchVersion) {
        return;
      }

      suggestions = [];
      isSearching = false;

      debugPrint('Autocomplete error: $error');
      _refresh();
    }
  }

  // ============================================
  // 11. SELECT LOCATION
  // ============================================

  void selectPlace(PlaceResult place, LocationTarget target) {
    _searchTimer?.cancel();

    // Previous autocomplete response invalidate
    ++_searchVersion;

    // Previous reverse/forward lookup invalidate
    _changeRevision(target);

    if (target == LocationTarget.pickup) {
      selectedPickup = place.point;
      pickupController.text = place.address;
    } else {
      destination = place.point;
      destinationController.text = place.address;
    }

    debugPrint('Location selected using: ${place.source}');

    // Search dropdown hide karo
    activeSearch = null;
    suggestions = [];
    isSearching = false;

    lastError = null;

    _clearRoutes();
    _refresh();

    // Dono locations mil gayi hain to route calculate
    if (hasValidLocations) {
      unawaited(loadRoutes());
    }
  }

  // ============================================
  // 12. MANUAL ADDRESS -> COORDINATES
  // ============================================

  Future<bool> resolveTypedLocation(LocationTarget target) async {
    final isPickup = target == LocationTarget.pickup;

    // Already valid coordinates available
    final existingPoint = isPickup ? selectedPickup : destination;

    if (existingPoint != null) return true;

    final controller = isPickup ? pickupController : destinationController;

    final query = controller.text.trim();

    if (query.isEmpty) {
      lastError = isPickup
          ? 'Please enter pickup location'
          : 'Please enter destination';

      _refresh();
      return false;
    }

    // Request start hone ka revision save karo
    final revision = _getRevision(target);

    try {
      // Native primary, Geoapify fallback
      final result = await _locationService.resolveAddress(query);

      if (_disposed ||
          revision != _getRevision(target) ||
          controller.text.trim() != query) {
        return false;
      }

      if (result == null) {
        lastError =
            'Location not found. Select a suggestion '
            'or choose a point on the map.';

        _refresh();
        return false;
      }

      selectPlace(result, target);

      return true;
    } catch (error) {
      if (_disposed || revision != _getRevision(target)) {
        return false;
      }

      lastError = 'Unable to search location';

      debugPrint('Geocoding error: $error');

      _refresh();
      return false;
    }
  }

  // ============================================
  // 13. GPS AS PICKUP
  // ============================================

  Future<void> useCurrentLocation() async {
    if (currentLocation == null) {
      await loadCurrentLocation();
    }

    if (_disposed) return;

    final point = currentLocation;

    if (point == null) {
      lastError = 'GPS location unavailable';
      _refresh();
      return;
    }

    // Pehle actual coordinates select kar do
    selectPlace(
      PlaceResult(
        address:
            '${point.latitude.toStringAsFixed(5)}, '
            '${point.longitude.toStringAsFixed(5)}',
        point: point,
        source: 'gps',
      ),
      LocationTarget.pickup,
    );

    final revision = _getRevision(LocationTarget.pickup);

    try {
      // Coordinates ka readable address find karo
      final result = await _locationService.reverseGeocode(point);

      if (_disposed || revision != _getRevision(LocationTarget.pickup)) {
        return;
      }

      pickupController.text = result.address;

      debugPrint('Pickup reverse geocoding: ${result.source}');

      _refresh();
    } catch (error) {
      // Reverse fail hone par coordinates available
      debugPrint('Pickup reverse failed: $error');
    }
  }

  // ============================================
  // 14. MAP TAP AS DESTINATION
  // ============================================

  Future<void> selectDestinationFromMap(LatLng point) async {
    // Marker aur coordinates immediately update
    selectPlace(
      PlaceResult(
        address:
            '${point.latitude.toStringAsFixed(5)}, '
            '${point.longitude.toStringAsFixed(5)}',
        point: point,
        source: 'map',
      ),
      LocationTarget.destination,
    );

    final revision = _getRevision(LocationTarget.destination);

    try {
      final result = await _locationService.reverseGeocode(point);

      if (_disposed || revision != _getRevision(LocationTarget.destination)) {
        return;
      }

      destinationController.text = result.address;

      debugPrint(
        'Destination reverse geocoding: '
        '${result.source}',
      );

      _refresh();
    } catch (error) {
      debugPrint('Destination reverse failed: $error');
    }
  }

  // ============================================
  // 15. OSRM ROAD ROUTING
  // ============================================

  Future<void> loadRoutes() async {
    final pickup = selectedPickup;
    final dropoff = destination;

    if (pickup == null || dropoff == null) {
      return;
    }

    final version = ++_routeVersion;

    isLoadingRoutes = true;
    routeError = null;

    _refresh();

    try {
      final results = await _routingService.getRoutes(
        pickup: pickup,
        destination: dropoff,
        alternatives: true,
      );

      if (_disposed || version != _routeVersion) {
        return;
      }

      // Fastest estimated route ko first rakho
      routes = [...results]
        ..sort((a, b) {
          final timeComparison = a.durationMinutes.compareTo(b.durationMinutes);

          if (timeComparison != 0) {
            return timeComparison;
          }

          return a.distanceKm.compareTo(b.distanceKm);
        });

      selectedRouteIndex = 0;
      isLoadingRoutes = false;

      if (routes.isEmpty) {
        routeError = 'No road route found';
      }

      _refresh();
    } catch (error) {
      if (_disposed || version != _routeVersion) {
        return;
      }

      routes = [];
      selectedRouteIndex = 0;
      isLoadingRoutes = false;

      routeError = error is ApiException
          ? error.message
          : 'Unable to contact the routing service. Please retry.';

      debugPrint('Routing error: $error');

      _refresh();
    }
  }

  // ============================================
  // 16. SWITCH ALTERNATIVE ROUTES
  // ============================================

  void switchToNextRoute() {
    if (routes.length < 2) return;

    selectedRouteIndex = (selectedRouteIndex + 1) % routes.length;

    // Map automatically rebuild hoga
    _refresh();
  }

  // ============================================
  // 17. CLEANUP
  // ============================================

  @override
  void dispose() {
    _disposed = true;

    _searchTimer?.cancel();

    // Pending requests invalidate karo
    ++_searchVersion;
    ++_routeVersion;

    _locationService.dispose();
    _routingService.dispose();

    pickupController.dispose();
    destinationController.dispose();

    super.dispose();
  }
}
