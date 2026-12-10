import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/models/routing_limits.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/models/group_ride_plan.dart';
import 'package:fyp/models/route_result.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/Screens/Driver/drivervehicleseats.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/stopoversheet.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/routing_service.dart';
import 'package:fyp/services/location_service.dart';

class DriverRouteStopoversScreen extends StatefulWidget {
  final String pickupText;
  final String destinationText;

  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  // Saved route ke ordered stopovers
  final List<Stopover> initialStopovers;

  // Original authenticated session
  final String? expectedSessionId;
  final GroupRidePlan? groupPlan;

  const DriverRouteStopoversScreen({
    super.key,
    this.groupPlan,
    required this.pickupText,
    required this.destinationText,
    this.pickupPoint,
    this.destinationPoint,
    this.initialStopovers = const [],
    this.expectedSessionId,
  });

  @override
  State<DriverRouteStopoversScreen> createState() =>
      _DriverRouteStopoversScreenState();
}

class _DriverRouteStopoversScreenState
    extends State<DriverRouteStopoversScreen> {
  // Saved stops abhi backend se validate nahi huay
  final List<Stopover> pendingSavedStops = [];

  String? routeSessionId;

  bool sessionInvalid = false;
  // =====================================
  // API SERVICES
  // =====================================

  final api = ApiService();

  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final routingService = RoutingService(protectedApi: protectedApi);

  late final locationService = LocationService(protectedApi: protectedApi);

  // =====================================
  // LOCATION CONTROLLERS
  // =====================================

  late final TextEditingController pickupController;
  late final TextEditingController destinationController;

  LatLng? pickupPoint;
  LatLng? destinationPoint;

  // User ke tamam ordered stopovers
  final List<Stopover> stopovers = [];

  // =====================================
  // ROUTING STATE
  // =====================================
  // Backend se actual routing limits
  RoutingLimits? routingLimits;

  // Stopovers add karne se pehle original routes
  RouteResult? _originalRouteResult;

  // Driver ki selected original alternative
  int baselineRouteIndex = 0;

  // Passenger pickup/drop-off ke liye extra driving
  double driverDetourKm = 0;

  // Main map se stopover selection mode
  bool isAddingStopover = false;
  // Backend se received routing response
  RouteResult? _routeResult;

  // Currently selected alternative ka index
  int _selectedRouteIndex = 0;

  // Routing API loading status
  bool _isLoadingRoutes = false;

  // Routing API error
  String? _routeError;

  // Purane routing responses ignore karne ke liye
  int _routeRequestVersion = 0;

  // Duplicate stopover dialogs prevent karo
  bool _isStopoverDialogOpen = false;

  // =====================================
  // GETTERS
  // =====================================

  // Backend se received available routes
  List<RouteOption> get routes {
    return _routeResult?.routes ?? const [];
  }

  // Currently selected route
  RouteOption? get selectedRoute {
    if (_selectedRouteIndex < 0 || _selectedRouteIndex >= routes.length) {
      return null;
    }

    return routes[_selectedRouteIndex];
  }

  // Valid locations aur route available hona zaroori hai
  bool get canContinue {
    return !sessionInvalid &&
        pendingSavedStops.isEmpty &&
        pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty &&
        pickupPoint != null &&
        destinationPoint != null &&
        selectedRoute != null &&
        routingLimits != null &&
        !_isLoadingRoutes &&
        !_isStopoverDialogOpen &&
        !isAddingStopover &&
        _routeError == null &&
        driverDetourKm >= 0 &&
        driverDetourKm <= routingLimits!.maximumDriverDetourKm;
  }

  // =====================================
  // INITIALIZATION
  // =====================================

  @override
  void initState() {
    super.initState();

    pickupController = TextEditingController(text: widget.pickupText);

    destinationController = TextEditingController(text: widget.destinationText);

    pickupPoint = widget.pickupPoint;

    destinationPoint = widget.destinationPoint;

    routeSessionId = widget.expectedSessionId;

    // Saved stops ki temporary copy banao
    pendingSavedStops.addAll(widget.initialStopovers);

    // Pehle original route calculate karo
    loadRoutes();
  }

  @override
  void dispose() {
    // Pending routing responses invalidate karo
    _routeRequestVersion++;

    pickupController.dispose();

    destinationController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // =====================================
  // SESSION VERIFICATION
  // =====================================

  // Session change ho to purani private route data clear karo
  void invalidateRouteSession() {
    if (!mounted) return;

    _routeRequestVersion++;

    setState(() {
      sessionInvalid = true;
      pickupController.clear();
      destinationController.clear();
      pickupPoint = null;
      destinationPoint = null;
      pendingSavedStops.clear();
      stopovers.clear();
      routingLimits = null;
      _routeResult = null;
      _originalRouteResult = null;
      isAddingStopover = false;
      _isLoadingRoutes = false;
      _routeError = 'Session unavailable.';
    });
  }

  Future<bool> verifyRouteSession() async {
    if (!mounted || sessionInvalid) return false;

    try {
      final id = await session.getSessionId();

      if (!mounted || sessionInvalid) return false;

      if (id == null || (routeSessionId != null && routeSessionId != id)) {
        throw SessionChangedException();
      }

      routeSessionId = id;
      return true;
    } catch (_) {
      invalidateRouteSession();
      return false;
    }
  }

  // =====================================
  // LOAD ACTUAL OSRM ROUTES
  // =====================================

  Future<void> loadRoutes() async {
    if (!mounted ||
        sessionInvalid ||
        _isLoadingRoutes ||
        stopovers.isNotEmpty) {
      return;
    }

    final version = ++_routeRequestVersion;

    final pickup = pickupPoint;
    final destination = destinationPoint;

    // Saved stopovers ki temporary copy
    final candidateStops = List<Stopover>.of(pendingSavedStops);

    setState(() {
      _isLoadingRoutes = true;
      _routeError = null;

      _routeResult = null;
      _originalRouteResult = null;

      _selectedRouteIndex = 0;
      baselineRouteIndex = 0;
    });

    if (pickup == null || destination == null) {
      setState(() {
        _isLoadingRoutes = false;

        _routeError = 'Select valid pickup and destination.';
      });

      return;
    }

    try {
      // API requests se pehle session verify karo
      if (!await verifyRouteSession()) return;

      if (!mounted || version != _routeRequestVersion) {
        return;
      }

      if (candidateStops.length > 5) {
        throw StateError('Maximum five stopovers are allowed.');
      }

      // =====================================
      // TEMPORARY API RESULTS
      // =====================================

      late RoutingLimits limits;

      late RouteResult originalResult;

      // Backend routing limits retrieve karo
      Future<void> fetchLimits() async {
        limits = await routingService.getLimits();
      }

      // Original route alternatives retrieve karo
      Future<void> fetchOriginalRoutes() async {
        originalResult = await routingService.getRoutes(
          pickup: pickup,

          destination: destination,

          includeAlternatives: true,
        );
      }

      // =====================================
      // CONCURRENT EXECUTION
      // =====================================

      await Future.wait<void>([fetchLimits(), fetchOriginalRoutes()]);

      if (!await verifyRouteSession()) return;

      if (!mounted || version != _routeRequestVersion) {
        return;
      }

      if (originalResult.routes.isEmpty) {
        throw StateError('No suitable original route found.');
      }

      // Original recommended route ka backend index
      final selectedBaseline = originalResult.routes.first.routeIndex;

      // Default mein original route use karo
      RouteResult finalResult = originalResult;

      // =====================================
      // VALIDATE SAVED STOPOVERS
      // =====================================

      if (candidateStops.isNotEmpty) {
        finalResult = await routingService.getRoutes(
          pickup: pickup,

          destination: destination,

          // Saved stops ka original order preserve karo
          stopovers: candidateStops.map((stop) {
            return stop.point;
          }).toList(),

          includeAlternatives: false,

          baselineRouteIndex: selectedBaseline,
        );

        if (!await verifyRouteSession()) return;

        if (!mounted || version != _routeRequestVersion) {
          return;
        }

        if (finalResult.routes.isEmpty) {
          throw StateError('Unable to calculate route with saved stopovers.');
        }
      }

      // =====================================
      // UPDATE CONFIRMED ROUTE
      // =====================================

      setState(() {
        // Original alternatives separately preserve karo
        _originalRouteResult = originalResult;

        // Final validated route
        _routeResult = finalResult;

        baselineRouteIndex = selectedBaseline;

        _selectedRouteIndex = 0;

        // Backend approval ke baad stops confirm karo
        stopovers.clear();

        stopovers.addAll(candidateStops);

        // Pending list ab required nahi
        pendingSavedStops.clear();

        if (routingLimits == null) {
          driverDetourKm = limits.defaultDriverDetourKm;
        }

        driverDetourKm = driverDetourKm
            .clamp(0.0, limits.maximumDriverDetourKm)
            .toDouble();

        routingLimits = limits;

        _routeError = null;
      });
    } on SessionChangedException {
      invalidateRouteSession();
    } on StateError catch (e) {
      if (e is ApiResponseException && e.statusCode == 401) {
        invalidateRouteSession();
        return;
      }
      if (!await verifyRouteSession()) return;

      if (!mounted || version != _routeRequestVersion) {
        return;
      }

      setState(() {
        _routeError = candidateStops.isNotEmpty
            ? 'Unable to load saved route: ${e.message}'
            : e.message.toString();
      });
    } catch (_) {
      if (!await verifyRouteSession()) return;

      if (!mounted || version != _routeRequestVersion) {
        return;
      }

      setState(() {
        _routeError = candidateStops.isNotEmpty
            ? 'Unable to validate saved stopovers. '
                  'Retry or go back and edit the saved route.'
            : 'Unable to load journey routes.';
      });
    } finally {
      if (mounted && version == _routeRequestVersion) {
        setState(() {
          _isLoadingRoutes = false;
        });
      }
    }
  }

  // =====================================
  // SELECT ALTERNATIVE ROUTE
  // =====================================

  void selectRoute(int index) {
    if (_isLoadingRoutes ||
        _isStopoverDialogOpen ||
        isAddingStopover ||
        index < 0 ||
        index >= routes.length) {
      return;
    }

    // Stopovers add hone ke baad original baseline lock hai
    if (stopovers.isNotEmpty) return;

    setState(() {
      _selectedRouteIndex = index;

      // List index aur actual backend routeIndex alag hain
      baselineRouteIndex = routes[index].routeIndex;
    });
  }

  // =====================================
  // ADD OR EDIT STOPOVER
  // =====================================

  Future<void> openStopoverSheet({int? editIndex}) async {
    if (widget.groupPlan != null) return;
    // Duplicate bottom sheet open na ho
    if (_isStopoverDialogOpen ||
        _isLoadingRoutes ||
        isAddingStopover ||
        selectedRoute == null) {
      return;
    }
    // Backend maximum five stopovers allow karta hai
    if (editIndex == null && stopovers.length >= 5) {
      showMessage('Maximum five stopovers are allowed.');

      return;
    }

    // Edit index validate karo
    if (editIndex != null && (editIndex < 0 || editIndex >= stopovers.length)) {
      return;
    }

    setState(() {
      _isStopoverDialogOpen = true;
    });

    try {
      if (!await verifyRouteSession()) return;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      // Current selected road route hasil karo.
      final route = selectedRoute;
      final pickup = pickupPoint;
      final destination = destinationPoint;

      if (route == null || pickup == null || destination == null) return;

      // Sheet ki calculation confirmed stops ko change nahi karegi.
      final originalStops = List<Stopover>.of(stopovers);
      final baseline = baselineRouteIndex;
      final version = _routeRequestVersion;
      RouteResult? confirmedPreview;

      List<Stopover> candidateStops(Stopover stop) {
        final candidates = List<Stopover>.of(originalStops);
        if (editIndex == null) {
          candidates.add(stop);
        } else {
          candidates[editIndex] = stop;
        }
        return candidates;
      }

      // Existing protected routing service se temporary preview lo.
      Future<RouteResult> previewRoute(LatLng point) async {
        if (!await verifyRouteSession() ||
            !mounted ||
            !_isStopoverDialogOpen ||
            version != _routeRequestVersion) {
          throw SessionChangedException();
        }

        final candidates = candidateStops(Stopover(name: '', point: point));
        try {
          final result = await routingService.getRoutes(
            pickup: pickup,
            destination: destination,
            stopovers: candidates.map((stop) => stop.point).toList(),
            includeAlternatives: false,
            baselineRouteIndex: baseline,
          );

          if (!await verifyRouteSession() ||
              !mounted ||
              !_isStopoverDialogOpen ||
              version != _routeRequestVersion) {
            throw SessionChangedException();
          }
          return result;
        } catch (_) {
          if (!await verifyRouteSession()) {
            throw SessionChangedException();
          }
          rethrow;
        }
      }

      final Stopover? result = await showModalBottomSheet<Stopover>(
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
                // Existing location service reuse karo
                locationService: locationService,

                pickupPoint: pickup,

                destinationPoint: destination,
                // Selected route stopover map par bhi dikhao.
                routes: [route],
                previewRoute: previewRoute,
                onPreviewConfirmed: (result) {
                  confirmedPreview = result;
                },
                // Edit hone wali stop duplicate na dikhao
                otherStops: [
                  for (int i = 0; i < originalStops.length; i++)
                    if (i != editIndex) originalStops[i],
                ],

                initialStopover: editIndex == null
                    ? null
                    : originalStops[editIndex],
              ),
            ),
          );
        },
      );

      // Cancel par confirmed journey unchanged rahegi.
      if (!mounted || result == null) return;
      if (!await verifyRouteSession()) return;
      if (!mounted ||
          version != _routeRequestVersion ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final preview = confirmedPreview;
      if (preview == null || preview.routes.isEmpty) {
        showMessage('Please preview your stopover again.');
        return;
      }

      // Wohi backend-validated route commit karo jo sheet mein dikhayi thi.
      // Doosri routing request ki zaroorat nahi.
      final candidates = candidateStops(result);
      setState(() {
        stopovers.clear();
        stopovers.addAll(candidates);
        _routeResult = preview;
        _selectedRouteIndex = 0;
        _routeError = null;
        _routeRequestVersion++;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isStopoverDialogOpen = false;
        });
      }
    }
  }

  // =====================================
  // CHANGE STOPOVER ORDER
  // =====================================

  Future<void> moveStopover(int from, int to) async {
    if (widget.groupPlan != null) return;
    if (_isLoadingRoutes ||
        _isStopoverDialogOpen ||
        isAddingStopover ||
        from < 0 ||
        from >= stopovers.length ||
        to < 0 ||
        to >= stopovers.length ||
        from == to) {
      return;
    }

    // Confirmed stopovers directly modify nahi karne
    final candidateStops = List<Stopover>.of(stopovers);

    final stop = candidateStops.removeAt(from);

    candidateStops.insert(to, stop);

    // New order bhi backend policy se validate hoga
    await applyStopovers(candidateStops);
  }

  // =====================================
  // DELETE STOPOVER
  // =====================================

  Future<void> deleteStopover(int index) async {
    if (widget.groupPlan != null) return;
    if (_isStopoverDialogOpen ||
        _isLoadingRoutes ||
        isAddingStopover ||
        index < 0 ||
        index >= stopovers.length) {
      return;
    }

    setState(() {
      _isStopoverDialogOpen = true;
    });

    try {
      if (!await verifyRouteSession()) return;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      final bool? confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Remove stopover?'),

            content: Text(
              'Remove ${stopovers[index].name} '
              'from this journey?',
            ),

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
      if (!await verifyRouteSession()) return;
      if (!mounted) return;

      final candidateStops = List<Stopover>.of(stopovers);

      candidateStops.removeAt(index);

      // Remaining stops ki route validate karo
      await applyStopovers(candidateStops);
    } finally {
      if (mounted) {
        setState(() {
          _isStopoverDialogOpen = false;
        });
      }
    }
  }

  void toggleStopoverSelection() {
    if (widget.groupPlan != null) return;
    // Existing selection cancel kar sakte hain
    if (isAddingStopover) {
      setState(() {
        isAddingStopover = false;
      });

      return;
    }

    if (_isLoadingRoutes ||
        _isStopoverDialogOpen ||
        selectedRoute == null ||
        routingLimits == null) {
      return;
    }

    if (stopovers.length >= 5) {
      showMessage('Maximum five stopovers are allowed.');

      return;
    }

    setState(() {
      isAddingStopover = true;
    });

    showMessage('Tap a location near your route.');
  }

  Future<void> onStopoverMapTap(LatLng point) async {
    if (widget.groupPlan != null) return;
    if (!isAddingStopover ||
        _isLoadingRoutes ||
        _isStopoverDialogOpen ||
        selectedRoute == null ||
        stopovers.length >= 5) {
      return;
    }

    setState(() {
      isAddingStopover = false;

      _isStopoverDialogOpen = true;
    });

    try {
      if (!await verifyRouteSession()) return;
      if (!mounted) return;

      // Nearby name available na ho to coordinates use karo
      String name =
          '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}';

      try {
        // Selected point ka nearby location name lo
        final result = await locationService.reverseGeocode(point);

        if (result != null) {
          name = 'Near ${result.name}';
        }
      } on SessionChangedException {
        invalidateRouteSession();
        return;
      } catch (_) {
        // Reverse geocoding unavailable ho to fallback name
      }

      if (!await verifyRouteSession()) return;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      // User se stopover confirm karwao
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Add stopover?'),

            content: Text(
              '$name\n\n'
              'This location will be checked against '
              'your original route.',
            ),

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

                child: const Text('Add Stopover'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;
      if (!await verifyRouteSession()) return;
      if (!mounted) return;

      // Actual tapped coordinates preserve karo
      final stop = Stopover(name: name, point: point);

      final candidateStops = List<Stopover>.of(stopovers);

      candidateStops.add(stop);

      // Backend corridor aur road distance validate karega
      await applyStopovers(candidateStops);
    } finally {
      if (mounted) {
        setState(() {
          _isStopoverDialogOpen = false;
        });
      }
    }
  }

  Widget buildStopoverPolicy() {
    final limits = routingLimits;

    if (limits == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E8),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Stopover limits',

            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Select stops within '
            '${limits.stopoverCorridorKm.toStringAsFixed(1)} km '
            'of your original route.',

            style: const TextStyle(fontSize: 12),
          ),

          const SizedBox(height: 4),

          Text(
            'Total extra driving must remain within '
            '${limits.maximumPlannedExtraPercent.toStringAsFixed(0)}% '
            'or ${limits.maximumPlannedExtraKm.toStringAsFixed(1)} km, '
            'whichever is lower.',

            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> applyStopovers(List<Stopover> candidateStops) async {
    if (widget.groupPlan != null) return;
    if (!mounted ||
        sessionInvalid ||
        pendingSavedStops.isNotEmpty ||
        _isLoadingRoutes ||
        selectedRoute == null ||
        pickupPoint == null ||
        destinationPoint == null) {
      return;
    }

    if (candidateStops.length > 5) {
      showMessage('Maximum five stopovers are allowed.');
      return;
    }

    final version = ++_routeRequestVersion;
    final pickup = pickupPoint!;
    final destination = destinationPoint!;
    final baseline = baselineRouteIndex;
    final candidates = List<Stopover>.of(candidateStops);

    // Session check ke waqt bhi doosri route modification block karo
    setState(() {
      _isLoadingRoutes = true;
    });

    try {
      if (!await verifyRouteSession()) return;
      if (!mounted || version != _routeRequestVersion) return;

      // Tamam stopovers remove hon to original alternative restore karo
      if (candidates.isEmpty) {
        final original = _originalRouteResult;
        if (original == null) return;

        final index = original.routes.indexWhere(
          (route) => route.routeIndex == baseline,
        );

        if (index == -1) {
          showMessage('Please preview your route again.');
          return;
        }

        setState(() {
          stopovers.clear();
          _routeResult = original;
          _selectedRouteIndex = index;
          _routeError = null;
        });
        return;
      }

      // Candidate stops ko backend corridor policy se validate karo
      final result = await routingService.getRoutes(
        pickup: pickup,
        destination: destination,
        stopovers: candidates.map((stop) => stop.point).toList(),
        includeAlternatives: false,
        baselineRouteIndex: baseline,
      );

      if (!await verifyRouteSession()) return;
      if (!mounted || version != _routeRequestVersion) return;

      if (result.routes.isEmpty) {
        throw StateError('No suitable route found with these stopovers.');
      }

      // Backend approve kare tabhi confirmed stopovers change karo
      setState(() {
        stopovers.clear();
        stopovers.addAll(candidates);
        _routeResult = result;
        _selectedRouteIndex = 0;
        _routeError = null;
      });
    } on SessionChangedException {
      invalidateRouteSession();
    } on StateError catch (e) {
      if (e is ApiResponseException && e.statusCode == 401) {
        invalidateRouteSession();
        return;
      }
      if (!await verifyRouteSession()) return;
      if (!mounted || version != _routeRequestVersion) return;

      // Failed validation par existing route unchanged rahegi
      showMessage(e.message.toString());
    } catch (_) {
      if (!await verifyRouteSession()) return;
      if (!mounted || version != _routeRequestVersion) return;
      showMessage('Unable to validate stopover. Please try again.');
    } finally {
      if (mounted && version == _routeRequestVersion) {
        setState(() {
          _isLoadingRoutes = false;
        });
      }
    }
  }

  // =====================================
  // SHOW MESSAGE
  // =====================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // EXPAND MAP
  // =====================================

  void openExpandedMap() {
    if (_isLoadingRoutes || _isStopoverDialogOpen || isAddingStopover) {
      return;
    }

    // Current route ka snapshot lo
    final mapRoutes = List<RouteOption>.of(routes);

    final mapStops = List<Stopover>.of(stopovers);

    final selectedIndex = _selectedRouteIndex;

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) {
          return Scaffold(
            appBar: AppBar(title: const Text('Journey map')),

            // Complete available screen use karo
            body: SizedBox.expand(
              child: RouteMap(
                pickupPoint: pickupPoint,

                destinationPoint: destinationPoint,

                stopovers: mapStops,

                routes: mapRoutes,

                selectedRouteIndex: selectedIndex,
              ),
            ),
          );
        },
      ),
    );
  }

  // =====================================
  // CONTINUE TO NEXT SCREEN
  // =====================================

  Future<void> continueJourney() async {
    if (!mounted || !canContinue) return;

    // Navigation ke liye confirmed route ka snapshot lo
    final route = selectedRoute!;
    final pickup = pickupPoint!;
    final destination = destinationPoint!;
    final confirmedStops = List<Stopover>.of(stopovers);
    final pickupText = pickupController.text.trim();
    final destinationText = destinationController.text.trim();
    final baseline = baselineRouteIndex;
    final detour = driverDetourKm;
    final version = _routeRequestVersion;

    setState(() {
      _isLoadingRoutes = true;
    });

    try {
      if (!await verifyRouteSession()) return;
      if (!mounted ||
          version != _routeRequestVersion ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final closeJourney = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => DriverVehicleSeatsScreen(
            expectedSessionId: routeSessionId!,
            groupPlan: widget.groupPlan,
            pickupText: pickupText,
            destinationText: destinationText,
            pickupPoint: pickup,
            destinationPoint: destination,
            stopovers: confirmedStops,
            selectedRoute: route,
            baselineRouteIndex: baseline,
            detourToleranceKm: detour,
          ),
        ),
      );

      if (!await verifyRouteSession()) return;

      if (mounted &&
          closeJourney == true &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (!await verifyRouteSession()) return;
      showMessage('Unable to open vehicle selection.');
    } finally {
      if (mounted && version == _routeRequestVersion) {
        setState(() {
          _isLoadingRoutes = false;
        });
      }
    }
  }

  // =====================================
  // CUSTOM PICKUP / DESTINATION FIELD
  // =====================================

  Widget routeField({
    required String label,
    required Color dotColor,
    required TextEditingController controller,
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

              TextField(
                controller: controller,

                // Locations DriverHome se already selected hain
                // Text edit karke coordinates mismatch na hon
                readOnly: true,

                style: const TextStyle(fontSize: 14, color: AppColors.black),

                decoration: const InputDecoration(
                  hintText: 'Selected location',

                  isDense: true,

                  border: InputBorder.none,

                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================
  // ROUTE OPTIONS
  // =====================================

  Widget buildRouteOptions() {
    // Routing API loading state
    if (_isLoadingRoutes) {
      return const Padding(
        padding: EdgeInsets.all(16),

        child: Row(
          children: [
            SizedBox(
              width: 22,

              height: 22,

              child: CircularProgressIndicator(
                strokeWidth: 2,

                color: AppColors.orange,
              ),
            ),

            SizedBox(width: 12),

            Expanded(child: Text('Calculating your route...')),
          ],
        ),
      );
    }

    // Routing API error state
    if (_routeError != null) {
      return Card(
        color: Colors.white,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              const Icon(
                Icons.route_outlined,

                size: 32,

                color: Colors.redAccent,
              ),

              const SizedBox(height: 8),

              Text(
                _routeError!,

                textAlign: TextAlign.center,

                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),

              TextButton.icon(
                onPressed: loadRoutes,

                icon: const Icon(Icons.refresh),

                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Routes available nahi hain
    if (routes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Available routes',

          style: TextStyle(
            fontSize: 16,

            fontWeight: FontWeight.bold,

            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 8),

        // Backend ke tamam available routes display karo
        for (int i = 0; i < routes.length; i++) buildRouteCard(i),

        // Stopovers ke saath alternatives available nahi
        if (stopovers.isNotEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),

            child: Text(
              'Alternative routes are not available '
              'when stopovers are added.',

              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
          ),
      ],
    );
  }

  // =====================================
  // INDIVIDUAL ROUTE CARD
  // =====================================

  Widget buildRouteCard(int index) {
    final route = routes[index];

    final bool isSelected = _selectedRouteIndex == index;

    return Card(
      color: Colors.white,

      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),

        side: BorderSide(
          color: isSelected ? AppColors.orange : AppColors.border,

          width: isSelected ? 2 : 1,
        ),
      ),

      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,

          color: isSelected ? AppColors.orange : AppColors.grey,
        ),

        title: Text(
          routes.length == 1
              ? 'Your route'
              : index == 0
              ? 'Recommended route'
              : 'Alternative $index',

          style: const TextStyle(
            fontSize: 14,

            fontWeight: FontWeight.w600,

            color: AppColors.black,
          ),
        ),

        subtitle: Text(
          // Actual OSRM road distance
          '${route.distanceKm.toStringAsFixed(1)} km',

          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        trailing: Text(
          // Actual OSRM estimated duration
          '${route.durationMinutes.round()} min',

          style: const TextStyle(
            fontSize: 16,

            fontWeight: FontWeight.bold,

            color: AppColors.black,
          ),
        ),

        onTap: () {
          selectRoute(index);
        },
      ),
    );
  }

  // Stopover modification temporarily block karo
  bool get isStopoverBusy {
    return widget.groupPlan != null ||
        _isLoadingRoutes ||
        _isStopoverDialogOpen ||
        isAddingStopover;
  }
  // =====================================
  // STOPOVER CARD
  // =====================================

  Widget stopoverCard(int index) {
    final stop = stopovers[index];

    return Card(
      color: Colors.white,

      child: Padding(
        padding: const EdgeInsets.all(8),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                // Stopover number
                CircleAvatar(
                  radius: 14,

                  backgroundColor: Colors.deepPurple,

                  child: Text(
                    '${index + 1}',

                    style: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(width: 10),

                // Stopover name aur actual coordinates
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        stop.name,

                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      Text(
                        '${stop.point.latitude.toStringAsFixed(5)}, '
                        '${stop.point.longitude.toStringAsFixed(5)}',

                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                // Edit stopover
                IconButton(
                  tooltip: 'Edit',

                  icon: const Icon(Icons.edit_outlined),

                  onPressed: isStopoverBusy
                      ? null
                      : () {
                          openStopoverSheet(editIndex: index);
                        },
                ),

                // Delete stopover
                IconButton(
                  tooltip: 'Delete',

                  icon: const Icon(
                    Icons.delete_outline,

                    color: Colors.redAccent,
                  ),

                  onPressed: isStopoverBusy
                      ? null
                      : () {
                          deleteStopover(index);
                        },
                ),
              ],
            ),

            // Multiple stopovers hon to reorder controls
            if (widget.groupPlan == null && stopovers.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,

                children: [
                  const Text(
                    'Order:',

                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),

                  // Stopover ko pehle move karo
                  IconButton(
                    tooltip: 'Move earlier',

                    onPressed: index == 0 || isStopoverBusy
                        ? null
                        : () {
                            moveStopover(index, index - 1);
                          },

                    icon: const Icon(Icons.arrow_upward, size: 19),
                  ),

                  // Stopover ko baad mein move karo
                  IconButton(
                    tooltip: 'Move later',

                    onPressed: index == stopovers.length - 1 || isStopoverBusy
                        ? null
                        : () {
                            moveStopover(index, index + 1);
                          },

                    icon: const Icon(Icons.arrow_downward, size: 19),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildDetourCard() {
    final limits = routingLimits;

    if (limits == null) {
      return const SizedBox.shrink();
    }

    final maximum = limits.maximumDriverDetourKm;

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Detour tolerance',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'How much extra distance can you drive '
            'to pick up or drop off passengers?',

            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              '${driverDetourKm.toStringAsFixed(2)} km',

              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.orange,
              ),
            ),
          ),

          if (maximum > 0)
            Slider(
              value: driverDetourKm,

              min: 0,

              // Actual backend maximum
              max: maximum,

              activeColor: AppColors.orange,

              label: '${driverDetourKm.toStringAsFixed(1)} km',

              onChanged:
                  _isLoadingRoutes || _isStopoverDialogOpen || isAddingStopover
                  ? null
                  : (value) {
                      setState(() {
                        driverDetourKm = value;
                      });
                    },
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              const Text('0 km', style: TextStyle(fontSize: 12)),

              Text(
                '${maximum.toStringAsFixed(1)} km',

                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(),

          Text(
            driverDetourKm == 0
                ? 'No extra passenger detour allowed.'
                : 'Extra passenger driving allowed within '
                      '${driverDetourKm.toStringAsFixed(2)} km.',

            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
  // =====================================
  // MAIN BUILD METHOD
  // =====================================

  @override
  Widget build(BuildContext context) {
    if (sessionInvalid) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Route')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Session unavailable. Please reopen route planning.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),

      body: SafeArea(
        child: Column(
          children: [
            // =================================
            // FIXED CUSTOM NAVBAR
            // =================================

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              child: HumRahTopBar(
                showBackButton: true,

                safetyIconOnly: true,

                onMenuTap: () {
                  Navigator.pop(context);
                },

                onSafetyTap: () {
                  HumRahTopBar.openSafetyCentre(context);
                },
              ),
            ),

            // =================================
            // SCROLLABLE ROUTE CONTENT
            // =================================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // SCREEN HEADING
                    const Text(
                      'Your route',

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // =========================
                    // PICKUP AND DESTINATION
                    // =========================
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
                          routeField(
                            label: 'PICKUP LOCATION',

                            dotColor: Colors.green,

                            controller: pickupController,
                          ),

                          const Divider(height: 24),

                          routeField(
                            label: 'DESTINATION',

                            dotColor: AppColors.orange,

                            controller: destinationController,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.groupPlan == null
                          ? 'Go back to change pickup or destination.'
                          : 'Group route: ${widget.groupPlan!.groupName}. Route points are fixed.',

                      style: TextStyle(fontSize: 11, color: AppColors.grey),
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // BACKEND STOPOVER POLICY
                    // =========================

                    // Actual backend limits display karo
                    if (widget.groupPlan == null) buildStopoverPolicy(),

                    const SizedBox(height: 8),

                    // =========================
                    // STOPOVER ACTION BUTTONS
                    // =========================
                    if (widget.groupPlan == null)
                      Wrap(
                        spacing: 8,

                        runSpacing: 4,

                        children: [
                          // Search se stopover add karo
                          TextButton.icon(
                            onPressed:
                                _isLoadingRoutes ||
                                    _isStopoverDialogOpen ||
                                    isAddingStopover ||
                                    selectedRoute == null ||
                                    routingLimits == null ||
                                    stopovers.length >= 5
                                ? null
                                : () {
                                    openStopoverSheet();
                                  },

                            icon: const Icon(Icons.search),

                            label: const Text('Search stop'),

                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.orange,
                            ),
                          ),

                          // Main map par tap karke stopover add karo
                          TextButton.icon(
                            onPressed: isAddingStopover
                                ? toggleStopoverSelection
                                : _isLoadingRoutes ||
                                      _isStopoverDialogOpen ||
                                      selectedRoute == null ||
                                      routingLimits == null ||
                                      stopovers.length >= 5
                                ? null
                                : toggleStopoverSelection,

                            icon: Icon(
                              isAddingStopover
                                  ? Icons.close
                                  : Icons.add_location_alt_outlined,
                            ),

                            label: Text(
                              isAddingStopover ? 'Cancel' : 'Add on map',
                            ),

                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.orange,
                            ),
                          ),
                        ],
                      ),

                    // =========================
                    // MAP SELECTION GUIDANCE
                    // =========================
                    if (isAddingStopover)
                      Container(
                        width: double.infinity,

                        margin: const EdgeInsets.only(bottom: 12),

                        padding: const EdgeInsets.all(12),

                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E8),

                          borderRadius: BorderRadius.circular(10),
                        ),

                        child: const Row(
                          children: [
                            Icon(
                              Icons.touch_app_outlined,
                              color: AppColors.orange,
                            ),

                            SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                'Tap a point near your journey route.',

                                style: TextStyle(
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 8),

                    // =========================
                    // ACTUAL OFFLINE ROUTE MAP
                    // =========================
                    SizedBox(
                      height: 244,

                      child: RouteMap(
                        pickupPoint: pickupPoint,

                        destinationPoint: destinationPoint,

                        stopovers: stopovers,

                        // Actual OSRM route geometries
                        routes: routes,

                        // Selected route ka index
                        selectedRouteIndex: _selectedRouteIndex,

                        // Selection mode mein map tap allow karo
                        onMapTap:
                            isAddingStopover &&
                                !_isLoadingRoutes &&
                                !_isStopoverDialogOpen
                            ? onStopoverMapTap
                            : null,

                        // Validation ke waqt expand disable karo
                        onExpand:
                            isAddingStopover ||
                                _isStopoverDialogOpen ||
                                _isLoadingRoutes
                            ? null
                            : openExpandedMap,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // ACTUAL ROUTE OPTIONS
                    // =========================
                    buildRouteOptions(),

                    const SizedBox(height: 16),

                    // =========================
                    // STOPOVER STATUS
                    // =========================
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Stopovers',

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),
                        ),

                        Text(
                          '${stopovers.length}/5',

                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      pendingSavedStops.isNotEmpty
                          ? '${pendingSavedStops.length} saved stopovers awaiting validation'
                          : stopovers.isEmpty
                          ? 'No stopovers added · Stops are optional'
                          : widget.groupPlan != null
                          ? 'Group stopovers are fixed'
                          : 'Use arrows to change stopover order',

                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // =========================
                    // ALL CONFIRMED STOPOVERS
                    // =========================
                    for (int i = 0; i < stopovers.length; i++) stopoverCard(i),

                    // Pending saved stops ko confirmed stops na dikhao
                    for (final stop in pendingSavedStops)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.hourglass_empty),
                        title: Text(stop.name),
                        subtitle: const Text('Not yet validated'),
                      ),

                    const SizedBox(height: 16),

                    // =========================
                    // DRIVER DETOUR TOLERANCE
                    // =========================

                    // Server limits ke mutabiq detour slider
                    buildDetourCard(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // =================================
            // FIXED CONTINUE BUTTON
            // =================================
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'Continue',

                height: 54,

                borderRadius: 12,

                // Valid route aur detour ke baghair continue nahi
                onPressed: canContinue ? continueJourney : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
