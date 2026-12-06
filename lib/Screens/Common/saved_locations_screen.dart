import 'package:flutter/material.dart';

import 'package:fyp/Screens/Common/saved_location_form.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/saved_places_service.dart';

import 'package:fyp/theme/app_colors.dart';

class SavedLocationsScreen extends StatefulWidget {
  const SavedLocationsScreen({super.key});

  @override
  State<SavedLocationsScreen> createState() => _SavedLocationsScreenState();
}

class _SavedLocationsScreenState extends State<SavedLocationsScreen>
    with WidgetsBindingObserver {
  // ==========================================
  // SERVICES
  // ==========================================

  final ApiService api = ApiService();

  final SessionService session = SessionService();

  late final SavedPlacesService savedPlacesService;

  // ==========================================
  // STATE VARIABLES
  // ==========================================

  List<Map<String, dynamic>> locations = [];

  bool isLoading = false;

  // Add, edit ya delete operation chal raha hai
  bool isManaging = false;

  bool sessionInvalid = false;

  bool foreground = true;

  int generation = 0;

  String? errorMessage;

  String? loadedSessionId;

  // ==========================================
  // COMPUTED STATE
  // ==========================================

  // Check karo ke user operation perform kar sakta hai
  bool get actionsDisabled =>
      isLoading ||
      isManaging ||
      sessionInvalid ||
      !foreground ||
      errorMessage != null ||
      loadedSessionId == null;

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

    // Screen open hone par saved locations lo
    loadLocations();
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

  // ==========================================
  // CLEAR PRIVATE DATA
  // ==========================================

  void clearSessionData() {
    if (!mounted) return;

    generation++;

    setState(() {
      locations = [];

      sessionInvalid = true;

      errorMessage =
          'Saved places unavailable. '
          'Please reopen this screen.';
    });
  }

  // ==========================================
  // LOAD SAVED LOCATIONS
  // ==========================================

  Future<void> loadLocations() async {
    if (!mounted || !foreground || isLoading || isManaging || sessionInvalid) {
      return;
    }

    final currentGeneration = generation;

    setState(() {
      isLoading = true;

      errorMessage = null;
    });

    try {
      // Current user ki session verify karo
      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      // Backend se saved locations hasil karo
      final data = await savedPlacesService.getSavedLocations();

      // Response receive hone ke baad session check karo
      await verifySession();

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      setState(() {
        locations = data;
      });
    } on SessionChangedException {
      clearSessionData();
    } catch (e) {
      // Failed request ke baad bhi session verify karo
      try {
        await verifySession();
      } catch (_) {
        clearSessionData();
        return;
      }

      if (!mounted || !foreground || currentGeneration != generation) {
        return;
      }

      if (e is ApiResponseException && e.statusCode == 401) {
        clearSessionData();
        return;
      }

      setState(() {
        locations = [];

        errorMessage = e is ApiResponseException
            ? e.message.toString()
            : 'Unable to load saved places.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        // Resume ke baad fresh request chalao
        if (foreground && !sessionInvalid && currentGeneration != generation) {
          loadLocations();
        }
      }
    }
  }

  // ==========================================
  // OPEN ADD OR EDIT LOCATION FORM
  // ==========================================

  Future<void> openLocationForm({Map<String, dynamic>? location}) async {
    if (!mounted || actionsDisabled) {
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

      final sessionId = loadedSessionId!;

      // Location null hai toh Add mode
      // Location available hai toh Edit mode

      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => SavedLocationForm(
            location: location,

            expectedSessionId: sessionId,
          ),
        ),
      );

      // Form se return hone par session verify karo
      await verifySession();
    } on SessionChangedException {
      clearSessionData();
    } catch (_) {
      if (mounted && foreground && !sessionInvalid) {
        showMessage('Unable to open saved place.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isManaging = false;

          locations = [];
        });

        // Database ki latest state retrieve karo
        if (foreground && !sessionInvalid) {
          await loadLocations();
        }
      }
    }
  }

  // ==========================================
  // DELETE SAVED LOCATION
  // ==========================================

  Future<void> deleteLocation(Map<String, dynamic> location) async {
    final id = location['savedLocationId'];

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

      // User se delete confirmation lo
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Delete Saved Place?'),

            content: Text(
              'Are you sure you want to remove '
              '${location['label']} '
              'from your saved places?',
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

                child: const Text('Delete'),
              ),
            ],
          );
        },
      );

      // User ne cancel kiya toh delete nahi karna
      if (!mounted || confirmed != true) {
        return;
      }

      // Delete request se pehle session check karo
      await verifySession();

      if (!mounted ||
          !foreground ||
          currentGeneration != generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Backend DELETE request
      await savedPlacesService.deleteSavedLocation(id);

      // Response ke baad session verify karo
      await verifySession();

      if (!mounted) return;

      if (foreground && currentGeneration == generation) {
        showMessage('Saved place deleted.');
      }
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

      if (foreground) {
        showMessage(
          'Delete could not be confirmed. '
          'Refreshing saved places.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isManaging = false;
        });

        // Delete successful ho ya fail,
        // latest database state retrieve karo
        if (foreground && !sessionInvalid) {
          await loadLocations();
        }
      }
    }
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted || !foreground) return;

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

    // Purani asynchronous response invalidate karo
    generation++;

    setState(() {
      locations = [];

      // Invalid session ka error preserve karo
      if (!sessionInvalid) {
        errorMessage = null;
      }
    });

    // App resume hone par fresh locations retrieve karo
    if (foreground && !sessionInvalid) {
      loadLocations();
    }
  }

  // ==========================================
  // LOCATION ICON
  // ==========================================

  IconData getLocationIcon(String label) {
    final name = label.toLowerCase().trim();

    switch (name) {
      case 'home':
        return Icons.home_outlined;

      case 'office':
      case 'work':
        return Icons.work_outline;

      case 'university':
      case 'college':
      case 'school':
        return Icons.school_outlined;

      default:
        return Icons.location_on_outlined;
    }
  }

  // ==========================================
  // ADD NEW PLACE BUTTON
  // ==========================================

  Widget buildAddButton() {
    return OutlinedButton.icon(
      onPressed: actionsDisabled ? null : () => openLocationForm(),

      icon: const Icon(Icons.add),

      label: const Text(
        'Add New Place',

        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),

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
  // EDIT AND DELETE MENU
  // ==========================================

  Widget buildLocationMenu(Map<String, dynamic> location) {
    return PopupMenuButton<String>(
      enabled: !actionsDisabled,

      icon: const Icon(Icons.more_vert, color: AppColors.grey),

      onSelected: (value) {
        if (value == 'edit') {
          openLocationForm(location: location);
        }

        if (value == 'delete') {
          deleteLocation(location);
        }
      },

      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'edit',

          child: Row(
            children: [
              Icon(Icons.edit_outlined),

              SizedBox(width: 10),

              Text('Edit Place'),
            ],
          ),
        ),

        PopupMenuItem(
          value: 'delete',

          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red),

              SizedBox(width: 10),

              Text('Delete Place', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SAVED LOCATION CARD
  // ==========================================

  Widget buildLocationCard(Map<String, dynamic> location) {
    final name = location['label'].toString();

    final address = location['address'].toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        children: [
          // Location icon
          Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              color: AppColors.cream,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(
              getLocationIcon(name),

              color: AppColors.orange,

              size: 25,
            ),
          ),

          const SizedBox(width: 12),

          // Saved location ki details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  name,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  address,

                  style: const TextStyle(fontSize: 13, color: AppColors.grey),
                ),
              ],
            ),
          ),

          // Edit aur Delete options
          buildLocationMenu(location),
        ],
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
          Icon(Icons.location_on_outlined, size: 60, color: AppColors.orange),

          SizedBox(height: 16),

          Text(
            'No saved places yet',

            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 8),

          Text(
            'Save your frequently visited locations '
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
                  : loadLocations,

              child: const Text('Retry'),
            ),
        ],
      ),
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
              : loadLocations,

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
      // Operation ke darmiyan screen close na karo
      canPop: !isManaging,

      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4F0),

        appBar: buildAppBar(),

        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.orange,

            onRefresh: loadLocations,

            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(20),

              children: [
                const Text(
                  'Saved Places',

                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Quickly access your frequently '
                  'visited locations.',

                  style: TextStyle(color: AppColors.grey, fontSize: 13),
                ),

                const SizedBox(height: 20),

                // Add New Place button
                buildAddButton(),

                const SizedBox(height: 16),

                // Screen ki current state display karo
                if (sessionInvalid)
                  buildError()
                else if (!foreground || isLoading || isManaging)
                  buildLoading()
                else if (errorMessage != null)
                  buildError()
                else if (locations.isEmpty)
                  buildEmptyState()
                else
                  for (final location in locations) buildLocationCard(location),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // RELEASE RESOURCES
  // ==========================================

  @override
  void dispose() {
    generation++;

    WidgetsBinding.instance.removeObserver(this);

    api.close();

    super.dispose();
  }
}
