import 'package:flutter/material.dart';
import 'package:fyp/widgets/offline_location_picker.dart';
import 'package:fyp/widgets/offline_route_preview.dart';

import 'package:fyp/models/location_result.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/services/saved_places_service.dart';

import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/widgets/location_suggestions.dart';

import 'package:fyp/theme/app_colors.dart';

class SavedRouteForm extends StatefulWidget {
  final int? routeId;

  final String expectedSessionId;

  final bool isDriver;

  const SavedRouteForm({
    super.key,
    this.routeId,
    required this.expectedSessionId,
    required this.isDriver,
  });

  @override
  State<SavedRouteForm> createState() => _SavedRouteFormState();
}

class _SavedRouteFormState extends State<SavedRouteForm>
    with WidgetsBindingObserver {
  // ==========================================
  // SERVICES
  // ==========================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();

  late final SavedPlacesService savedPlacesService;

  late final LocationService locationService;

  // ==========================================
  // CONTROLLERS
  // ==========================================

  final TextEditingController nameController = TextEditingController();

  final TextEditingController searchController = TextEditingController();

  // ==========================================
  // ROUTE DATA
  // ==========================================

  Map<String, dynamic>? origin;

  Map<String, dynamic>? destination;

  List<Map<String, dynamic>> stopovers = [];

  List<Map<String, dynamic>> savedLocations = [];

  List<LocationResult> suggestions = [];

  // ==========================================
  // STATE VARIABLES
  // ==========================================

  bool isLoading = false;

  bool isSaving = false;
  String? validatedRouteKey;
  String get routePreviewKey => [origin, ...stopovers, destination]
      .map((point) {
        final p = readRoutePoint(point);
        return p == null ? 'missing' : '${p.latitude},${p.longitude}';
      })
      .join('|');

  bool isSearching = false;

  bool initialized = false;

  bool sessionInvalid = false;

  bool foreground = true;

  bool saved = false;

  bool submissionUncertain = false;

  bool showSuggestions = false;

  int generation = 0;

  int searchGeneration = 0;

  String? formError;

  String? errorMessage;

  String? searchError;

  String? savedLocationsError;

  // -1 = Origin
  // -2 = Destination
  // 0 to 4 = Stopover index

  int? selectedTarget;

  bool get isEditing => widget.routeId != null;

  bool get canInteract =>
      foreground &&
      initialized &&
      !isLoading &&
      !isSaving &&
      !sessionInvalid &&
      !saved &&
      !submissionUncertain &&
      formError == null;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final state = WidgetsBinding.instance.lifecycleState;

    foreground = state == null || state == AppLifecycleState.resumed;

    final protectedApi = ProtectedApiService(api: api, session: session);

    savedPlacesService = SavedPlacesService(protectedApi: protectedApi);

    locationService = LocationService(protectedApi: protectedApi);

    loadForm();
  }

  // ==========================================
  // SESSION VERIFICATION
  // ==========================================

  Future<void> verifySession() async {
    final id = await session.getSessionId();

    if (id == null || id != widget.expectedSessionId) {
      throw SessionChangedException();
    }
  }

  bool isAuthenticationError(Object error) {
    return error is SessionChangedException ||
        (error is ApiResponseException && error.statusCode == 401);
  }

  void clearSessionData() {
    if (!mounted) return;

    generation++;
    searchGeneration++;

    setState(() {
      sessionInvalid = true;

      nameController.clear();
      searchController.clear();

      origin = null;
      destination = null;

      stopovers = [];
      savedLocations = [];
      suggestions = [];

      selectedTarget = null;
      showSuggestions = false;

      errorMessage = 'Session unavailable. Please reopen this screen.';
    });
  }

  // ==========================================
  // CREATE A ROUTE POINT
  // ==========================================

  Map<String, dynamic> createPoint(
    dynamic name,
    dynamic latitude,
    dynamic longitude,
  ) {
    if (name is! String || latitude is! num || longitude is! num) {
      throw ArgumentError('Invalid route location.');
    }

    final lat = latitude.toDouble();
    final lng = longitude.toDouble();

    savedPlacesService.validateCoordinates(lat, lng);

    return {
      'locationName': savedPlacesService.validateText(
        name,
        'Location name',
        200,
      ),

      'latitude': lat,

      'longitude': lng,
    };
  }

  // ==========================================
  // LOAD FORM DATA CONCURRENTLY
  // ==========================================

  Future<void> loadForm() async {
    if (!mounted || !foreground || isLoading || isSaving || sessionInvalid) {
      return;
    }

    final currentGeneration = generation;

    setState(() {
      isLoading = true;
      formError = null;
      savedLocationsError = null;
    });

    // Temporary results
    Map<String, dynamic>? routeData;

    List<Map<String, dynamic>> locationData = [];

    String? locationsFailure;

    // Existing route retrieve karo
    Future<void> fetchRoute() async {
      if (isEditing && !initialized) {
        routeData = await savedPlacesService.getSavedRoute(widget.routeId!);
      }
    }

    // Saved locations separately retrieve karo
    Future<void> fetchLocations() async {
      try {
        locationData = await savedPlacesService.getSavedLocations();
      } catch (e) {
        // Authentication error ignore nahi karna
        if (isAuthenticationError(e)) {
          rethrow;
        }

        locationsFailure =
            'Saved places unavailable. Search a location instead.';
      }
    }

    try {
      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      if (isEditing && !initialized) {
        // Independent API requests concurrently chalao
        await Future.wait<void>([fetchRoute(), fetchLocations()]);
      } else {
        // Add mode mein sirf locations chahiye
        await fetchLocations();
      }

      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      // Edit mode ki existing route validate karo
      if (routeData != null) {
        populateRoute(routeData!);
      }

      setState(() {
        savedLocations = locationData;

        savedLocationsError = locationsFailure;

        initialized = true;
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
        formError = e is ApiResponseException
            ? e.message.toString()
            : 'Unable to load route details.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        // Background se resume hone par fresh data lo
        if (foreground && !sessionInvalid && currentGeneration != generation) {
          loadForm();
        }
      }
    }
  }

  // ==========================================
  // POPULATE EXISTING ROUTE
  // ==========================================

  void populateRoute(Map<String, dynamic> route) {
    final start = createPoint(
      route['origin'],
      route['originLatitude'],
      route['originLongitude'],
    );

    final end = createPoint(
      route['destination'],
      route['destinationLatitude'],
      route['destinationLongitude'],
    );

    final List<Map<String, dynamic>> points = [];

    final rawStops = route['stopovers'];

    if (rawStops is! List || rawStops.length > 5) {
      throw StateError('Invalid route stopovers.');
    }

    for (final stop in rawStops) {
      if (stop is! Map<String, dynamic>) {
        throw StateError('Invalid stopover.');
      }

      points.add(
        createPoint(stop['locationName'], stop['latitude'], stop['longitude']),
      );
    }

    nameController.text = route['routeName'] as String;

    origin = start;

    destination = end;

    stopovers = points;
  }

  // ==========================================
  // OPEN LOCATION SELECTOR
  // ==========================================

  void openLocationSelector(int target) {
    if (!canInteract) return;

    searchGeneration++;

    setState(() {
      selectedTarget = target;

      searchController.clear();

      suggestions = [];

      showSuggestions = false;

      isSearching = false;

      searchError = null;

      errorMessage = null;
    });
  }

  // ==========================================
  // CLOSE LOCATION SELECTOR
  // ==========================================

  void closeLocationSelector() {
    searchGeneration++;

    FocusScope.of(context).unfocus();

    setState(() {
      selectedTarget = null;

      searchController.clear();

      suggestions = [];

      showSuggestions = false;

      isSearching = false;

      searchError = null;
    });
  }

  // ==========================================
  // SEARCH TEXT CHANGED
  // ==========================================

  void searchChanged(String value) {
    if (!canInteract) return;

    searchGeneration++;

    setState(() {
      suggestions = [];

      showSuggestions = false;

      isSearching = false;

      searchError = null;
    });
  }

  // ==========================================
  // SEARCH OFFLINE LOCATIONS
  // ==========================================

  Future<void> searchLocations() async {
    if (!canInteract || selectedTarget == null) {
      return;
    }

    final query = searchController.text.trim();

    if (query.length < 2 || query.length > 100) {
      setState(() {
        searchError = 'Enter 2 to 100 characters to search.';

        showSuggestions = true;
      });

      return;
    }

    final currentSearch = ++searchGeneration;

    setState(() {
      isSearching = true;

      showSuggestions = true;

      suggestions = [];

      searchError = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground || currentSearch != searchGeneration) {
        return;
      }

      // Existing offline search service reuse karo
      final data = await locationService.searchLocations(query);

      await verifySession();

      if (!mounted || !foreground || currentSearch != searchGeneration) {
        return;
      }

      setState(() {
        suggestions = data;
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

      if (!foreground || currentSearch != searchGeneration) {
        return;
      }

      setState(() {
        searchError = 'Unable to search locations.';
      });
    } finally {
      if (mounted && currentSearch == searchGeneration) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  // ==========================================
  // APPLY SELECTED ROUTE POINT
  // ==========================================

  Future<void> chooseOnMap() async {
    if (!canInteract || selectedTarget == null) return;
    final target = selectedTarget!;
    final selected = target == -1
        ? origin
        : target == -2
        ? destination
        : target >= 0 && target < stopovers.length
        ? stopovers[target]
        : null;
    final point = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => OfflineLocationPicker(
          expectedSessionId: widget.expectedSessionId,
          initialPoint: readRoutePoint(selected),
        ),
      ),
    );
    if (!mounted || point == null) return;
    try {
      await verifySession();
      if (!mounted || !canInteract || selectedTarget != target) return;
      applyPoint(point);
    } catch (_) {
      if (mounted) clearSessionData();
    }
  }

  void applyPoint(Map<String, dynamic> point) {
    if (!canInteract || selectedTarget == null) {
      return;
    }

    final target = selectedTarget!;

    setState(() {
      if (target == -1) {
        // Origin select hui hai
        origin = point;
      } else if (target == -2) {
        // Destination select hui hai
        destination = point;
      } else if (target >= 0 && target < stopovers.length) {
        // Existing stopover replace karo
        stopovers[target] = point;
      } else if (target == stopovers.length && stopovers.length < 5) {
        // Naya stopover add karo
        stopovers.add(point);
      }

      errorMessage = null;
    });

    closeLocationSelector();
  }

  // ==========================================
  // SELECT SEARCH RESULT
  // ==========================================

  void selectSearchResult(LocationResult location) {
    if (!canInteract) return;

    try {
      final point = createPoint(
        location.name,
        location.latitude,
        location.longitude,
      );

      applyPoint(point);
    } catch (_) {
      setState(() {
        searchError = 'Invalid route location.';
      });
    }
  }

  // ==========================================
  // SELECT EXISTING SAVED LOCATION
  // ==========================================

  void selectSavedLocation(Map<String, dynamic> location) {
    if (!canInteract) return;

    try {
      final point = createPoint(
        location['address'],
        location['latitude'],
        location['longitude'],
      );

      applyPoint(point);
    } catch (_) {
      setState(() {
        searchError = 'This location is not valid for a saved route.';
      });
    }
  }

  // ==========================================
  // REMOVE STOPOVER
  // ==========================================

  void removeStopover(int index) {
    if (!canInteract || index < 0 || index >= stopovers.length) {
      return;
    }

    closeLocationSelector();

    setState(() {
      stopovers.removeAt(index);
    });
  }

  // ==========================================
  // SAVE OR UPDATE ROUTE
  // ==========================================

  Future<void> saveRoute() async {
    if (!canInteract || selectedTarget != null) {
      return;
    }

    if (validatedRouteKey != routePreviewKey) {
      setState(
        () => errorMessage = 'Preview a valid road route before saving.',
      );
      return;
    }
    final name = nameController.text.trim();

    final start = origin;

    final end = destination;

    if (name.isEmpty || name.length > 100) {
      setState(() {
        errorMessage = 'Enter a valid route name.';
      });

      return;
    }

    if (start == null || end == null) {
      setState(() {
        errorMessage = 'Please select origin and destination.';
      });

      return;
    }

    if (start['latitude'] == end['latitude'] &&
        start['longitude'] == end['longitude']) {
      setState(() {
        errorMessage = 'Origin and destination must be different.';
      });

      return;
    }

    final points = stopovers.map((stop) {
      return Map<String, dynamic>.from(stop);
    }).toList();

    final currentGeneration = generation;

    bool requestStarted = false;

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;

      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      requestStarted = true;

      if (isEditing) {
        // Existing route update karo
        await savedPlacesService.updateSavedRoute(
          widget.routeId!,

          routeName: name,

          origin: start['locationName'] as String,

          destination: end['locationName'] as String,

          originLatitude: (start['latitude'] as num).toDouble(),

          originLongitude: (start['longitude'] as num).toDouble(),

          destinationLatitude: (end['latitude'] as num).toDouble(),

          destinationLongitude: (end['longitude'] as num).toDouble(),

          stopovers: points,
        );
      } else {
        // Naya saved route create karo
        await savedPlacesService.createSavedRoute(
          routeName: name,

          origin: start['locationName'] as String,

          destination: end['locationName'] as String,

          originLatitude: (start['latitude'] as num).toDouble(),

          originLongitude: (start['longitude'] as num).toDouble(),

          destinationLatitude: (end['latitude'] as num).toDouble(),

          destinationLongitude: (end['longitude'] as num).toDouble(),

          stopovers: points,
        );
      }

      await verifySession();

      if (!mounted) return;

      setState(() {
        saved = true;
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

      setState(() {
        if (e is ArgumentError) {
          errorMessage = e.message.toString();
        } else if (e is ApiResponseException &&
            [400, 404, 409].contains(e.statusCode)) {
          errorMessage = e.message.toString();
        } else if (requestStarted) {
          // Request save ho sakti hai lekin
          // response receive nahi hua
          submissionUncertain = true;

          errorMessage =
              'Save could not be confirmed. '
              'Return to Saved Routes and refresh.';
        } else {
          errorMessage = 'Unable to save route.';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });

        if (foreground && !sessionInvalid && currentGeneration != generation) {
          await loadForm();
        }
      }
    }

    if (mounted &&
        foreground &&
        !sessionInvalid &&
        !isLoading &&
        saved &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, true);
    }
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    generation++;
    searchGeneration++;

    setState(() {
      foreground = resumed;

      savedLocations = [];

      suggestions = [];

      selectedTarget = null;

      showSuggestions = false;

      isSearching = false;

      searchController.clear();
    });

    // Resume hone par session aur locations verify karo
    if (foreground && !sessionInvalid) {
      loadForm();
    }
  }

  // ==========================================
  // COMMON INPUT CARD
  // ==========================================

  Widget inputCard(Widget child) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: AppColors.border),
      ),

      child: child,
    );
  }

  // ==========================================
  // ROUTE POINT UI
  // ==========================================

  Widget buildPoint({
    required String label,
    required Map<String, dynamic>? point,
    required int target,
    required Color color,
    bool removable = false,
  }) {
    return Column(
      children: [
        inputCard(
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: color),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      label,

                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      point?['locationName']?.toString() ?? 'Select location',

                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Select location',

                onPressed: canInteract
                    ? () => openLocationSelector(target)
                    : null,

                icon: Icon(
                  point == null ? Icons.search : Icons.edit_outlined,

                  color: AppColors.orange,
                ),
              ),

              if (removable)
                IconButton(
                  tooltip: 'Remove stopover',

                  onPressed: canInteract ? () => removeStopover(target) : null,

                  icon: const Icon(Icons.close, color: AppColors.grey),
                ),
            ],
          ),
        ),

        // Selected point ke neeche location picker show karo
        if (selectedTarget == target) ...[
          const SizedBox(height: 8),

          buildLocationSelector(),
        ],

        const SizedBox(height: 12),
      ],
    );
  }

  // ==========================================
  // LOCATION SELECTOR
  // ==========================================

  Widget buildLocationSelector() {
    return inputCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Select Location',

                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              IconButton(
                onPressed: closeLocationSelector,

                icon: const Icon(Icons.close),
              ),
            ],
          ),

          TextButton.icon(
            onPressed: canInteract ? chooseOnMap : null,
            icon: const Icon(Icons.map_outlined),
            label: const Text('Choose on offline map'),
          ),
          // Existing saved places show karo
          if (savedLocations.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,

              leading: const Icon(
                Icons.bookmark_outline,
                color: AppColors.orange,
              ),

              title: const Text('Choose a saved place'),

              children: [
                SizedBox(
                  height: 180,

                  child: ListView.builder(
                    itemCount: savedLocations.length,

                    itemBuilder: (context, index) {
                      final location = savedLocations[index];

                      return ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.orange,
                        ),

                        title: Text(location['label'].toString()),

                        subtitle: Text(location['address'].toString()),

                        onTap: () {
                          selectSavedLocation(location);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

          if (savedLocationsError != null)
            Text(
              savedLocationsError!,

              style: const TextStyle(fontSize: 12, color: AppColors.grey),
            ),

          const SizedBox(height: 10),

          // Existing location search widget
          AppLocationField(
            label: 'SEARCH LOCATION',

            hint: 'Enter location name',

            controller: searchController,

            dotColor: AppColors.orange,

            trailingIcon: Icons.search,

            onChanged: searchChanged,

            onIconPressed: searchLocations,
          ),

          if (showSuggestions) ...[
            const SizedBox(height: 10),

            SizedBox(
              height: 250,

              child: LocationSuggestions(
                locations: suggestions,

                isLoading: isSearching,

                errorMessage: searchError,

                title: 'Search Results',

                onSelected: selectSearchResult,

                onClose: () {
                  searchGeneration++;

                  setState(() {
                    showSuggestions = false;
                    isSearching = false;
                    searchError = null;
                  });
                },
              ),
            ),
          ] else if (searchError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),

              child: Text(
                searchError!,

                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // ADD STOPOVER BUTTON
  // ==========================================

  Widget buildAddStopover() {
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed:
              canInteract && selectedTarget == null && stopovers.length < 5
              ? () {
                  openLocationSelector(stopovers.length);
                }
              : null,

          icon: const Icon(Icons.add),

          label: const Text('Add Stopover'),

          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.orange,

            minimumSize: const Size(double.infinity, 48),

            side: const BorderSide(color: AppColors.border),
          ),
        ),

        // New stopover ke liye picker
        if (selectedTarget == stopovers.length && stopovers.length < 5) ...[
          const SizedBox(height: 8),

          buildLocationSelector(),
        ],

        const SizedBox(height: 8),

        Text(
          '${stopovers.length}/5 optional stopovers',

          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // ==========================================
  // FORM BODY
  // ==========================================

  Widget buildForm() {
    final previewKey = routePreviewKey;
    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Center(
          child: Text(
            widget.isDriver ? 'DRIVER MODE' : 'RIDER MODE',

            style: const TextStyle(
              color: AppColors.orange,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),

        const SizedBox(height: 18),

        Text(
          isEditing ? 'Edit Route' : 'Save Route',

          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Save a route you travel often '
          'for quicker trip planning.',

          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),

        const SizedBox(height: 20),

        // Route name
        inputCard(
          TextField(
            controller: nameController,

            enabled: canInteract,

            maxLength: 100,

            decoration: const InputDecoration(
              labelText: 'ROUTE NAME',

              hintText: 'University, Office, etc.',

              border: InputBorder.none,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Origin
        buildPoint(
          label: 'FROM',

          point: origin,

          target: -1,

          color: Colors.green,
        ),

        // Existing stopovers
        for (int i = 0; i < stopovers.length; i++)
          buildPoint(
            label: 'STOPOVER ${i + 1}',

            point: stopovers[i],

            target: i,

            color: AppColors.orange,

            removable: true,
          ),

        buildAddStopover(),

        // Destination
        buildPoint(
          label: 'TO',

          point: destination,

          target: -2,

          color: AppColors.orange,
        ),

        OfflineRoutePreview(
          origin: origin,
          destination: destination,
          stopovers: List<dynamic>.of(stopovers),
          expectedSessionId: widget.expectedSessionId,
          onValidated: (valid) {
            if (mounted) {
              setState(() => validatedRouteKey = valid ? previewKey : null);
            }
          },
        ),

        if (saved)
          const Text(
            'Route saved successfully.',

            style: TextStyle(color: Colors.green),
          ),

        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),

            child: Text(
              errorMessage!,

              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
      ],
    );
  }

  // ==========================================
  // SAVE BUTTON
  // ==========================================

  Widget buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: ElevatedButton(
          onPressed: isSaving
              ? null
              : saved || submissionUncertain
              ? () => Navigator.pop(context, saved)
              : canInteract && selectedTarget == null
              ? saveRoute
              : null,

          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,

            foregroundColor: Colors.white,

            minimumSize: const Size(double.infinity, 54),

            elevation: 0,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          child: isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,

                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.orange,
                  ),
                )
              : Text(
                  saved
                      ? 'Done'
                      : submissionUncertain
                      ? 'Back to Saved Routes'
                      : isEditing
                      ? 'Save Changes'
                      : 'Save Route',
                ),
        ),
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(Icons.error_outline, size: 45, color: Colors.redAccent),

            const SizedBox(height: 12),

            Text(
              sessionInvalid
                  ? errorMessage ?? 'Session unavailable.'
                  : formError ?? 'Unable to load route.',

              textAlign: TextAlign.center,
            ),

            if (!sessionInvalid)
              TextButton(onPressed: loadForm, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving,

      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4F0),

        appBar: AppBar(
          backgroundColor: Colors.white,

          centerTitle: true,

          title: const Text('HumRah'),
        ),

        body: SafeArea(
          child: sessionInvalid
              ? buildError()
              : !foreground || isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.orange),
                )
              : formError != null || !initialized
              ? buildError()
              : buildForm(),
        ),

        bottomNavigationBar:
            foreground &&
                initialized &&
                !sessionInvalid &&
                !isLoading &&
                formError == null
            ? buildSaveButton()
            : null,
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    generation++;
    searchGeneration++;

    WidgetsBinding.instance.removeObserver(this);

    nameController.dispose();

    searchController.dispose();

    api.close();

    super.dispose();
  }
}
