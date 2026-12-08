import 'dart:async';
import 'dart:math' as math;

import 'package:fyp/models/route_result.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

// MapLibre ko alias do kyun ke dono packages mein LatLng hai
import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import 'package:fyp/services/map_style_service.dart';
import 'package:fyp/theme/app_colors.dart';

// ==========================================
// SIMPLE MAP MARKER MODEL
// ==========================================

class OfflineMapMarker {
  final LatLng point;
  // Backend se received actual road routes

  final String color;

  final String? label;

  const OfflineMapMarker({
    required this.point,
    required this.color,
    this.label,
  });
}

// ==========================================
// REUSABLE OFFLINE MAP
// ==========================================

class OfflineMap extends StatefulWidget {
  final LatLng center;
  final List<RouteOption> routes;

  // User ka selected route
  final int selectedRouteIndex;
  final double zoom;

  final List<OfflineMapMarker> markers;

  final LatLng? currentLocation;

  final ValueChanged<LatLng>? onMapTap;

  final VoidCallback? onFindLocation;

  final VoidCallback? onExpand;

  const OfflineMap({
    super.key,
    required this.center,
    this.zoom = 14,
    this.markers = const [],
    this.currentLocation,
    this.onMapTap,
    this.onFindLocation,
    this.routes = const [],
    this.selectedRouteIndex = 0,
    this.onExpand,
  });

  @override
  State<OfflineMap> createState() => _OfflineMapState();
}

class _OfflineMapState extends State<OfflineMap> {
  final MapStyleService mapStyleService = MapStyleService();
  // New route aane par complete route camera mein fit karo
  bool _fitRoutePending = true;
  // Native map controller
  ml.MapLibreMapController? _mapController;

  // Backend se received style
  String? _mapStyle;

  String? _errorMessage;

  bool _isStyleLoaded = false;

  // Duplicate marker updates prevent karo
  bool _isUpdatingMarkers = false;

  bool _markersPending = false;

  Timer? _loadingTimer;

  int _mapGeneration = 0;
  Future<void> drawRoutes(
    ml.MapLibreMapController controller,
    List<RouteOption> routes,
    int selectedIndex,
  ) async {
    // Previous route lines remove karo
    await controller.clearLines();

    if (!mounted || _mapController != controller) {
      return;
    }

    // Pehle alternative routes grey color mein draw karo
    for (int i = 0; i < routes.length; i++) {
      if (i == selectedIndex) continue;

      if (!mounted || _mapController != controller) {
        return;
      }

      await controller.addLine(
        ml.LineOptions(
          geometry: routes[i].coordinates.map(toMapLibrePoint).toList(),

          lineColor: '#9CA3AF',

          lineWidth: 4.0,

          lineOpacity: 0.8,
        ),
      );
    }

    if (selectedIndex < 0 ||
        selectedIndex >= routes.length ||
        !mounted ||
        _mapController != controller) {
      return;
    }

    // Selected route ko last mein draw karo
    // taake blue line alternatives ke upar rahe
    await controller.addLine(
      ml.LineOptions(
        geometry: routes[selectedIndex].coordinates
            .map(toMapLibrePoint)
            .toList(),

        lineColor: '#2563EB',

        lineWidth: 6.0,

        lineOpacity: 1.0,
      ),
    );
  }

  Future<void> fitRoute(
    ml.MapLibreMapController controller,
    RouteOption route,
  ) async {
    if (route.coordinates.isEmpty || !mounted || _mapController != controller) {
      return;
    }

    // Original selected markers bhi bounds mein include karo
    final points = [
      ...route.coordinates,

      // Sirf journey ke labelled markers include karo
      for (final marker in widget.markers)
        if (marker.label != null) marker.point,
    ];

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;

    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    // Route ka minimum aur maximum area calculate karo
    for (final point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);

      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    // Same-point ya zero-width bounds avoid karo
    if (maxLat - minLat < 0.0001) {
      minLat -= 0.0001;
      maxLat += 0.0001;
    }

    if (maxLng - minLng < 0.0001) {
      minLng -= 0.0001;
      maxLng += 0.0001;
    }

    final bounds = ml.LatLngBounds(
      southwest: ml.LatLng(minLat, minLng),

      northeast: ml.LatLng(maxLat, maxLng),
    );

    try {
      // Complete route ko visible map area mein fit karo
      await controller.animateCamera(
        ml.CameraUpdate.newLatLngBounds(
          bounds,

          left: 35,
          right: 35,
          top: 35,
          bottom: 35,
        ),
      );
    } catch (e) {
      debugPrint('Unable to fit route: $e');
    }
  }

  @override
  void initState() {
    super.initState();

    loadMapStyle();
  }

  // ==========================================
  // LOAD MAP STYLE FROM BACKEND
  // ==========================================

  Future<void> loadMapStyle() async {
    if (!mounted) return;

    _loadingTimer?.cancel();

    final generation = ++_mapGeneration;

    setState(() {
      _mapStyle = null;
      _mapController = null;
      _errorMessage = null;
      _isStyleLoaded = false;
    });

    try {
      // Backend ka existing HumRah style retrieve karo
      final style = await mapStyleService.getMapStyle();

      if (!mounted || generation != _mapGeneration) {
        return;
      }

      setState(() {
        _mapStyle = style;
      });

      // Agar native map initialize na ho to error dikhao
      _loadingTimer = Timer(const Duration(seconds: 30), () {
        if (mounted && generation == _mapGeneration && !_isStyleLoaded) {
          setState(() {
            _errorMessage = 'Unable to initialize offline map.';
          });
        }
      });
    } catch (e) {
      if (!mounted || generation != _mapGeneration) {
        return;
      }

      setState(() {
        _errorMessage =
            'Unable to load offline map. '
            'Check your backend connection.';
      });
    }
  }

  // ==========================================
  // CONVERT COORDINATES
  // ==========================================

  // Existing latlong2 coordinates ko MapLibre
  // coordinates mein convert karo
  ml.LatLng toMapLibrePoint(LatLng point) {
    return ml.LatLng(point.latitude, point.longitude);
  }

  // ==========================================
  // MAP STYLE LOADED
  // ==========================================

  Future<void> onStyleLoaded(int generation) async {
    if (!mounted || generation != _mapGeneration) {
      return;
    }

    _loadingTimer?.cancel();

    setState(() {
      _isStyleLoaded = true;
      _errorMessage = null;
    });

    // GPS style load hone ke dauran change hui
    // ho to latest center use karo
    await moveCamera(widget.center, zoom: widget.zoom);

    // Initial markers display karo
    await updateMarkers();
  }

  // ==========================================
  // DISPLAY ACTUAL MAP MARKERS
  // ==========================================

  Future<void> updateMarkers() async {
    _markersPending = true;

    final controller = _mapController;

    if (controller == null ||
        !_isStyleLoaded ||
        _isUpdatingMarkers ||
        !mounted) {
      return;
    }

    _isUpdatingMarkers = true;

    try {
      // Agar update ke dauran new data aaye
      // to latest markers bhi display karo
      while (mounted &&
          _isStyleLoaded &&
          _mapController == controller &&
          _markersPending) {
        _markersPending = false;
        // Current routes ka snapshot lo
        final routes = widget.routes;

        final selectedIndex = widget.selectedRouteIndex;

        final shouldFit = _fitRoutePending;

        _fitRoutePending = false;

        // Existing serialized map update mein routes bhi draw karo
        await drawRoutes(controller, routes, selectedIndex);

        if (!mounted || _mapController != controller) {
          return;
        }
        final markers = List<OfflineMapMarker>.from(widget.markers);

        // Purane markers remove karo
        await controller.clearSymbols();

        if (!mounted || _mapController != controller) {
          return;
        }

        await controller.clearCircles();

        if (!mounted || _mapController != controller) {
          return;
        }

        // Numbered labels ko visible rakho
        await controller.setSymbolTextAllowOverlap(true);

        // Har marker native map par add karo
        for (final marker in markers) {
          if (!mounted || _mapController != controller) {
            return;
          }

          await controller.addCircle(
            ml.CircleOptions(
              geometry: toMapLibrePoint(marker.point),

              circleRadius: marker.label == null ? 9.0 : 13.0,

              circleColor: marker.color,

              circleStrokeColor: '#FFFFFF',

              circleStrokeWidth: 3.0,
            ),
          );

          if (!mounted || _mapController != controller) {
            return;
          }

          // Stopover number ya marker label display karo
          if (marker.label != null) {
            await controller.addSymbol(
              ml.SymbolOptions(
                geometry: toMapLibrePoint(marker.point),

                textField: marker.label,

                fontNames: const ['Noto Sans Regular'],

                textSize: 13.0,

                textColor: '#FFFFFF',

                textAnchor: 'center',
              ),
            );
          }
        }
        // New selected route aayi hai to camera adjust karo
        if (shouldFit &&
            identical(routes, widget.routes) &&
            selectedIndex == widget.selectedRouteIndex &&
            selectedIndex >= 0 &&
            selectedIndex < routes.length) {
          await fitRoute(controller, routes[selectedIndex]);
        }
      }
    } catch (e) {
      if (mounted && _mapController == controller) {
        debugPrint('Unable to update map markers: $e');

        setState(() {
          _errorMessage = 'Unable to display map markers.';
        });
      }
    } finally {
      _isUpdatingMarkers = false;

      if (mounted &&
          _isStyleLoaded &&
          _markersPending &&
          _errorMessage == null) {
        updateMarkers();
      }
    }
  }

  // ==========================================
  // CAMERA CONTROL
  // ==========================================

  Future<void> moveCamera(LatLng point, {double? zoom}) async {
    final controller = _mapController;

    if (!_isStyleLoaded || controller == null || !mounted) {
      return;
    }

    try {
      if (zoom != null) {
        await controller.animateCamera(
          ml.CameraUpdate.newLatLngZoom(toMapLibrePoint(point), zoom),
        );
      } else {
        await controller.animateCamera(
          ml.CameraUpdate.newLatLng(toMapLibrePoint(point)),
        );
      }
    } catch (e) {
      debugPrint('Unable to move map camera: $e');
    }
  }

  // ==========================================
  // CENTER ON CURRENT GPS LOCATION
  // ==========================================

  Future<void> centerOnMyLocation() async {
    if (widget.currentLocation == null) {
      // Parent screen se GPS retrieve karwao
      widget.onFindLocation?.call();

      return;
    }

    await moveCamera(widget.currentLocation!, zoom: 15);
  }

  // ==========================================
  // PARENT WIDGET DATA UPDATE
  // ==========================================

  @override
  void didUpdateWidget(covariant OfflineMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    // New route calculate hui ya alternative select hui
    if (!identical(oldWidget.routes, widget.routes) ||
        oldWidget.selectedRouteIndex != widget.selectedRouteIndex) {
      _fitRoutePending = true;
    }

    // Lines aur markers update karo
    updateMarkers();

    // Normal location selection map mein camera move karo
    // Route preview mein camera fitRoute handle karega
    if (widget.routes.isEmpty && oldWidget.center != widget.center) {
      moveCamera(widget.center);
    }
  }

  // ==========================================
  // REUSABLE MAP CONTROL BUTTON
  // ==========================================

  Widget mapControlButton(IconData icon, VoidCallback onPressed) {
    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(12),

      elevation: 3,

      child: IconButton(
        icon: Icon(icon, size: 20),

        color: AppColors.black,

        onPressed: onPressed,
      ),
    );
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();

    _mapController = null;

    // Native map widget apna controller manage karta hai
    super.dispose();
  }

  // ==========================================
  // MAP UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final generation = _mapGeneration;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: Stack(
        fit: StackFit.expand,

        children: [
          // ==================================
          // ACTUAL NATIVE MAPLIBRE MAP
          // ==================================

          if (_mapStyle != null)
            ml.MapLibreMap(
              key: ValueKey(generation),

              // Android native map ka Virtual Display crash avoid karo.
              androidView: const ml.AndroidMapView(
                composition: ml.AndroidComposition.hybridComposition,
              ),

              styleString: _mapStyle!,

              initialCameraPosition: ml.CameraPosition(
                target: toMapLibrePoint(widget.center),

                zoom: widget.zoom,
              ),

              minMaxZoomPreference: const ml.MinMaxZoomPreference(3, 18),

              // Native compass
              compassEnabled: true,

              // Existing Geolocator se GPS use kar rahe hain
              myLocationEnabled: false,

              // Map interaction
              rotateGesturesEnabled: true,
              zoomGesturesEnabled: true,
              scrollGesturesEnabled: true,

              // Abhi normal 2D map rakho
              tiltGesturesEnabled: false,

              // POI par tap bhi coordinates select kar sake
              featureTapsTriggersMapClick: true,

              // Circle ke upar numbered label display karo
              annotationOrder: const [
                ml.AnnotationType.line,
                ml.AnnotationType.fill,
                ml.AnnotationType.circle,
                ml.AnnotationType.symbol,
              ],

              // Map controller receive karo
              onMapCreated: (controller) {
                if (mounted && generation == _mapGeneration) {
                  _mapController = controller;
                }
              },

              // Style load hone ke baad markers add karo
              onStyleLoadedCallback: () {
                onStyleLoaded(generation);
              },

              // Map tap coordinates parent ko bhejo
              onMapClick: (screenPoint, coordinates) {
                if (!_isStyleLoaded) return;

                widget.onMapTap?.call(
                  LatLng(coordinates.latitude, coordinates.longitude),
                );
              },
            ),

          // ==================================
          // LOADING STATE
          // ==================================
          if (!_isStyleLoaded && _errorMessage == null)
            Container(
              color: AppColors.cream,

              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    CircularProgressIndicator(color: AppColors.orange),

                    SizedBox(height: 10),

                    Text('Loading offline map...'),
                  ],
                ),
              ),
            ),

          // ==================================
          // ERROR STATE
          // ==================================
          if (_errorMessage != null)
            Container(
              color: AppColors.cream,

              padding: const EdgeInsets.all(16),

              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      const Icon(
                        Icons.map_outlined,

                        size: 36,

                        color: AppColors.orange,
                      ),

                      const SizedBox(height: 10),

                      Text(_errorMessage!, textAlign: TextAlign.center),

                      TextButton(
                        onPressed: loadMapStyle,

                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ==================================
          // MAP CONTROLS
          // ==================================
          if (_isStyleLoaded && _errorMessage == null)
            Positioned(
              top: 10,
              right: 10,

              child: Column(
                children: [
                  if (widget.onExpand != null) ...[
                    mapControlButton(Icons.open_in_full, widget.onExpand!),

                    const SizedBox(height: 8),
                  ],

                  if (widget.onFindLocation != null ||
                      widget.currentLocation != null)
                    mapControlButton(Icons.my_location, centerOnMyLocation),
                ],
              ),
            ),

          // ==================================
          // VISIBLE MAP ATTRIBUTION
          // ==================================
          if (_isStyleLoaded && _errorMessage == null)
            Positioned(
              bottom: 5,
              left: 5,

              child: Container(
                padding: const EdgeInsets.all(4),

                color: Colors.white.withValues(alpha: 0.85),

                child: const Text(
                  '© OpenMapTiles\n'
                  '© OpenStreetMap contributors',

                  style: TextStyle(fontSize: 9, color: Colors.black87),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
