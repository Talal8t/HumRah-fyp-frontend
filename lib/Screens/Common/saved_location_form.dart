import 'package:flutter/material.dart';

import 'package:fyp/models/location_result.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/services/saved_places_service.dart';

import 'package:fyp/widgets/locationfield.dart';
import 'package:fyp/widgets/location_suggestions.dart';

import 'package:fyp/theme/app_colors.dart';

class SavedLocationForm extends StatefulWidget {
  // Edit ke liye existing location receive hogi
  final Map<String, dynamic>? location;

  // Parent screen ki verified session
  final String expectedSessionId;

  const SavedLocationForm({
    super.key,
    this.location,
    required this.expectedSessionId,
  });

  @override
  State<SavedLocationForm> createState() => _SavedLocationFormState();
}

class _SavedLocationFormState extends State<SavedLocationForm>
    with WidgetsBindingObserver {
  // ==========================================
  // SERVICES
  // ==========================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();

  late final LocationService locationService;

  late final SavedPlacesService savedPlacesService;

  // ==========================================
  // CONTROLLERS
  // ==========================================

  final TextEditingController labelController = TextEditingController();

  final TextEditingController addressController = TextEditingController();

  // ==========================================
  // STATE VARIABLES
  // ==========================================

  List<LocationResult> suggestions = [];

  double? latitude;

  double? longitude;

  bool isSearching = false;

  bool showSuggestions = false;

  bool isSaving = false;

  bool sessionInvalid = false;

  bool foreground = true;

  bool checkingSession = true;

  bool submissionUncertain = false;

  bool saved = false;

  int searchGeneration = 0;

  String? searchError;

  String? errorMessage;

  // Location receive hui hai toh edit mode hai
  bool get isEditing => widget.location != null;

  bool get canInteract =>
      foreground &&
      !checkingSession &&
      !sessionInvalid &&
      !isSaving &&
      !submissionUncertain &&
      !saved;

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

    locationService = LocationService(protectedApi: protectedApi);

    savedPlacesService = SavedPlacesService(protectedApi: protectedApi);

    initializeForm();
  }

  // ==========================================
  // INITIALIZE FORM
  // ==========================================

  Future<void> initializeForm() async {
    try {
      await verifySession();

      if (!mounted) return;

      // Edit mode mein existing values fill karo
      if (isEditing) {
        final location = widget.location!;

        labelController.text = location['label'] as String;

        addressController.text = location['address'] as String;

        latitude = (location['latitude'] as num).toDouble();

        longitude = (location['longitude'] as num).toDouble();
      }

      setState(() {
        checkingSession = !foreground;
      });
    } catch (_) {
      clearSessionData();
    }
  }

  // ==========================================
  // VERIFY SESSION
  // ==========================================

  Future<void> verifySession() async {
    final currentSessionId = await session.getSessionId();

    if (currentSessionId == null ||
        currentSessionId != widget.expectedSessionId) {
      throw SessionChangedException();
    }
  }

  void clearSessionData() {
    if (!mounted) return;

    searchGeneration++;

    setState(() {
      sessionInvalid = true;

      labelController.clear();

      addressController.clear();

      latitude = null;
      longitude = null;

      suggestions = [];

      showSuggestions = false;

      checkingSession = false;

      errorMessage = 'Session unavailable. Please reopen this screen.';
    });
  }

  // ==========================================
  // APPLICATION LIFECYCLE
  // ==========================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;

    if (foreground == resumed) return;

    searchGeneration++;

    setState(() {
      foreground = resumed;

      checkingSession = true;

      suggestions = [];

      showSuggestions = false;

      isSearching = false;
    });

    if (foreground && !sessionInvalid) {
      checkSessionOnResume();
    }
  }

  Future<void> checkSessionOnResume() async {
    try {
      await verifySession();

      if (!mounted || !foreground) return;

      setState(() {
        checkingSession = false;
      });
    } catch (_) {
      clearSessionData();
    }
  }

  // ==========================================
  // ADDRESS CHANGED
  // ==========================================

  void addressChanged(String value) {
    if (!canInteract) return;

    // Purani search response invalidate karo
    searchGeneration++;

    setState(() {
      // Text change ho toh old coordinates invalid hain
      latitude = null;
      longitude = null;

      suggestions = [];

      isSearching = false;

      showSuggestions = false;

      searchError = null;

      errorMessage = null;
    });
  }

  // ==========================================
  // SEARCH LOCATION
  // ==========================================

  Future<void> searchLocations() async {
    if (!canInteract) return;

    final query = addressController.text.trim();

    if (query.length < 2 || query.length > 100) {
      setState(() {
        errorMessage = 'Enter 2 to 100 characters to search.';
      });

      return;
    }

    final currentGeneration = ++searchGeneration;

    setState(() {
      isSearching = true;

      showSuggestions = true;

      suggestions = [];

      searchError = null;

      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground || currentGeneration != searchGeneration) {
        return;
      }

      // Existing offline location search reuse karo
      final data = await locationService.searchLocations(query);

      await verifySession();

      if (!mounted || !foreground || currentGeneration != searchGeneration) {
        return;
      }

      setState(() {
        suggestions = data;
      });
    } on SessionChangedException {
      clearSessionData();
    } catch (_) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (!mounted || !foreground || currentGeneration != searchGeneration) {
        return;
      }

      setState(() {
        searchError = 'Unable to search locations.';
      });
    } finally {
      if (mounted && currentGeneration == searchGeneration) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  // ==========================================
  // SELECT LOCATION
  // ==========================================

  void selectLocation(LocationResult location) {
    if (!canInteract) return;

    searchGeneration++;

    FocusScope.of(context).unfocus();

    setState(() {
      // Actual backend name aur coordinates save karo
      addressController.text = location.name;

      latitude = location.latitude;

      longitude = location.longitude;

      suggestions = [];

      showSuggestions = false;

      isSearching = false;

      errorMessage = null;
    });
  }

  // ==========================================
  // CLOSE SUGGESTIONS
  // ==========================================

  void closeSuggestions() {
    searchGeneration++;

    setState(() {
      showSuggestions = false;

      isSearching = false;

      suggestions = [];

      searchError = null;
    });
  }

  // ==========================================
  // CREATE OR UPDATE LOCATION
  // ==========================================

  Future<void> saveLocation() async {
    if (!canInteract) return;

    final name = labelController.text.trim();

    final address = addressController.text.trim();

    final lat = latitude;

    final lng = longitude;

    if (name.isEmpty || name.length > 100) {
      setState(() {
        errorMessage = 'Enter a valid place label.';
      });

      return;
    }

    if (address.isEmpty || address.length > 300 || lat == null || lng == null) {
      setState(() {
        errorMessage = 'Please select a valid location.';
      });

      return;
    }

    final id = widget.location?['savedLocationId'];

    if (isEditing && (id is! int || id <= 0)) {
      setState(() {
        errorMessage = 'Invalid saved location.';
      });

      return;
    }

    // Pending search responses invalidate karo
    searchGeneration++;

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;

      isSearching = false;

      showSuggestions = false;

      errorMessage = null;
    });

    try {
      await verifySession();

      if (!mounted || !foreground) return;

      if (isEditing) {
        // Existing record update karo
        await savedPlacesService.updateSavedLocation(
          id as int,
          label: name,
          address: address,
          latitude: lat,
          longitude: lng,
        );
      } else {
        // Naya record create karo
        await savedPlacesService.createSavedLocation(
          label: name,
          address: address,
          latitude: lat,
          longitude: lng,
        );
      }

      await verifySession();

      if (!mounted) return;

      setState(() {
        saved = true;
      });
    } on SessionChangedException {
      clearSessionData();
    } catch (e) {
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (!mounted) return;

      if (e is ApiResponseException && e.statusCode == 401) {
        clearSessionData();
        return;
      }

      setState(() {
        if (e is ArgumentError) {
          errorMessage = e.message.toString();
        } else if (e is ApiResponseException &&
            [400, 409].contains(e.statusCode)) {
          errorMessage = e.message.toString();
        } else {
          // POST successful ho sakti hai lekin
          // response receive nahi hua
          submissionUncertain = true;

          errorMessage =
              'Save could not be confirmed. '
              'Return to Saved Places and refresh '
              'before trying again.';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }

    if (mounted &&
        foreground &&
        !checkingSession &&
        !sessionInvalid &&
        saved &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, true);
    }
  }

  // ==========================================
  // REUSABLE INPUT CARD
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
  // FORM UI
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
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),

                    child: Text(
                      errorMessage ?? 'Session unavailable.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : !foreground || checkingSession
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.orange),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),

                  children: [
                    Text(
                      isEditing ? 'Edit Saved Place' : 'Add Saved Place',

                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Save your frequently visited locations.',

                      style: TextStyle(color: AppColors.grey, fontSize: 13),
                    ),

                    const SizedBox(height: 24),

                    inputCard(
                      TextField(
                        controller: labelController,

                        enabled: canInteract,

                        maxLength: 100,

                        textCapitalization: TextCapitalization.words,

                        decoration: const InputDecoration(
                          labelText: 'Place label',

                          hintText: 'Home, Office, University',

                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Existing AppLocationField reuse karo
                    inputCard(
                      AbsorbPointer(
                        absorbing: !canInteract,

                        child: AppLocationField(
                          label: 'LOCATION',

                          hint: 'Search location',

                          controller: addressController,

                          dotColor: AppColors.orange,

                          trailingIcon: Icons.search,

                          onChanged: addressChanged,

                          onIconPressed: searchLocations,
                        ),
                      ),
                    ),

                    if (latitude != null && longitude != null) ...[
                      const SizedBox(height: 10),

                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.green,
                            size: 18,
                          ),

                          SizedBox(width: 6),

                          Text(
                            'Location selected',

                            style: TextStyle(color: Colors.green, fontSize: 12),
                          ),
                        ],
                      ),
                    ],

                    // Existing LocationSuggestions reuse karo
                    if (showSuggestions) ...[
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 270,

                        child: LocationSuggestions(
                          locations: suggestions,

                          isLoading: isSearching,

                          errorMessage: searchError,

                          title: 'Select location',

                          onSelected: selectLocation,

                          onClose: closeSuggestions,
                        ),
                      ),
                    ],

                    if (errorMessage != null) ...[
                      const SizedBox(height: 16),

                      Text(
                        errorMessage!,

                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],
                  ],
                ),
        ),

        bottomNavigationBar: !foreground || checkingSession || sessionInvalid
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: ElevatedButton(
                    onPressed: saved || submissionUncertain
                        ? isSaving
                              ? null
                              : () {
                                  Navigator.pop(context, saved);
                                }
                        : canInteract
                        ? saveLocation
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
                                ? 'Back to Saved Places'
                                : isEditing
                                ? 'Save Changes'
                                : 'Save Place',
                          ),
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
    searchGeneration++;

    WidgetsBinding.instance.removeObserver(this);

    labelController.dispose();

    addressController.dispose();

    api.close();

    super.dispose();
  }
}
