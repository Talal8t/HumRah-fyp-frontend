import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyp/helpers/route_corridor_validator.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/Screens/Driver/driver_vehicle_seats.dart';

import 'package:fyp/helpers/route_setup_helper.dart';

import 'package:fyp/models/place_result.dart';
import 'package:fyp/models/ride_draft.dart';
import 'package:fyp/models/road_route.dart';
import 'package:fyp/models/stopover.dart';

import 'package:fyp/theme/app_colors.dart';

import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/location_picker.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/stopoversheet.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRouteStopoversScreen extends StatefulWidget {
  // Driver Home se received addresses
  final String pickupText;
  final String destinationText;

  // Driver Home se received coordinates
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  // Parent screen navigation ko handle kar sakti hai
  final ValueChanged<RideDraft>? onContinue;
  final RideDraft? initialDraft;

  const DriverRouteStopoversScreen({
    super.key,
    required this.pickupText,
    required this.destinationText,
    this.pickupPoint,
    this.destinationPoint,
    this.onContinue,
    this.initialDraft,
  });

  @override
  State<DriverRouteStopoversScreen> createState() =>
      _DriverRouteStopoversScreenState();
}

class _DriverRouteStopoversScreenState
    extends State<DriverRouteStopoversScreen> {
  // ===========================================
  // 1. SERVICES AND STATE
  // ===========================================

  final RouteSetupHelper _routeHelper = RouteSetupHelper();

  late final TextEditingController pickupController;
  late final TextEditingController destinationController;

  LatLng? pickupPoint;
  LatLng? destinationPoint;

  final List<Stopover> stopovers = [];

  // Current fastest calculated route
  RoadRoute? _bestRoute;
  // Original pickup -> destination road route.
  // Stopovers is route ko expand nahi kar sakte.
  RoadRoute? _baseRoute;
  bool _isCalculatingRoute = false;
  bool _isContinuing = false;

  String? _routeError;

  // Async requests invalidate karne ke liye
  int _routeVersion = 0;
  int _formVersion = 0;

  bool get canContinue {
    return pickupPoint != null &&
        destinationPoint != null &&
        _bestRoute != null &&
        !_isCalculatingRoute &&
        !_isContinuing;
  }

  // ===========================================
  // 2. LIFECYCLE
  // ===========================================

  @override
  void initState() {
    super.initState();
    stopovers.addAll(widget.initialDraft?.stopovers ?? const []);

    // Driver Home se address text receive karo
    pickupController = TextEditingController(text: widget.pickupText);

    destinationController = TextEditingController(text: widget.destinationText);

    // Driver Home se coordinates receive karo
    pickupPoint = widget.pickupPoint;
    destinationPoint = widget.destinationPoint;

    // Initial coordinates available hon to
    // screen render hone ke baad route calculate karo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_prepareInitialRoute());
      }
    });
  }

  @override
  void dispose() {
    // Pending routing responses invalidate karo
    ++_routeVersion;
    ++_formVersion;

    _routeHelper.dispose();

    pickupController.dispose();
    destinationController.dispose();

    super.dispose();
  }

  // ===========================================
  // 3. SHOW MESSAGE
  // ===========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driverroutestopover.dart:143',
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ===========================================
  // 4. CLEAR OLD ROUTE
  // ===========================================

  void _invalidateRoute({bool clearBaseRoute = false}) {
    ++_routeVersion;

    // Calculated journey route remove karo.
    _bestRoute = null;
    _routeError = null;
    _isCalculatingRoute = false;

    // Sirf pickup ya destination change hone par
    // original route bhi invalidate hogi.
    if (clearBaseRoute) {
      _baseRoute = null;
    }
  }
  // ===========================================
  // 5. PICKUP / DESTINATION LOCATION PICKER
  // ===========================================

  Future<void> _pickLocation({required bool isPickup}) async {
    final currentPoint = isPickup ? pickupPoint : destinationPoint;

    final currentText = isPickup
        ? pickupController.text
        : destinationController.text;

    // Existing selected point picker mein preserve
    final existingPlace = currentPoint == null
        ? null
        : PlaceResult(
            address: currentText,
            point: currentPoint,
            source: 'existing',
          );

    // Reusable search + map picker open karo
    final result = await Navigator.push<PlaceResult>(
      context,

      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          title: isPickup ? 'Select Pickup Location' : 'Select Destination',

          initialQuery: currentText,
          initialPlace: existingPlace,
        ),
      ),
    );

    // Back press kiya ya selection cancel ki?
    if (!mounted || result == null) return;

    setState(() {
      ++_formVersion;

      if (isPickup) {
        pickupController.text = result.address;
        pickupPoint = result.point;
      } else {
        destinationController.text = result.address;
        destinationPoint = result.point;
      }

      // Pickup/destination change hui,
      // is liye original route bhi nayi banegi.
      _invalidateRoute(clearBaseRoute: true);
    });

    debugPrint(
      '${isPickup ? "Pickup" : "Destination"} '
      'provider: ${result.source}',
    );

    // Dono coordinates mil jayein to
    // fastest road route automatically calculate
    unawaited(_refreshRoute());
  }

  // ===========================================
  // 6. CALCULATE FASTEST ROAD ROUTE
  // ===========================================

  Future<RoadRoute?> _refreshRoute() async {
    // Har request ko unique version do.
    final version = ++_routeVersion;

    final pickup = pickupPoint;
    final destination = destinationPoint;

    if (pickup == null || destination == null) {
      if (mounted) {
        setState(() {
          _bestRoute = null;
          _baseRoute = null;
          _isCalculatingRoute = false;
          _routeError = 'Select valid pickup and destination';
        });
      }

      return null;
    }

    setState(() {
      _isCalculatingRoute = true;
      _bestRoute = null;
      _routeError = null;
    });

    try {
      // =====================================
      // FIRST: ORIGINAL ROUTE WITHOUT STOPS
      // =====================================

      RoadRoute? originalRoute = _baseRoute;

      originalRoute ??= await _routeHelper.calculateBestRoute(
        pickup: pickup,
        destination: destination,

        // No stopovers: original route only
        stopovers: const <Stopover>[],
      );

      if (!mounted || version != _routeVersion) {
        return null;
      }

      // Actual road geometry zaroori hai.
      if (originalRoute == null || originalRoute.points.length < 2) {
        setState(() {
          _baseRoute = null;
          _bestRoute = null;
          _isCalculatingRoute = false;
          _routeError = 'Original road route unavailable';
        });

        return null;
      }

      // Original route preserve karo.
      final baseline = originalRoute;

      // =====================================
      // VALIDATE ALL EXISTING STOPOVERS
      // =====================================

      // Agar pickup/destination change ki hui hai,
      // purane stopovers ab outside 500m ho sakte hain.
      final invalidStops = stopovers.where((stop) {
        return !RouteCorridorValidator.isAllowed(
          point: stop.point,
          routePoints: baseline.points,
        );
      }).toList();

      if (invalidStops.isNotEmpty) {
        setState(() {
          _baseRoute = baseline;
          _bestRoute = null;
          _isCalculatingRoute = false;

          _routeError =
              '${invalidStops.length} stopover(s) '
              'are more than 500m from your route. '
              'Edit or remove them.';
        });

        return null;
      }

      // =====================================
      // SECOND: ROUTE THROUGH STOPOVERS
      // =====================================

      final RoadRoute? journeyRoute;

      if (stopovers.isEmpty) {
        // Stops nahi hain to baseline reuse karo.
        journeyRoute = baseline;
      } else {
        // Stops hain to unke through road route lo.
        journeyRoute = await _routeHelper.calculateBestRoute(
          pickup: pickup,
          destination: destination,
          stopovers: List<Stopover>.of(stopovers),
        );
      }

      if (!mounted || version != _routeVersion) {
        return null;
      }

      setState(() {
        // Original route 500m constraint ke liye
        _baseRoute = baseline;

        // Final route map aur RideDraft ke liye
        _bestRoute = journeyRoute;

        _isCalculatingRoute = false;

        if (journeyRoute == null || journeyRoute.points.length < 2) {
          _bestRoute = null;
          _routeError = 'Unable to route through stopovers';
        }
      });

      if (_bestRoute != null) {
        debugPrint(
          'Original route: '
          '${baseline.distanceKm.toStringAsFixed(2)} km',
        );

        debugPrint(
          'Journey route: '
          '${_bestRoute!.distanceKm.toStringAsFixed(2)} km',
        );
      }

      return _bestRoute;
    } catch (error) {
      if (!mounted || version != _routeVersion) {
        return null;
      }

      debugPrint('Route calculation failed: $error');

      setState(() {
        _bestRoute = null;
        _isCalculatingRoute = false;
        _routeError = error is ApiException
            ? error.message
            : 'Unable to contact the routing service. Please retry.';
      });

      return null;
    }
  }

  Future<void> _prepareInitialRoute() async {
    final version = _formVersion;

    // Existing point ho to use karo,
    // warna Native/Geoapify se resolve karo.
    final pickup = pickupPoint ?? await _resolveMissingPoint(pickupController);

    if (!mounted || version != _formVersion) {
      return;
    }

    final destination =
        destinationPoint ?? await _resolveMissingPoint(destinationController);

    if (!mounted || version != _formVersion) {
      return;
    }

    if (pickup == null || destination == null) {
      setState(() {
        _routeError = 'Select valid pickup and destination';
      });
      return;
    }

    setState(() {
      pickupPoint = pickup;
      destinationPoint = destination;
    });

    // Base route + journey route calculate karo.
    await _refreshRoute();
  }

  // ===========================================
  // 7. ADD / EDIT STOPOVER
  // ===========================================

  Future<void> openStopoverSheet({int? editIndex}) async {
    final originalRoute = _baseRoute;

    // Jab tak original road route nahi milti,
    // driver ko stopover selection allow nahi.
    if (originalRoute == null || originalRoute.points.length < 2) {
      showMessage('Please wait until the road route is loaded');
      return;
    }

    if (editIndex != null && (editIndex < 0 || editIndex >= stopovers.length)) {
      return;
    }

    final result = await showModalBottomSheet<Stopover>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,

      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),

          child: FractionallySizedBox(
            heightFactor: 0.86,

            child: StopoverSheet(
              pickupPoint: pickupPoint,
              destinationPoint: destinationPoint,

              // MOST IMPORTANT:
              // Full ORIGINAL road route pass karo.
              routePoints: List<LatLng>.of(originalRoute.points),

              // Edit karte waqt current stop
              // duplicate validation se exclude.
              otherStops: [
                for (int i = 0; i < stopovers.length; i++)
                  if (i != editIndex) stopovers[i],
              ],

              initialStopover: editIndex == null ? null : stopovers[editIndex],
            ),
          ),
        );
      },
    );

    if (!mounted || result == null) return;

    // Parent par bhi defensive 500m validation.
    if (!RouteCorridorValidator.isAllowed(
      point: result.point,
      routePoints: originalRoute.points,
    )) {
      showMessage('Stopover must be within 500m of the route');
      return;
    }

    setState(() {
      ++_formVersion;

      if (editIndex == null) {
        stopovers.add(result);
      } else {
        stopovers[editIndex] = result;
      }

      // Baseline preserve rahegi.
      _invalidateRoute();
    });

    // Stopover ke through final route recalculate.
    unawaited(_refreshRoute());
  }

  // ===========================================
  // 8. REORDER STOPOVERS
  // ===========================================

  void moveStopover(int from, int to) {
    if (from < 0 ||
        from >= stopovers.length ||
        to < 0 ||
        to >= stopovers.length) {
      return;
    }

    setState(() {
      ++_formVersion;

      final stop = stopovers.removeAt(from);
      stopovers.insert(to, stop);

      _invalidateRoute();
    });

    // New stop order ke mutabiq route
    unawaited(_refreshRoute());
  }

  // ===========================================
  // 9. DELETE STOPOVER
  // ===========================================

  Future<void> deleteStopover(int index) async {
    if (index < 0 || index >= stopovers.length) {
      return;
    }

    final stopName = stopovers[index].name;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove stopover?'),

          content: Text('Remove $stopName from this journey?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    // Index invalid ho gaya ho to protect karo
    if (index >= stopovers.length) return;

    setState(() {
      ++_formVersion;

      stopovers.removeAt(index);

      _invalidateRoute();
    });

    unawaited(_refreshRoute());
  }

  // ===========================================
  // 10. OPEN FULLSCREEN ROUTE MAP
  // ===========================================

  void openExpandedMap() {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Journey Map'),
            backgroundColor: AppColors.cream,
          ),

          body: RouteMap(
            pickupPoint: pickupPoint,
            destinationPoint: destinationPoint,

            stopovers: List<Stopover>.of(stopovers),

            routePoints: _bestRoute?.points ?? const [],
          ),
        ),
      ),
    );
  }

  // ===========================================
  // 11. RESOLVE INITIAL TEXT WITHOUT POINT
  // ===========================================

  Future<LatLng?> _resolveMissingPoint(TextEditingController controller) async {
    final text = controller.text.trim();

    if (text.isEmpty) return null;

    try {
      // Existing Native + Geoapify fallback
      final place = await _routeHelper.resolveAddress(text);

      if (!mounted || controller.text.trim() != text) {
        return null;
      }

      debugPrint('Resolved using: ${place?.source}');

      return place?.point;
    } catch (error) {
      debugPrint('Geocoding error: $error');
      return null;
    }
  }

  // ===========================================
  // 12. VALIDATE AND CONTINUE
  // ===========================================

  Future<void> _handleContinue() async {
    if (_isContinuing) return;

    if (!canContinue) {
      showMessage('Please select pickup and destination');
      return;
    }

    final formVersion = _formVersion;

    setState(() {
      _isContinuing = true;
    });

    try {
      // Pickup point existing hai to use karo,
      // warna received address resolve karo
      final pickup =
          pickupPoint ?? await _resolveMissingPoint(pickupController);

      if (!mounted || formVersion != _formVersion) {
        return;
      }

      if (pickup == null) {
        showMessage('Please select a valid pickup location');
        return;
      }

      // Destination point validate
      final destination =
          destinationPoint ?? await _resolveMissingPoint(destinationController);

      if (!mounted || formVersion != _formVersion) {
        return;
      }

      if (destination == null) {
        showMessage('Please select a valid destination');
        return;
      }

      setState(() {
        pickupPoint = pickup;
        destinationPoint = destination;
      });

      // Best route already calculated hai to reuse,
      // otherwise new road routing request karo
      final route = _bestRoute ?? await _refreshRoute();

      if (!mounted || formVersion != _formVersion) {
        return;
      }

      if (route == null) {
        showMessage(_routeError ?? 'Unable to validate road route');
        return;
      }

      // Saari location details ek object mein
      final draft = RideDraft(
        pickupText: pickupController.text.trim(),
        destinationText: destinationController.text.trim(),

        pickupPoint: pickup,
        destinationPoint: destination,

        stopovers: List<Stopover>.of(stopovers),
        selectedRoute: route,
      );

      // Driver Home callback available ho
      // to usse next navigation karwao
      if (widget.onContinue != null) {
        widget.onContinue!(draft);
      } else {
        // Direct next Figma screen
        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (_) => DriverVehicleSeatsScreen(draft: draft),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isContinuing = false;
        });
      }
    }
  }

  // ===========================================
  // 13. SEARCH-STYLE LOCATION FIELD
  // ===========================================

  Widget routeField({
    required String label,
    required Color dotColor,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return Row(
      children: [
        Icon(Icons.circle, size: 15, color: dotColor),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                label,

                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey,
                ),
              ),

              // Tap karne par real location picker
              // open hoga (Geoapify + Native + Map)
              TextField(
                controller: controller,

                readOnly: true,

                onTap: onTap,

                style: const TextStyle(fontSize: 14, color: AppColors.black),

                decoration: const InputDecoration(
                  hintText: 'Tap to search location',

                  isDense: true,

                  border: InputBorder.none,

                  contentPadding: EdgeInsets.symmetric(vertical: 8),

                  suffixIcon: Icon(Icons.search, color: AppColors.orange),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================
  // 14. STOP OVER CARD
  // ===========================================

  Widget stopoverCard(int index) {
    final stop = stopovers[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,

        border: Border.all(color: AppColors.border),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: Colors.deepPurple,

                child: Text(
                  '${index + 1}',

                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      stop.name,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${stop.point.latitude.toStringAsFixed(5)}, '
                      '${stop.point.longitude.toStringAsFixed(5)}',

                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Edit stopover',

                icon: const Icon(Icons.edit_outlined),

                onPressed: () {
                  unawaited(openStopoverSheet(editIndex: index));
                },
              ),

              IconButton(
                tooltip: 'Delete stopover',

                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),

                onPressed: () {
                  unawaited(deleteStopover(index));
                },
              ),
            ],
          ),

          if (stopovers.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,

              children: [
                const Text(
                  'Order:',

                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),

                IconButton(
                  tooltip: 'Move earlier',
                  icon: const Icon(Icons.arrow_upward, size: 19),

                  onPressed: index == 0
                      ? null
                      : () {
                          moveStopover(index, index - 1);
                        },
                ),

                IconButton(
                  tooltip: 'Move later',
                  icon: const Icon(Icons.arrow_downward, size: 19),

                  onPressed: index == stopovers.length - 1
                      ? null
                      : () {
                          moveStopover(index, index + 1);
                        },
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ===========================================
  // 15. ROUTE STATUS
  // ===========================================

  Widget _buildRouteStatus() {
    if (_isCalculatingRoute) {
      return const Text(
        'Calculating road route...',

        style: TextStyle(fontSize: 12, color: AppColors.grey),
      );
    }

    if (_routeError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _routeError!,
            style: const TextStyle(fontSize: 12, color: Colors.redAccent),
          ),
          TextButton(
            onPressed: _refreshRoute,
            child: const Text('Retry route'),
          ),
        ],
      );
    }

    final route = _bestRoute;

    if (route == null) {
      return const Text(
        'Choose valid locations to preview route',

        style: TextStyle(fontSize: 12, color: AppColors.grey),
      );
    }

    return Row(
      children: [
        const Icon(Icons.route, size: 17, color: AppColors.orange),

        const SizedBox(width: 8),

        Text(
          '${route.distanceKm.toStringAsFixed(1)} km'
          '  ·  '
          '${route.durationMinutes.toStringAsFixed(0)} min',

          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  // ===========================================
  // 16. MAIN BUILD METHOD
  // ===========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // EXISTING HUMRAH TOPBAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              child: HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: true,

                onMenuTap: () {
                  Navigator.pop(context);
                },

                onSafetyTap: () {
                  showMessage('Safety features coming later');
                },
              ),
            ),

            // SCROLLABLE MAIN CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    if (const bool.fromEnvironment('HUMRAH_DEMO'))
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Sample route preview · Fixed demonstration distance and duration. Polyline is not a calculated road route.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.orange,
                          ),
                        ),
                      ),

                    // SCREEN TITLE
                    const Text(
                      'Your route',

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // =================================
                    // PICKUP AND DESTINATION CARD
                    // =================================
                    Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(20),

                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          // PICKUP SEARCH
                          routeField(
                            label: 'PICKUP LOCATION',
                            dotColor: Colors.green,
                            controller: pickupController,

                            onTap: () {
                              unawaited(_pickLocation(isPickup: true));
                            },
                          ),

                          const Divider(height: 24),

                          // DESTINATION SEARCH
                          routeField(
                            label: 'DESTINATION',
                            dotColor: AppColors.orange,
                            controller: destinationController,

                            onTap: () {
                              unawaited(_pickLocation(isPickup: false));
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // =================================
                    // ADD STOPOVER
                    // =================================
                    TextButton.icon(
                      onPressed: () {
                        unawaited(openStopoverSheet());
                      },

                      icon: const Icon(Icons.add),

                      label: const Text('Add stopover'),

                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.orange,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // =================================
                    // MAP WITH REAL ROAD ROUTE
                    // =================================
                    SizedBox(
                      height: 244,

                      child: RouteMap(
                        pickupPoint: pickupPoint,
                        destinationPoint: destinationPoint,

                        stopovers: List<Stopover>.of(stopovers),

                        // MOST IMPORTANT:
                        // Calculated OSRM road geometry
                        routePoints: _bestRoute?.points ?? const [],

                        onExpand: openExpandedMap,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // REAL ROUTE STATUS
                    _buildRouteStatus(),

                    const SizedBox(height: 12),

                    // STOPOVER STATUS
                    Text(
                      stopovers.isEmpty
                          ? 'No stopovers added · Stops are optional'
                          : '${stopovers.length} stopover(s) · '
                                'Use arrows to change order',

                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ALL STOPOVER CARDS
                    for (int i = 0; i < stopovers.length; i++) stopoverCard(i),
                  ],
                ),
              ),
            ),

            // =====================================
            // FIXED CONTINUE BUTTON
            // =====================================
            Container(
              width: double.infinity,

              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: _isContinuing ? 'Validating route...' : 'Continue',

                height: 54,
                borderRadius: 12,

                onPressed: canContinue
                    ? () {
                        unawaited(_handleContinue());
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<RideDraft?> editDriverRoute(BuildContext context, RideDraft draft) {
  return Navigator.push<RideDraft>(
    context,
    MaterialPageRoute(
      builder: (editorContext) => DriverRouteStopoversScreen(
        pickupText: draft.pickupText,
        destinationText: draft.destinationText,
        pickupPoint: draft.pickupPoint,
        destinationPoint: draft.destinationPoint,
        initialDraft: draft,
        onContinue: (route) => Navigator.pop(
          editorContext,
          RideDraft(
            pickupText: route.pickupText,
            destinationText: route.destinationText,
            pickupPoint: route.pickupPoint,
            destinationPoint: route.destinationPoint,
            stopovers: route.stopovers,
            selectedRoute: route.selectedRoute,
            vehicleConfiguration: draft.vehicleConfiguration,
            rideDetails: draft.rideDetails,
          ),
        ),
      ),
    ),
  );
}
