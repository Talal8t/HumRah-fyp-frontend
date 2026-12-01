import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';

import 'dart:async';

import 'package:fyp/models/location_result.dart';
import 'package:fyp/services/location_service.dart';
import 'package:fyp/widgets/location_suggestions.dart';

class StopoverSheet extends StatefulWidget {
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;
  final LocationService locationService;
  final List<Stopover> otherStops;
  final Stopover? initialStopover;

  const StopoverSheet({
    super.key,
    this.pickupPoint,
    this.destinationPoint,
    this.otherStops = const [],
    this.initialStopover,
    required this.locationService,
  });

  @override
  State<StopoverSheet> createState() => _StopoverSheetState();
}

class _StopoverSheetState extends State<StopoverSheet> {
  // Place search text controller
  final searchController = TextEditingController();

  // Debounced search
  Timer? _searchTimer;

  // Actual location suggestions
  List<LocationResult> _searchResults = [];

  bool _showSuggestions = false;

  bool _isSearching = false;

  bool _isFindingName = false;

  String? _searchError;

  // Purane API responses ignore karo
  int _searchVersion = 0;

  int _selectionVersion = 0;
  late final TextEditingController nameController;

  LatLng? selectedPoint;

  // If previous stopover exists, we are editing
  bool get isEditing => widget.initialStopover != null;

  // Both name and map location must be selected
  bool get canSave =>
      selectedPoint != null &&
      nameController.text.trim().isNotEmpty &&
      !_isFindingName;
  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialStopover?.name ?? '',
    );

    selectedPoint = widget.initialStopover?.point;
  }

  @override
  void dispose() {
    // Pending search timer cancel karo
    _searchTimer?.cancel();

    _searchVersion++;

    _selectionVersion++;

    searchController.dispose();

    nameController.dispose();

    super.dispose();
  }

  // Called when a map point is selected
  void choosePoint(LatLng point) {
    setState(() {
      selectedPoint = point;
    });
  }

  // Open larger map for selecting a point
  Future<void> openFullMap() async {
    FocusScope.of(context).unfocus();
    final LatLng? point = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (fullMapContext) {
          return Scaffold(
            appBar: AppBar(title: const Text('Choose stopover point')),

            body: RouteMap(
              pickupPoint: widget.pickupPoint,
              destinationPoint: widget.destinationPoint,
              stopovers: widget.otherStops,
              selectedPoint: selectedPoint,

              onMapTap: (tappedPoint) {
                Navigator.pop(fullMapContext, tappedPoint);
              },
            ),
          );
        },
      ),
    );

    if (!mounted || point == null) return;

    choosePoint(point);
  }

  void searchPlaces(String value) {
    _searchTimer?.cancel();

    final version = ++_searchVersion;

    // Purani reverse-geocoding request invalidate karo
    _selectionVersion++;

    final query = value.trim();

    setState(() {
      // New search par purani selection clear karo
      selectedPoint = null;

      nameController.clear();

      _isFindingName = false;

      _searchResults = [];

      _showSuggestions = query.length >= 2;

      _isSearching = query.length >= 2 && query.length <= 100;

      _searchError = query.length > 100
          ? 'Search must not exceed 100 characters.'
          : null;
    });

    if (query.length < 2 || query.length > 100) {
      return;
    }

    // Typing stop hone ke 400ms baad backend call karo
    _searchTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await widget.locationService.searchLocations(query);

        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _searchResults = results;

          _isSearching = false;
        });
      } on StateError catch (e) {
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _searchError = e.message;

          _isSearching = false;
        });
      } catch (e) {
        if (!mounted || version != _searchVersion) {
          return;
        }

        setState(() {
          _searchError = 'Unable to search locations.';

          _isSearching = false;
        });
      }
    });
  }

  void closeSearch() {
    _searchTimer?.cancel();

    _searchVersion++;

    if (!mounted) return;

    setState(() {
      _showSuggestions = false;

      _isSearching = false;

      _searchResults = [];

      _searchError = null;
    });
  }

  void selectSearchResult(LocationResult location) {
    // Purani reverse-geocoding request invalidate karo
    _selectionVersion++;

    closeSearch();

    FocusScope.of(context).unfocus();

    setState(() {
      // Actual location coordinates
      selectedPoint = location.point;

      // Actual backend location name
      nameController.text = location.name;

      searchController.text = location.name;

      _isFindingName = false;
    });
  }

  // Save and return the stopover to previous screen
  void saveStopover() {
    if (!canSave) return;

    final stop = Stopover(
      name: nameController.text.trim(),
      point: selectedPoint!,
    );

    Navigator.pop(context, stop);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFEFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      child: Column(
        children: [
          const SizedBox(height: 12),

          // SMALL DRAG HANDLE
          Container(
            width: 40,
            height: 4,

            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 12),

          // SCROLLABLE CONTENT
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADING AND CLOSE BUTTON
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEditing ? 'Edit stopover' : 'Add a stopover',

                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Choose a stop along your journey.',
                    style: TextStyle(color: AppColors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 20),

                  // PLACE SEARCH - NEXT LESSON
                  // Actual backend location search
                  TextField(
                    controller: searchController,

                    onChanged: searchPlaces,

                    textCapitalization: TextCapitalization.words,

                    decoration: InputDecoration(
                      hintText: 'Search for a place',

                      prefixIcon: const Icon(Icons.search),

                      filled: true,

                      fillColor: const Color(0xFFF8F6F2),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  // Actual database suggestions
                  if (_showSuggestions) ...[
                    const SizedBox(height: 8),

                    SizedBox(
                      height: 200,

                      child: LocationSuggestions(
                        locations: _searchResults,

                        isLoading: _isSearching,

                        errorMessage: _searchError,

                        title: 'Select stopover',

                        onSelected: selectSearchResult,

                        onClose: () {
                          closeSearch();

                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // MAP
                  SizedBox(
                    height: 244,

                    child: RouteMap(
                      pickupPoint: widget.pickupPoint,
                      destinationPoint: widget.destinationPoint,
                      selectedPoint: selectedPoint,
                      stopovers: widget.otherStops,

                      onMapTap: choosePoint,
                      onExpand: openFullMap,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Select a point on the map',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Reverse geocoding chal rahi ho to loading message dikhao
                  if (_isFindingName)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),

                      child: Text(
                        'Finding nearby location...',
                        style: TextStyle(fontSize: 12, color: AppColors.orange),
                      ),
                    ),

                  // SELECTED COORDINATES
                  Text(
                    selectedPoint == null
                        ? 'No point selected'
                        : 'Selected: '
                              '${selectedPoint!.latitude.toStringAsFixed(5)}, '
                              '${selectedPoint!.longitude.toStringAsFixed(5)}',

                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Stopover name',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // NAME FIELD
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,

                    onChanged: (_) {
                      // User ne manually name change kiya hai
                      // Pending reverse response isko overwrite na kare
                      _selectionVersion++;

                      setState(() {
                        _isFindingName = false;
                      });
                    },

                    decoration: InputDecoration(
                      hintText: 'e.g. Faizabad Interchange',
                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FIXED BOTTOM BUTTON
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),

            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),

            child: AppButton(
              title: isEditing ? 'Save Changes' : 'Add Stopover',
              height: 54,
              borderRadius: 12,
              onPressed: canSave ? saveStopover : null,
            ),
          ),
        ],
      ),
    );
  }
}
