import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';

class StopoverSheet extends StatefulWidget {
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  final List<Stopover> otherStops;
  final Stopover? initialStopover;

  const StopoverSheet({
    super.key,
    this.pickupPoint,
    this.destinationPoint,
    this.otherStops = const [],
    this.initialStopover,
  });

  @override
  State<StopoverSheet> createState() => _StopoverSheetState();
}

class _StopoverSheetState extends State<StopoverSheet> {
  late final TextEditingController nameController;

  LatLng? selectedPoint;

  // If previous stopover exists, we are editing
  bool get isEditing => widget.initialStopover != null;

  // Both name and map location must be selected
  bool get canSave =>
      selectedPoint != null && nameController.text.trim().isNotEmpty;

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
                  TextField(
                    readOnly: true,

                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Place search comes in the next lesson. '
                            'Select a point on the map.',
                          ),
                        ),
                      );
                    },

                    decoration: InputDecoration(
                      hintText: 'Search for a place (coming later)',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFFF8F6F2),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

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
                      setState(() {});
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
