import 'package:flutter/material.dart';
import 'package:fyp/widgets/offline_route_preview.dart';

import 'package:fyp/Screens/Common/saved_route_form.dart';
import 'package:latlong2/latlong.dart';
import 'package:fyp/models/stopover.dart';
import 'package:fyp/Screens/Rider/ridertripplan.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/saved_places_service.dart';
import 'package:fyp/services/routing_service.dart';
import 'package:fyp/theme/app_colors.dart';

class SavedRoutesScreen extends StatefulWidget {
  final bool isDriver;

  const SavedRoutesScreen({super.key, required this.isDriver});

  @override
  State<SavedRoutesScreen> createState() => _SavedRoutesScreenState();
}

class _SavedRoutesScreenState extends State<SavedRoutesScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // SERVICES
  // ==========================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();
  late final routingService = RoutingService(
    protectedApi: ProtectedApiService(api: api, session: session),
  );
  late final SavedPlacesService savedPlacesService;

  // ==========================================
  // STATE VARIABLES
  // ==========================================

  List<Map<String, dynamic>> routes = [];

  bool isLoading = false;

  bool isManaging = false;

  bool sessionInvalid = false;

  bool foreground = true;

  int generation = 0;

  String? errorMessage;

  String? loadedSessionId;

  String get modeName => widget.isDriver ? 'DRIVER MODE' : 'RIDER MODE';

  bool get actionsDisabled =>
      isLoading ||
      isManaging ||
      sessionInvalid ||
      !foreground ||
      errorMessage != null ||
      loadedSessionId == null;

  // Backend coordinates ko LatLng object mein convert karo
  LatLng readPoint(dynamic latitude, dynamic longitude) {
    if (latitude is! num || longitude is! num) {
      throw StateError('Invalid route coordinates.');
    }

    final lat = latitude.toDouble();
    final lng = longitude.toDouble();

    // Existing validation method reuse karo
    savedPlacesService.validateCoordinates(lat, lng);

    return LatLng(lat, lng);
  }

  // Rider trip mein intermediate stopovers supported nahi hain
  Future<bool> confirmRiderStopovers() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Continue with this route?'),

          content: const Text(
            'This saved route contains stopovers. '
            'Rider matching will use only the pickup '
            'and destination.\n\n'
            'Your saved route will remain unchanged.',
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
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }

  // ==========================================
  // USE SAVED ROUTE IN DRIVER MODE
  // ==========================================

  Future<void> openDriverRoute(Map<String, dynamic> route) async {
    final id = route['savedRouteId'];

    // Invalid aur duplicate actions prevent karo
    if (!mounted ||
        !widget.isDriver ||
        actionsDisabled ||
        id is! int ||
        id <= 0) {
      return;
    }

    final currentGeneration = ++generation;

    bool returningRoute = false;

    setState(() {
      isManaging = true;
    });

    try {
      // Current authenticated session verify karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final expectedSessionId = loadedSessionId!;

      // Backend se latest saved route retrieve karo
      final data = await savedPlacesService.getSavedRoute(id);

      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Pickup aur destination ke names
      final pickupText = savedPlacesService.validateText(
        data['origin'] as String,
        'Pickup',
        200,
      );

      final destinationText = savedPlacesService.validateText(
        data['destination'] as String,
        'Destination',
        200,
      );

      // Backend coordinates ko LatLng mein convert karo
      final pickupPoint = readPoint(
        data['originLatitude'],
        data['originLongitude'],
      );

      final destinationPoint = readPoint(
        data['destinationLatitude'],
        data['destinationLongitude'],
      );

      // Same pickup aur destination prevent karo
      if (pickupPoint.latitude == destinationPoint.latitude &&
          pickupPoint.longitude == destinationPoint.longitude) {
        throw StateError('Pickup and destination must be different.');
      }

      // Backend se saved stopovers retrieve karo
      final rawStops = data['stopovers'];

      if (rawStops is! List || rawStops.length > 5) {
        throw StateError('Invalid route stopovers.');
      }

      // Driver screen ke liye Stopover objects banao
      final List<Stopover> stops = [];

      for (final stop in rawStops) {
        if (stop is! Map<String, dynamic>) {
          throw StateError('Invalid stopover.');
        }

        final name = savedPlacesService.validateText(
          stop['locationName'] as String,
          'Stopover',
          200,
        );

        final point = readPoint(stop['latitude'], stop['longitude']);

        stops.add(Stopover(name: name, point: point));
      }

      // Selected route Driver Home ko return karo
      returningRoute = true;

      Navigator.pop<Map<String, dynamic>>(context, {
        'pickupText': pickupText,
        'destinationText': destinationText,
        'pickupPoint': pickupPoint,
        'destinationPoint': destinationPoint,
        'stopovers': stops,
        'expectedSessionId': expectedSessionId,
      });
    } catch (e) {
      returningRoute = false;

      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (isAuthenticationError(e)) {
        clearSessionData();
        return;
      }

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      showMessage(
        e is ApiResponseException
            ? e.message.toString()
            : 'Unable to use this saved route.',
      );
    } finally {
      // Screen close nahi hui toh latest routes load karo
      if (mounted && !returningRoute) {
        setState(() {
          isManaging = false;
          routes = [];
        });

        if (foreground && !sessionInvalid) {
          await loadRoutes();
        }
      }
    }
  }

  // Saved route ko rider trip planning mein use karo
  Future<void> openRiderRoute(Map<String, dynamic> route) async {
    final id = route['savedRouteId'];

    if (!mounted ||
        widget.isDriver ||
        actionsDisabled ||
        id is! int ||
        id <= 0) {
      return;
    }

    final currentGeneration = ++generation;

    setState(() {
      isManaging = true;
    });

    try {
      // Current authenticated session verify karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final expectedSessionId = loadedSessionId!;

      // Database se latest saved route retrieve karo
      final data = await savedPlacesService.getSavedRoute(id);

      // Response ke baad session verify karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Origin aur destination names validate karo
      final pickupText = savedPlacesService.validateText(
        data['origin'] as String,
        'Pickup',
        200,
      );

      final destinationText = savedPlacesService.validateText(
        data['destination'] as String,
        'Destination',
        200,
      );

      // Origin coordinates convert karo
      final pickupPoint = readPoint(
        data['originLatitude'],
        data['originLongitude'],
      );

      // Destination coordinates convert karo
      final destinationPoint = readPoint(
        data['destinationLatitude'],
        data['destinationLongitude'],
      );

      // Same pickup aur destination prevent karo
      if (pickupPoint.latitude == destinationPoint.latitude &&
          pickupPoint.longitude == destinationPoint.longitude) {
        throw StateError('Pickup and destination must be different.');
      }

      final stops = data['stopovers'];

      if (stops is! List || stops.length > 5) {
        throw StateError('Invalid route stopovers.');
      }

      // Rider matching sirf pickup aur drop-off use karti hai
      if (stops.isNotEmpty) {
        final confirmed = await confirmRiderStopovers();

        if (!mounted || !confirmed) {
          return;
        }

        // Dialog ke darmiyan session change ho sakti hai
        await verifySession();

        if (!mounted ||
            !foreground ||
            currentGeneration != generation ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
      }

      // Local OSRM se actual routes calculate karo
      final preview = await routingService.getRoutes(
        pickup: pickupPoint,
        destination: destinationPoint,
        includeAlternatives: true,
      );

      // API response ke baad session verify karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          loadedSessionId != expectedSessionId ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      if (preview.routes.isEmpty) {
        throw StateError('No suitable route found.');
      }

      // Existing RiderTripPlanScreen open karo
      await Navigator.push<void>(
        context,

        MaterialPageRoute<void>(
          builder: (_) => RiderTripPlanScreen(
            pickupText: pickupText,

            destinationText: destinationText,

            pickupPoint: pickupPoint,

            destinationPoint: destinationPoint,

            expectedSessionId: expectedSessionId,
          ),
        ),
      );
      // Trip planning se return hone par session check karo
      await verifySession();
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (isAuthenticationError(e)) {
        clearSessionData();
        return;
      }

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      showMessage(
        e is ApiResponseException
            ? e.message.toString()
            : 'Unable to use this saved route.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isManaging = false;
          routes = [];
        });

        // Latest saved routes retrieve karo
        if (foreground && !sessionInvalid) {
          await loadRoutes();
        }
      }
    }
  }

  // ==========================================
  // DRIVER AND RIDER ROUTE ACTION BUTTON
  // ==========================================

  Widget buildUseRouteButton(Map<String, dynamic> route) {
    return ElevatedButton(
      onPressed: actionsDisabled
          ? null
          : () {
              if (widget.isDriver) {
                openDriverRoute(route);
              } else {
                openRiderRoute(route);
              }
            },

      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 46),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      child: Text(
        widget.isDriver ? 'Use Route' : 'Find a Ride',

        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    savedPlacesService = SavedPlacesService(
      protectedApi: ProtectedApiService(api: api, session: session),
    );

    loadRoutes();
  }

  // ==========================================
  // SESSION VERIFICATION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || (loadedSessionId != null && loadedSessionId != id)) {
      throw SessionChangedException();
    }

    loadedSessionId = id;
  }

  bool isAuthenticationError(Object error) {
    return error is SessionChangedException ||
        (error is ApiResponseException && error.statusCode == 401);
  }

  // ==========================================
  // CLEAR PRIVATE DATA
  // ==========================================

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    setState(() {
      routes = [];

      sessionInvalid = true;

      errorMessage =
          'Saved routes unavailable. '
          'Please reopen this screen.';
    });
  }

  // ==========================================
  // LOAD SAVED ROUTES
  // ==========================================

  Future<void> loadRoutes() async {
    if (!mounted || !foreground || isLoading || isManaging || sessionInvalid) {
      return;
    }

    final currentGeneration = generation;

    setState(() {
      isLoading = true;

      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      // Backend se saved routes retrieve karo
      final data = await savedPlacesService.getSavedRoutes();

      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      setState(() {
        routes = data;
      });
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (!mounted) return;

      if (isAuthenticationError(e)) {
        clearSessionData();
        return;
      }

      if (!foreground || currentGeneration != generation) {
        return;
      }

      setState(() {
        routes = [];

        errorMessage = e is ApiResponseException
            ? e.message.toString()
            : 'Unable to load saved routes.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        if (foreground && !sessionInvalid && currentGeneration != generation) {
          loadRoutes();
        }
      }
    }
  }

  // ==========================================
  // OPEN ADD OR EDIT ROUTE FORM
  // ==========================================

  Future<void> openRouteForm({int? routeId}) async {
    if (!mounted || actionsDisabled || (routeId != null && routeId <= 0)) {
      return;
    }

    final currentGeneration = ++generation;

    setState(() {
      isManaging = true;
    });

    try {
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Route ID null hai toh Add mode
      // Route ID available hai toh Edit mode
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => SavedRouteForm(
            routeId: routeId,

            expectedSessionId: loadedSessionId!,

            isDriver: widget.isDriver,
          ),
        ),
      );

      await verifySession();
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (isAuthenticationError(e)) {
        clearSessionData();
        return;
      }

      showMessage('Unable to open saved route.');
    } finally {
      if (mounted) {
        setState(() {
          isManaging = false;

          routes = [];
        });

        // Form se return hone par latest list lo
        if (foreground && !sessionInvalid) {
          await loadRoutes();
        }
      }
    }
  }

  // ==========================================
  // DELETE SAVED ROUTE
  // ==========================================

  Future<void> deleteRoute(Map<String, dynamic> route) async {
    final id = route['savedRouteId'];

    if (!mounted || actionsDisabled || id is! int || id <= 0) {
      return;
    }

    final currentGeneration = ++generation;

    setState(() {
      isManaging = true;
    });

    try {
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // User se confirmation lo
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Delete Saved Route?'),

            content: Text(
              'Remove ${route['routeName']} '
              'from your saved routes?\n\n'
              'Existing rides and bookings '
              'will not be affected.',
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

                style: TextButton.styleFrom(foregroundColor: Colors.red),

                child: const Text('Delete Route'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Backend se saved route delete karo
      await savedPlacesService.deleteSavedRoute(id);

      await verifySession();

      if (!mounted) return;

      if (foreground && currentGeneration == generation) {
        showMessage('Saved route deleted.');
      }
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (isAuthenticationError(e)) {
        clearSessionData();
        return;
      }

      showMessage(
        'Delete could not be confirmed. '
        'Refreshing saved routes.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isManaging = false;
        });

        // Database ki latest state retrieve karo
        if (foreground && !sessionInvalid) {
          await loadRoutes();
        }
      }
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted || !foreground || sessionInvalid) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    foreground = resumed;

    generation++;

    setState(() {
      routes = [];

      if (!sessionInvalid) {
        errorMessage = null;
      }
    });

    if (foreground && !sessionInvalid) {
      loadRoutes();
    }
  }

  // ==========================================
  // GET STOPOVERS
  // ==========================================

  List<Map<String, dynamic>> getStopovers(Map<String, dynamic> route) {
    final data = route['stopovers'];

    if (data is! List) return [];

    return data.whereType<Map<String, dynamic>>().toList();
  }

  // ==========================================
  // ROUTE POINT
  // ==========================================

  Widget buildRoutePoint({
    required String label,
    required String location,
    required Color color,
    bool last = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          SizedBox(
            width: 22,

            child: Column(
              children: [
                const SizedBox(height: 4),

                Container(
                  width: 12,
                  height: 12,

                  decoration: BoxDecoration(
                    color: color,

                    shape: BoxShape.circle,
                  ),
                ),

                if (!last)
                  Expanded(
                    child: Container(width: 1.5, color: AppColors.border),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    label,

                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    location,

                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ROUTE LOCATIONS
  // ==========================================

  Widget buildRouteLocations(Map<String, dynamic> route) {
    final stops = getStopovers(route);

    return Column(
      children: [
        buildRoutePoint(
          label: 'FROM',

          location: route['origin'].toString(),

          color: Colors.green,
        ),

        for (int i = 0; i < stops.length; i++)
          buildRoutePoint(
            label: 'STOPOVER ${i + 1}',

            location:
                stops[i]['locationName']?.toString() ?? 'Unknown location',

            color: AppColors.orange,
          ),

        buildRoutePoint(
          label: 'TO',

          location: route['destination'].toString(),

          color: AppColors.orange,

          last: true,
        ),
      ],
    );
  }

  // ==========================================
  // ROUTE MENU
  // ==========================================

  Widget buildRouteMenu(Map<String, dynamic> route) {
    return PopupMenuButton<String>(
      enabled: !actionsDisabled,

      icon: const Icon(Icons.more_horiz, color: AppColors.grey),

      onSelected: (value) {
        final id = route['savedRouteId'];

        if (id is! int || id <= 0) return;

        if (value == 'edit') {
          openRouteForm(routeId: id);
        }

        if (value == 'delete') {
          deleteRoute(route);
        }
      },

      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'edit',

          child: Row(
            children: [
              Icon(Icons.edit_outlined),

              SizedBox(width: 10),

              Text('Edit Route'),
            ],
          ),
        ),

        PopupMenuItem(
          value: 'delete',

          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red),

              SizedBox(width: 10),

              Text('Delete Route', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SAVED ROUTE CARD
  // ==========================================

  Widget buildRouteCard(Map<String, dynamic> route) {
    final stops = getStopovers(route);

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Saved route ka naam
          Text(
            route['routeName'].toString(),

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),

          const SizedBox(height: 18),

          // Origin, stopovers aur destination
          buildRouteLocations(route),
          if (loadedSessionId != null)
            OfflineRoutePreview(
              origin: {
                'latitude': route['originLatitude'],
                'longitude': route['originLongitude'],
              },
              destination: {
                'latitude': route['destinationLatitude'],
                'longitude': route['destinationLongitude'],
              },
              stopovers: List<dynamic>.of(stops),
              expectedSessionId: loadedSessionId!,
              autoLoad: false,
            ),

          if (stops.isNotEmpty) ...[
            const SizedBox(height: 12),

            Text(
              '${stops.length} '
              '${stops.length == 1 ? 'stopover' : 'stopovers'}',

              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              // Driver aur Rider dono ke liye route action
              Expanded(child: buildUseRouteButton(route)),

              const SizedBox(width: 10),

              // Edit aur delete menu
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),

                  border: Border.all(color: AppColors.border),
                ),

                child: buildRouteMenu(route),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ADD ROUTE BUTTON
  // ==========================================

  Widget buildAddButton() {
    return OutlinedButton.icon(
      onPressed: actionsDisabled ? null : () => openRouteForm(),

      icon: const Icon(Icons.add),

      label: const Text('Save New Route'),

      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.orange,

        backgroundColor: Colors.white,

        minimumSize: const Size(double.infinity, 50),

        side: const BorderSide(color: AppColors.border),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 70),

      child: Column(
        children: [
          Icon(Icons.bookmark_border, size: 60, color: AppColors.orange),

          SizedBox(height: 16),

          Text(
            'No saved routes yet',

            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 8),

          Text(
            'Save your frequently travelled routes '
            'for quicker trip planning.',

            textAlign: TextAlign.center,

            style: TextStyle(color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LOADING STATE
  // ==========================================

  Widget buildLoading() {
    return const Padding(
      padding: EdgeInsets.all(40),

      child: Center(child: CircularProgressIndicator(color: AppColors.orange)),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),

      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),

          const SizedBox(height: 12),

          Text(
            errorMessage ?? 'Access unavailable.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          if (!sessionInvalid)
            OutlinedButton(
              onPressed: isLoading || isManaging || !foreground
                  ? null
                  : loadRoutes,

              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // SCREEN HEADING
  // ==========================================

  Widget buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Center(
          child: Text(
            modeName,

            style: const TextStyle(
              fontSize: 12,
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Saved Routes',

          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Quickly reuse the routes you travel most.',

          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),
      ],
    );
  }

  // ==========================================
  // APP BAR
  // ==========================================

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,

      elevation: 0,

      centerTitle: true,

      title: const Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Hum',

              style: TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.bold,
              ),
            ),

            TextSpan(
              text: 'Rah',

              style: TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      actions: [
        IconButton(
          tooltip: 'Refresh',

          onPressed: isLoading || isManaging || sessionInvalid || !foreground
              ? null
              : loadRoutes,

          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isManaging,

      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4F0),

        appBar: buildAppBar(),

        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.orange,

            onRefresh: loadRoutes,

            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(20),

              children: [
                buildHeading(),

                const SizedBox(height: 20),

                buildAddButton(),

                const SizedBox(height: 16),

                if (sessionInvalid)
                  buildError()
                else if (!foreground || isLoading || isManaging)
                  buildLoading()
                else if (errorMessage != null)
                  buildError()
                else if (routes.isEmpty)
                  buildEmptyState()
                else
                  for (final route in routes) buildRouteCard(route),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    generation++;

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }
}
