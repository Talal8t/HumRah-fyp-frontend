import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/helpers/route_corridor_validator.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/theme/app_colors.dart';

class LocationPickerScreen extends StatefulWidget {
  final String title;
  final String initialQuery;
  final PlaceResult? initialPlace;

  // Stopover selection ke waqt full road geometry
  final List<LatLng> routePoints;
  final LatLng? routePickupPoint;
  final LatLng? routeDestinationPoint;

  // Sirf stopover ke liye true hoga.
  final bool restrictToRoute;
  final double maxDistanceMeters;

  const LocationPickerScreen({
    super.key,
    required this.title,
    this.initialQuery = '',
    this.initialPlace,
    this.routePoints = const [],
    this.routePickupPoint,
    this.routeDestinationPoint,
    this.restrictToRoute = false,
    this.maxDistanceMeters = 500,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final LocationService _locationService = LocationService();

  final MapController _mapController = MapController();

  late final TextEditingController _searchController;

  Timer? _searchTimer;

  List<PlaceResult> _suggestions = [];

  PlaceResult? _selectedPlace;
  RouteCorridorResult? _routeMeasurement;

  bool _mapReady = false;
  bool _isSearching = false;
  bool _isResolving = false;

  String? _error;

  int _searchVersion = 0;
  int _selectionVersion = 0;

  static const LatLng _defaultCenter = LatLng(33.5651, 73.0479);

  static const String _osmAppId = String.fromEnvironment(
    'OSM_APP_ID',
    defaultValue: 'com.example.fyp',
  );

  bool get _hasRoadRoute => widget.routePoints.length >= 2;

  // Stopover route ke 500m andar hona chahiye.
  bool get _insideCorridor {
    if (!widget.restrictToRoute) return true;

    final distance = _routeMeasurement;

    return _hasRoadRoute &&
        distance != null &&
        distance.isWithin(widget.maxDistanceMeters);
  }

  bool get _canConfirm {
    return _selectedPlace != null && !_isResolving && _insideCorridor;
  }

  @override
  void initState() {
    super.initState();

    _selectedPlace = widget.initialPlace;

    _searchController = TextEditingController(
      text: widget.initialPlace?.address ?? widget.initialQuery,
    );

    _updateCorridorMeasurement();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();

    ++_searchVersion;
    ++_selectionVersion;

    _searchController.dispose();
    _locationService.dispose();
    _mapController.dispose();

    super.dispose();
  }

  // =========================================
  // DISTANCE TO ACTUAL ROAD ROUTE
  // =========================================

  void _updateCorridorMeasurement() {
    final place = _selectedPlace;

    if (place == null || !widget.restrictToRoute) {
      _routeMeasurement = null;
      return;
    }

    _routeMeasurement = RouteCorridorValidator.measure(
      point: place.point,
      routePoints: widget.routePoints,
    );
  }

  // =========================================
  // FIT COMPLETE ROUTE ON MAP
  // =========================================

  void _fitWholeRoute() {
    if (!_mapReady) return;

    if (_hasRoadRoute) {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: widget.routePoints,
          padding: const EdgeInsets.all(45),
          maxZoom: 15,
        ),
      );

      return;
    }

    final point = _selectedPlace?.point ?? _defaultCenter;

    _mapController.move(point, 13);
  }

  // =========================================
  // AUTOCOMPLETE TEXT CHANGED
  // =========================================

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();

    final version = ++_searchVersion;
    ++_selectionVersion;

    setState(() {
      // Old selection valid nahi rahegi.
      _selectedPlace = null;
      _routeMeasurement = null;
      _suggestions = [];
      _isSearching = false;
      _isResolving = false;
      _error = null;
    });

    final query = value.trim();

    if (query.length < 3) return;

    // Debounce: har letter par API call nahi.
    _searchTimer = Timer(
      const Duration(milliseconds: 550),
      () => unawaited(_loadSuggestions(query, version)),
    );
  }

  Future<void> _loadSuggestions(String query, int version) async {
    if (!mounted || version != _searchVersion) {
      return;
    }

    setState(() => _isSearching = true);

    try {
      // Existing service: Geoapify suggestions
      final results = await _locationService.searchSuggestions(query);

      if (!mounted || version != _searchVersion) {
        return;
      }

      setState(() {
        _suggestions = results;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted || version != _searchVersion) {
        return;
      }

      debugPrint('Autocomplete failed: $error');

      setState(() {
        _suggestions = [];
        _isSearching = false;
        _error = 'Unable to load search suggestions';
      });
    }
  }

  // =========================================
  // SEARCH RESULT SELECT
  // =========================================

  void _selectPlace(PlaceResult place) {
    _searchTimer?.cancel();
    ++_searchVersion;
    ++_selectionVersion;

    setState(() {
      _selectedPlace = place;
      _searchController.text = place.address;
      _suggestions = [];
      _isSearching = false;
      _isResolving = false;
      _error = null;

      // Selected point se road route ki distance
      _updateCorridorMeasurement();
    });

    if (_mapReady) {
      if (widget.restrictToRoute) {
        // Full route frame mein rakho.
        _fitWholeRoute();
      } else {
        _mapController.move(place.point, 15);
      }
    }

    debugPrint('Selected using: ${place.source}');
  }

  // =========================================
  // MANUAL ADDRESS SEARCH
  // =========================================

  Future<void> _searchAddress() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      setState(() {
        _error = 'Enter an address to search';
      });
      return;
    }

    _searchTimer?.cancel();
    ++_searchVersion;
    final version = ++_selectionVersion;

    setState(() {
      _suggestions = [];
      _isSearching = false;
      _isResolving = true;
      _error = null;
    });

    try {
      // Native first, Geoapify fallback
      final result = await _locationService.resolveAddress(query);

      if (!mounted ||
          version != _selectionVersion ||
          _searchController.text.trim() != query) {
        return;
      }

      if (result == null) {
        setState(() {
          _isResolving = false;
          _error = 'Location not found';
        });
        return;
      }

      _selectPlace(result);
    } catch (error) {
      if (!mounted || version != _selectionVersion) {
        return;
      }

      debugPrint('Search error: $error');

      setState(() {
        _isResolving = false;
        _error = 'Address search failed';
      });
    }
  }

  // =========================================
  // MAP TAP LOCATION
  // =========================================

  Future<void> _selectMapPoint(LatLng point) async {
    _searchTimer?.cancel();
    ++_searchVersion;
    final version = ++_selectionVersion;

    final coordinateText =
        '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';

    // Map par selected location immediately show.
    setState(() {
      _selectedPlace = PlaceResult(
        address: coordinateText,
        point: point,
        source: 'map',
      );

      _searchController.text = coordinateText;
      _suggestions = [];
      _isSearching = false;
      _error = null;

      _updateCorridorMeasurement();

      // Agar 500m se bahar hai to geocoding ki
      // unnecessary request nahi bhejni.
      _isResolving = _insideCorridor;
    });

    if (!_insideCorridor) return;

    try {
      // Native reverse, Geoapify fallback
      final result = await _locationService.reverseGeocode(point);

      if (!mounted || version != _selectionVersion) {
        return;
      }

      setState(() {
        _selectedPlace = result;
        _searchController.text = result.address;
        _isResolving = false;
        _updateCorridorMeasurement();
      });
    } catch (error) {
      if (!mounted || version != _selectionVersion) {
        return;
      }

      // Reverse geocoding fail hone par bhi
      // coordinates usable rahengi.
      debugPrint('Reverse geocoding failed: $error');

      setState(() => _isResolving = false);
    }
  }

  // =========================================
  // DEVICE GPS
  // =========================================

  Future<void> _useCurrentLocation() async {
    _searchTimer?.cancel();
    ++_searchVersion;
    final version = ++_selectionVersion;

    setState(() {
      _isResolving = true;
      _error = null;
      _suggestions = [];
    });

    try {
      final point = await _locationService.getCurrentLocation();

      if (!mounted || version != _selectionVersion) {
        return;
      }

      await _selectMapPoint(point);
    } catch (error) {
      if (!mounted || version != _selectionVersion) {
        return;
      }

      debugPrint('GPS error: $error');

      setState(() {
        _isResolving = false;
        _error = 'Could not access GPS';
      });
    }
  }

  // =========================================
  // VALIDATE BEFORE RETURNING
  // =========================================

  void _confirmSelection() {
    if (!_canConfirm) return;

    Navigator.pop(context, _selectedPlace);
  }

  // =========================================
  // SEARCH SUGGESTIONS UI
  // =========================================

  Widget _buildSuggestions() {
    if (_suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 165),

      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _suggestions.length,

        separatorBuilder: (_, _) {
          return const Divider(height: 1);
        },

        itemBuilder: (context, index) {
          final place = _suggestions[index];

          return ListTile(
            dense: true,
            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.orange,
            ),
            title: Text(
              place.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => _selectPlace(place),
          );
        },
      ),
    );
  }

  // =========================================
  // FULL ROUTE MAP + SELECTED LOCATION
  // =========================================

  Widget _buildMap() {
    final measurement = _routeMeasurement;

    final selectedIsAllowed = _insideCorridor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,

              options: MapOptions(
                initialCenter: _hasRoadRoute
                    ? widget.routePoints.first
                    : (_selectedPlace?.point ?? _defaultCenter),

                initialZoom: 13,

                onMapReady: () {
                  _mapReady = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _fitWholeRoute();
                  });
                },

                // Map tap se location select hogi.
                onTap: (_, point) {
                  unawaited(_selectMapPoint(point));
                },
              ),

              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/'
                      '{z}/{x}/{y}.png',
                  userAgentPackageName: _osmAppId,
                ),

                // FULL ROAD ROUTE — straight line nahi
                if (_hasRoadRoute)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: widget.routePoints,
                        color: AppColors.orange,
                        strokeWidth: 5,
                      ),

                      // Selected stopover se closest road
                      // segment tak distance indicator
                      if (_selectedPlace != null &&
                          measurement != null &&
                          measurement.distanceMeters > 3)
                        Polyline(
                          points: [
                            _selectedPlace!.point,
                            measurement.nearestRoutePoint,
                          ],
                          color: selectedIsAllowed ? Colors.green : Colors.red,
                          strokeWidth: 2,
                        ),
                    ],
                  ),

                MarkerLayer(
                  markers: [
                    // Original pickup
                    if (widget.routePickupPoint != null)
                      Marker(
                        point: widget.routePickupPoint!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.green,
                          size: 39,
                        ),
                      ),

                    // Original destination
                    if (widget.routeDestinationPoint != null)
                      Marker(
                        point: widget.routeDestinationPoint!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: AppColors.orange,
                          size: 39,
                        ),
                      ),

                    // Current candidate stopover
                    if (_selectedPlace != null)
                      Marker(
                        point: _selectedPlace!.point,
                        width: 45,
                        height: 45,
                        child: Icon(
                          Icons.place,
                          color: selectedIsAllowed
                              ? Colors.deepPurple
                              : Colors.red,
                          size: 43,
                        ),
                      ),
                  ],
                ),

                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),

          // Route full extent dobara show karne ke liye
          Positioned(
            top: 12,
            right: 12,
            child: Material(
              elevation: 3,
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              child: IconButton(
                tooltip: 'Show full route',
                onPressed: _fitWholeRoute,
                icon: const Icon(
                  Icons.center_focus_strong,
                  color: AppColors.orange,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // 500m VALIDATION MESSAGE
  // =========================================

  Widget _buildRouteRule() {
    if (!widget.restrictToRoute) {
      return const SizedBox.shrink();
    }

    if (!_hasRoadRoute) {
      return const Text(
        'Road route unavailable. Cannot add stopover.',
        style: TextStyle(color: Colors.red),
      );
    }

    final result = _routeMeasurement;

    if (result == null) {
      return Text(
        'Select a stopover within '
        '${widget.maxDistanceMeters.toStringAsFixed(0)}m '
        'of the orange route.',
        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      );
    }

    final allowed = _insideCorridor;

    return Row(
      children: [
        Icon(
          allowed ? Icons.check_circle : Icons.error_outline,
          color: allowed ? Colors.green : Colors.red,
          size: 19,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            allowed
                ? '${result.distanceMeters.toStringAsFixed(0)}m '
                      'from route — valid stopover'
                : '${result.distanceMeters.toStringAsFixed(0)}m '
                      'from route — maximum '
                      '${widget.maxDistanceMeters.toStringAsFixed(0)}m allowed',
            style: TextStyle(
              fontSize: 12,
              color: allowed ? Colors.green : Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================
  // MAIN UI
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.black,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  unawaited(_searchAddress());
                },
                decoration: InputDecoration(
                  hintText: 'Search a place or address',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Search address',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () {
                      unawaited(_searchAddress());
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    unawaited(_useCurrentLocation());
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Use current location'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                  ),
                ),
              ),
            ),

            if (_isSearching || _isResolving)
              const LinearProgressIndicator(color: AppColors.orange),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),

            _buildSuggestions(),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMap(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRouteRule(),

                  if (_selectedPlace != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _selectedPlace!.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  // Outside 500m? Button disabled.
                  onPressed: _canConfirm ? _confirmSelection : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Use This Location'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
