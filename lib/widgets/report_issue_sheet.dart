import 'package:flutter/material.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/safety_service.dart';

// Dono modes ke liye aik common report form.
class ReportIssueSheet extends StatefulWidget {
  final int rideId;
  final int? bookingId;
  final SafetyService safetyService;
  final bool Function() journeyStillValid;

  const ReportIssueSheet({
    super.key,
    required this.rideId,
    this.bookingId,
    required this.safetyService,
    required this.journeyStillValid,
  });

  @override
  State<ReportIssueSheet> createState() => _ReportIssueSheetState();
}

class _ReportIssueSheetState extends State<ReportIssueSheet> {
  static const accent = Color(0xFFE86A2A);
  static const danger = Color(0xFFB42318);
  final descriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  String? selectedIssue;
  String? error;
  bool busy = false;
  bool accessLost = false;
  bool submissionUnconfirmed = false;
  Map<String, dynamic>? result;

  // Driver ke liye passenger concern aur rider ke liye driver concern.
  List<String> get categories => [
    'Route concern',
    widget.bookingId == null ? 'Passenger behaviour' : 'Driver behaviour',
    'Vehicle concern',
    'Pickup / drop-off issue',
    widget.bookingId == null ? 'Passenger concern' : 'Co-rider concern',
    'Other',
  ];

  bool get locked =>
      busy || accessLost || submissionUnconfirmed || result != null;

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> verifyAccess() async {
    await widget.safetyService.verifySession();
    if (!mounted || !widget.journeyStillValid()) {
      throw SessionChangedException();
    }
  }

  Future<void> submitReport() async {
    if (locked || !foreground || selectedIssue == null) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    // Await se pehle form ka data save karo.
    final title = selectedIssue!;
    final description = descriptionController.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    bool requestStarted = false;
    try {
      await verifyAccess();
      if (!foreground) {
        if (mounted) setState(() => error = 'Return to the app to submit.');
        return;
      }
      requestStarted = true;
      final data = await widget.safetyService.reportIssue(
        rideId: widget.rideId,
        bookingId: widget.bookingId,
        title: title,
        description: description,
      );
      await verifyAccess();
      if (!mounted) return;
      setState(() => result = data);
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          accessLost = true;
          submissionUnconfirmed = requestStarted;
          selectedIssue = null;
          descriptionController.clear();
          result = null;
          error = 'Journey or session changed. Reopen your journey.';
        });
      }
    } on ApiResponseException catch (e) {
      if (mounted) {
        setState(() {
          accessLost = e.accessDenied;
          // Report API idempotent nahi hai. Unconfirmed write dobara na bhejo.
          submissionUnconfirmed = requestStarted;
          error = '${e.message} Report submission was not confirmed.';
          if (accessLost) {
            selectedIssue = null;
            descriptionController.clear();
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          submissionUnconfirmed = requestStarted;
          error = 'Report submission could not be confirmed.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> closeSheet() async {
    if (busy) return;
    if (submissionUnconfirmed) {
      final close = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Submission unconfirmed'),
          content: const Text(
            'The report may already be saved. Verify your own reports before submitting the same incident again.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      if (!mounted || close != true) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final recorded = result != null;
    return PopScope(
      canPop: !busy && !submissionUnconfirmed,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Report a Problem',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                const Text('Record a concern about this journey.'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Reports are stored for recordkeeping. No admin reviews or resolves them in this version. For immediate danger, seek emergency assistance directly.',
                    style: TextStyle(color: danger),
                  ),
                ),
                const SizedBox(height: 12),
                if (!accessLost)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F4F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Current ride #${widget.rideId}${widget.bookingId == null ? '' : ' · Booking #${widget.bookingId}'}',
                    ),
                  ),
                if (!recorded && !accessLost) ...[
                  const SizedBox(height: 16),
                  const Text(
                    "What's the issue?",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  for (final category in categories)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      enabled: !locked,
                      selected: selectedIssue == category,
                      selectedColor: accent,
                      leading: Icon(
                        selectedIssue == category
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selectedIssue == category ? accent : Colors.grey,
                      ),
                      title: Text(category),
                      onTap: locked
                          ? null
                          : () => setState(() => selectedIssue = category),
                    ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descriptionController,
                    enabled: !locked,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Add details (required)',
                      hintText: 'Describe what happened',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Please describe the issue.';
                      if (text.length > 2000) return 'Maximum 2000 characters.';
                      return null;
                    },
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error!, style: const TextStyle(color: danger)),
                ],
                if (submissionUnconfirmed)
                  const Text(
                    'Do not submit the same report again until you verify whether it was saved.',
                  ),
                if (recorded && !accessLost) ...[
                  const SizedBox(height: 20),
                  const Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: Color(0xFF278347),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Report recorded',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text('Report ID: ${result!['reportId']}'),
                  Text('Status: ${result!['status']}'),
                  const Text(
                    'Saved for recordkeeping; no investigation has been initiated.',
                  ),
                ],
                const SizedBox(height: 16),
                if (!recorded && !accessLost && !submissionUnconfirmed)
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: accent),
                    onPressed: locked || selectedIssue == null
                        ? null
                        : submitReport,
                    child: Text(busy ? 'Submitting…' : 'Submit Report'),
                  ),
                TextButton(
                  onPressed: busy ? null : closeSheet,
                  child: Text(recorded ? 'Done' : 'Close'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
