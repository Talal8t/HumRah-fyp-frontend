import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/routemap.dart';
import 'package:fyp/widgets/stopoversheet.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverRouteStopoversScreen extends StatefulWidget {
  final String pickupText;
  final String destinationText;

  final LatLng? pickupPoint;
  final LatLng? destinationPoint;

  const DriverRouteStopoversScreen({
    super.key,
    required this.pickupText,
    required this.destinationText,
    this.pickupPoint,
    this.destinationPoint,
  });

  @override
  State<DriverRouteStopoversScreen> createState() =>
      _DriverRouteStopoversScreenState();
}

class _DriverRouteStopoversScreenState
    extends State<DriverRouteStopoversScreen> {
  // TEXT FIELD CONTROLLERS
  late final TextEditingController pickupController;
  late final TextEditingController destinationController;

  // LOCATION COORDINATES
  LatLng? pickupPoint;
  LatLng? destinationPoint;

  // LIST OF STOPOVERS
  final List<Stopover> stopovers = [];

  bool get canContinue {
    return pickupController.text.trim().isNotEmpty &&
        destinationController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    // Receive locations from Driver Home
    pickupController = TextEditingController(text: widget.pickupText);

    destinationController = TextEditingController(text: widget.destinationText);

    pickupPoint = widget.pickupPoint;
    destinationPoint = widget.destinationPoint;
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  // =====================================
  // ADD OR EDIT STOPOVER
  // =====================================

  Future<void> openStopoverSheet({int? editIndex}) async {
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
              pickupPoint: pickupPoint,
              destinationPoint: destinationPoint,

              // Don't duplicate the stop we're editing
              otherStops: [
                for (int i = 0; i < stopovers.length; i++)
                  if (i != editIndex) stopovers[i],
              ],

              // null = new stopover
              // existing stop = edit
              initialStopover: editIndex == null ? null : stopovers[editIndex],
            ),
          ),
        );
      },
    );

    // User may close without saving
    if (!mounted || result == null) return;

    setState(() {
      if (editIndex == null) {
        // ADD NEW STOPOVER
        stopovers.add(result);
      } else {
        // UPDATE EXISTING STOPOVER
        stopovers[editIndex] = result;
      }
    });
  }

  // =====================================
  // CHANGE STOPOVER ORDER
  // =====================================

  void moveStopover(int from, int to) {
    if (to < 0 || to >= stopovers.length) return;

    setState(() {
      final stop = stopovers.removeAt(from);
      stopovers.insert(to, stop);
    });
  }

  // =====================================
  // DELETE STOPOVER
  // =====================================

  Future<void> deleteStopover(int index) async {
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

    setState(() {
      stopovers.removeAt(index);
    });
  }

  // =====================================
  // SHOW SIMPLE MESSAGE
  // =====================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // EXPAND MAP
  // =====================================

  void openExpandedMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return Scaffold(
            appBar: AppBar(title: const Text('Journey map')),

            body: RouteMap(
              pickupPoint: pickupPoint,
              destinationPoint: destinationPoint,
              stopovers: stopovers,
            ),
          );
        },
      ),
    );
  }

  // =====================================
  // CUSTOM PICKUP / DESTINATION FIELD
  // =====================================

  Widget routeField({
    required String label,
    required Color dotColor,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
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
                onChanged: onChanged,

                style: const TextStyle(fontSize: 14, color: AppColors.black),

                decoration: const InputDecoration(
                  hintText: 'Enter location',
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
  // CUSTOM STOPOVER CARD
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
                // STOPOVER NUMBER
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.deepPurple,

                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(width: 10),

                // STOPOVER NAME AND COORDINATES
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

                // EDIT BUTTON
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    openStopoverSheet(editIndex: index);
                  },
                ),

                // DELETE BUTTON
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  onPressed: () {
                    deleteStopover(index);
                  },
                ),
              ],
            ),

            // REORDER BUTTONS
            if (stopovers.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,

                children: [
                  const Text(
                    'Order:',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),

                  // MOVE UP
                  IconButton(
                    tooltip: 'Move earlier',
                    onPressed: index == 0
                        ? null
                        : () {
                            moveStopover(index, index - 1);
                          },

                    icon: const Icon(Icons.arrow_upward, size: 19),
                  ),

                  // MOVE DOWN
                  IconButton(
                    tooltip: 'Move later',
                    onPressed: index == stopovers.length - 1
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

  // =====================================
  // MAIN BUILD METHOD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),

      body: SafeArea(
        child: Column(
          children: [
            // FIXED CUSTOM NAVBAR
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

            // SCROLLABLE ROUTE CONTENT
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

                    // PICKUP AND DESTINATION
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

                            onChanged: (_) {
                              setState(() {
                                // Typed text not geocoded yet
                                pickupPoint = null;
                              });
                            },
                          ),

                          const Divider(height: 24),

                          routeField(
                            label: 'DESTINATION',
                            dotColor: AppColors.orange,
                            controller: destinationController,

                            onChanged: (_) {
                              setState(() {
                                destinationPoint = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ADD STOPOVER BUTTON
                    TextButton.icon(
                      onPressed: () {
                        openStopoverSheet();
                      },

                      icon: const Icon(Icons.add),
                      label: const Text('Add stopover'),

                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.orange,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // MAP
                    SizedBox(
                      height: 244,

                      child: RouteMap(
                        pickupPoint: pickupPoint,
                        destinationPoint: destinationPoint,
                        stopovers: stopovers,
                        onExpand: openExpandedMap,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // STOPOVER STATUS
                    Text(
                      stopovers.isEmpty
                          ? 'No stopovers added · Stops are optional'
                          : '${stopovers.length} stopover(s) · '
                                'Use arrows to change order',

                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ALL CONFIRMED STOPOVERS
                    for (int i = 0; i < stopovers.length; i++) stopoverCard(i),
                  ],
                ),
              ),
            ),

            // FIXED CONTINUE BUTTON
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'Continue',
                height: 54,
                borderRadius: 12,

                onPressed: canContinue
                    ? () {
                        showMessage(
                          'Next: Vehicle & Seats screen '
                          '(coming later)',
                        );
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
