import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/safety_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/services/journey_sharing_service.dart';
import 'package:fyp/widgets/journey_sharing_sheet.dart';

// Driver aur Rider dono apne reports isi common screen mein dekh sakte hain.
class SafetyCentreScreen extends StatefulWidget {
  final String expectedSessionId;

  const SafetyCentreScreen({super.key, required this.expectedSessionId});

  @override
  State<SafetyCentreScreen> createState() => _SafetyCentreScreenState();
}

class _SafetyCentreScreenState extends State<SafetyCentreScreen>
    with WidgetsBindingObserver {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final safetyService = SafetyService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

  List<Map<String, dynamic>> reports = [];
  bool loading = true;
  bool sessionInvalid = false;
  bool openingSharing = false;
  String? errorMessage;
  int loadVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadReports();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background mein private history screen par retain nahi karni.
    if (state != AppLifecycleState.resumed) {
      loadVersion++;
      if (mounted) {
        setState(() {
          reports = [];
          loading = true;
        });
      }
      return;
    }
    if (mounted && !sessionInvalid) loadReports();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    api.close();
    super.dispose();
  }

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  // Naye account ko purane account ke reports display nahi karne.
  void invalidateSession() {
    if (!mounted) return;
    loadVersion++;
    setState(() {
      sessionInvalid = true;
      reports = [];
      loading = false;
      errorMessage = 'Session changed. Please reopen Safety Centre.';
    });
  }

  Future<void> loadReports() async {
    if (!mounted || sessionInvalid || !foreground) return;
    final version = ++loadVersion;
    setState(() {
      loading = true;
      reports = [];
      errorMessage = null;
    });
    try {
      await safetyService.verifySession();
      final data = await safetyService.getMyIssues();
      await safetyService.verifySession();
      if (!mounted || version != loadVersion || !foreground) return;

      // Response ko latest date ke hisaab se sort karo.
      data.sort((a, b) {
        final first = readDate(a['createdAt']);
        final second = readDate(b['createdAt']);
        if (first != null && second != null) {
          final order = second.compareTo(first);
          if (order != 0) return order;
        } else if (first != null) {
          return -1;
        } else if (second != null) {
          return 1;
        }
        return (b['reportId'] as int).compareTo(a['reportId'] as int);
      });
      setState(() => reports = data);
    } on SessionChangedException {
      invalidateSession();
    } on ApiResponseException catch (e) {
      if (!mounted || version != loadVersion) return;
      if (e.statusCode == 401) {
        invalidateSession();
      } else {
        setState(() => errorMessage = e.message.toString());
      }
    } catch (_) {
      if (mounted && version == loadVersion) {
        setState(
          () => errorMessage =
              'Unable to load reports. Check the backend connection and retry.',
        );
      }
    } finally {
      if (mounted && version == loadVersion) {
        setState(() => loading = false);
      }
    }
  }

  // Ride khatam hone ke baad bhi apne links revoke kar sakte hain.
  Future<void> openSharingHistory() async {
    if (openingSharing || sessionInvalid || !foreground) return;
    setState(() => openingSharing = true);
    try {
      await safetyService.verifySession();
      if (!mounted || !foreground) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.white,
        builder: (_) => JourneySharingSheet(
          service: JourneySharingService(
            protectedApi: protectedApi,
            expectedSessionId: widget.expectedSessionId,
          ),
        ),
      );
      await safetyService.verifySession();
    } on SessionChangedException {
      invalidateSession();
    } catch (_) {
      if (mounted) {
        setState(() => errorMessage = 'Unable to open sharing history.');
      }
    } finally {
      if (mounted) setState(() => openingSharing = false);
    }
  }

  // API ki nullable strings ko safe tareeqe se read karo.
  String readText(dynamic value, String fallback) {
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  DateTime? readDate(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    final text = value.trim();
    // SQL datetime mein UTC offset omit ho sakta hai. Backend dates UTC hain.
    final hasZone = RegExp(
      r'(Z|[+-]\d{2}:?\d{2})$',
      caseSensitive: false,
    ).hasMatch(text);
    return DateTime.tryParse(hasZone ? text : '${text}Z')?.toUtc();
  }

  String formatDate(dynamic value) {
    final utc = readDate(value);
    if (utc == null) return 'Date unavailable';
    final pkt = utc.add(const Duration(hours: 5));
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(pkt.day)}/${two(pkt.month)}/${pkt.year} '
        '${two(pkt.hour)}:${two(pkt.minute)} PKT';
  }

  Widget reportCard(Map<String, dynamic> report) {
    final title = readText(report['title'], 'Untitled report');
    final status = readText(report['reportStatus'], 'Status unavailable');
    final description = readText(
      report['description'],
      'No description available.',
    );
    final rideId = report['rideShareId'];
    final bookingId = report['bookingId'];
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.flag_outlined, color: AppColors.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Report #${report['reportId']}',
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 8),
            Text(description),
            const Divider(height: 24),
            if (rideId is int && rideId > 0) Text('Ride #$rideId'),
            if (bookingId is int && bookingId > 0) Text('Booking #$bookingId'),
            Text(
              formatDate(report['createdAt']),
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Status: $status',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Safety Centre'),
        actions: [
          IconButton(
            tooltip: 'Refresh history',
            onPressed: loading || sessionInvalid ? null : loadReports,
            icon: const Icon(Icons.refresh, color: AppColors.orange),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadReports,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Journey safety',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Open the Safety shield during an active journey to record an SOS or report a problem.',
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.all(16),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Important safety information',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'SOS records an incident only. It does not contact emergency services or send an SMS. Seek emergency assistance directly if you are in danger.',
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Reports are kept for recordkeeping. No admin investigation or resolution is provided in this version.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  leading: const Icon(
                    Icons.share_outlined,
                    color: AppColors.orange,
                  ),
                  title: const Text('Journey Sharing History'),
                  subtitle: const Text('View or revoke your temporary links'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: sessionInvalid || openingSharing
                      ? null
                      : openSharingHistory,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Safety History',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your recorded issue reports',
                style: TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 12),
              if (loading && !sessionInvalid)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: AppColors.orange),
                  ),
                )
              else if (errorMessage != null) ...[
                Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                TextButton(
                  onPressed: sessionInvalid
                      ? () => Navigator.pop(context)
                      : loadReports,
                  child: Text(sessionInvalid ? 'Go back' : 'Retry'),
                ),
              ] else if (reports.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No safety reports yet.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...reports.map(reportCard),
            ],
          ),
        ),
      ),
    );
  }
}
