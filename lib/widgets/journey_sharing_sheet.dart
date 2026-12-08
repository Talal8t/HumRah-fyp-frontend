import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/services/journey_sharing_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/theme/app_colors.dart';

// Ride Safety se link create hoga; Safety Centre se sirf history/manage hoga.
class JourneySharingSheet extends StatefulWidget {
  final JourneySharingService service;
  final int? rideId;
  final int? bookingId;
  final bool Function()? journeyStillValid;

  const JourneySharingSheet({
    super.key,
    required this.service,
    this.rideId,
    this.bookingId,
    this.journeyStillValid,
  });

  @override
  State<JourneySharingSheet> createState() => _JourneySharingSheetState();
}

class _JourneySharingSheetState extends State<JourneySharingSheet>
    with WidgetsBindingObserver {
  int minutes = 60;
  bool includeOwnLocation = false;
  bool busy = false;
  bool invalidSession = false;
  bool historyLoaded = false;
  bool creationUnconfirmed = false;
  bool reviewRequired = false;
  int version = 0;
  String? message;
  String? error;
  Map<String, dynamic>? createdShare;
  List<Map<String, dynamic>> shares = [];

  bool get foreground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  bool get canCreate =>
      widget.rideId != null && widget.journeyStillValid?.call() == true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadShares();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      // Secret link aur purana account data background mein clear karna hai.
      version++;
      if (mounted) {
        setState(() {
          createdShare = null;
          shares = [];
          historyLoaded = false;
          message = null;
        });
      }
    } else if (!busy && !invalidSession) {
      loadShares();
    }
  }

  void invalidateSession() {
    if (!mounted) return;
    version++;
    setState(() {
      invalidSession = true;
      createdShare = null;
      shares = [];
      historyLoaded = false;
      error = 'Session changed. Reopen Journey Sharing.';
      message = null;
    });
  }

  DateTime? readDate(dynamic value) {
    if (value is! String) return null;
    // Backend ke UTC timestamps ko Pakistan time mein display karna hai.
    final hasZone = RegExp(
      r'(Z|[+-]\d{2}:?\d{2})$',
      caseSensitive: false,
    ).hasMatch(value);
    return DateTime.tryParse(hasZone ? value : '${value}Z')?.toUtc();
  }

  String dateText(dynamic value) {
    final date = readDate(value)?.add(const Duration(hours: 5));
    if (date == null) return 'Unavailable';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)} PKT';
  }

  bool unexpired(Map<String, dynamic> row) {
    final expiry = readDate(row['expiresAt']);
    return expiry != null && expiry.isAfter(DateTime.now().toUtc());
  }

  // GET se server ki current records hasil karo. Raw token list mein nahi hota.
  Future<void> readShares(int requestVersion) async {
    final data = await widget.service.getMyShares();
    await widget.service.verifySession();
    if (!mounted || !foreground || requestVersion != version) return;
    data.sort(
      (a, b) => (b['shareRideId'] as int).compareTo(a['shareRideId'] as int),
    );
    setState(() {
      shares = data;
      historyLoaded = true;
      // Unknown create ke baad pehle user records review karega.
      if (creationUnconfirmed) reviewRequired = true;
      final created = createdShare;
      if (created != null &&
          !data.any(
            (row) =>
                row['shareRideId'] == created['shareRideId'] &&
                row['revokedAt'] == null &&
                unexpired(row),
          )) {
        createdShare = null;
      }
    });
  }

  // Har operation aik waqt mein aik hi chalega.
  bool startOperation() {
    if (busy || invalidSession || !foreground || !mounted) return false;
    setState(() {
      busy = true;
      error = null;
      message = null;
    });
    return true;
  }

  void finishOperation(int requestVersion) {
    if (!mounted) return;
    setState(() => busy = false);
    // Background se wapas aane par fresh history load karo.
    if (requestVersion != version && foreground && !invalidSession) {
      loadShares();
    }
  }

  void handleError(Object e, String fallback, int requestVersion) {
    if (e is SessionChangedException ||
        (e is ApiResponseException && e.statusCode == 401)) {
      invalidateSession();
    } else if (mounted && foreground && requestVersion == version) {
      setState(() => error = fallback);
    }
  }

  Future<void> loadShares() async {
    if (!startOperation()) return;
    final requestVersion = ++version;
    setState(() {
      historyLoaded = false;
      shares = [];
    });
    try {
      await readShares(requestVersion);
    } catch (e) {
      handleError(
        e,
        'Unable to load sharing records. Check the connection and refresh.',
        requestVersion,
      );
    } finally {
      finishOperation(requestVersion);
    }
  }

  // Aik dafa POST. Network failure par automatically naya link nahi banana.
  Future<void> createShare() async {
    if (!canCreate ||
        !historyLoaded ||
        creationUnconfirmed ||
        reviewRequired ||
        createdShare != null ||
        !startOperation()) {
      return;
    }
    final requestVersion = version;
    try {
      await widget.service.verifySession();
      if (!mounted || !foreground || requestVersion != version || !canCreate) {
        return;
      }
      setState(() {
        creationUnconfirmed = true;
        historyLoaded = false;
        shares = [];
      });
      final result = await widget.service.createShare(
        rideId: widget.rideId!,
        bookingId: widget.bookingId,
        expiresMinutes: minutes,
        includeOwnLocation: includeOwnLocation,
      );
      await widget.service.verifySession();
      if (!mounted) return;
      setState(() {
        creationUnconfirmed = false;
        if (foreground && requestVersion == version && canCreate) {
          createdShare = result;
          message = 'Link created. Copy it before closing this sheet.';
        }
      });
      if (foreground && requestVersion == version) {
        try {
          await readShares(requestVersion);
        } catch (e) {
          handleError(
            e,
            'Link created, but history refresh failed. Refresh before managing links.',
            requestVersion,
          );
        }
      }
    } catch (e) {
      handleError(
        e,
        'Link creation not confirmed. Refresh records and review them before creating another link.',
        requestVersion,
      );
    } finally {
      finishOperation(requestVersion);
    }
  }

  // Secret token ko sirf user ke explicit Copy button par clipboard mein bhejo.
  Future<void> copyLink() async {
    final share = createdShare;
    if (share == null || !unexpired(share) || !canCreate || !startOperation()) {
      return;
    }
    final requestVersion = version;
    try {
      await widget.service.verifySession();
      if (!mounted ||
          !foreground ||
          requestVersion != version ||
          !canCreate ||
          createdShare != share ||
          !unexpired(share)) {
        return;
      }
      await Clipboard.setData(ClipboardData(text: share['shareUrl'] as String));
      if (mounted && foreground && requestVersion == version) {
        setState(
          () => message = 'Link copied. Share only with someone you trust.',
        );
      }
    } catch (e) {
      handleError(e, 'Unable to copy the link.', requestVersion);
    } finally {
      finishOperation(requestVersion);
    }
  }

  Future<void> revokeShare(int id) async {
    if (!startOperation()) return;
    final requestVersion = version;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Revoke sharing link?'),
          content: const Text(
            'The recipient will no longer be able to use this link after revocation is confirmed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Revoke'),
            ),
          ],
        ),
      );
      if (confirmed != true ||
          !mounted ||
          !foreground ||
          requestVersion != version) {
        return;
      }
      await widget.service.verifySession();
      if (!mounted || !foreground || requestVersion != version) return;
      setState(() {
        if (createdShare?['shareRideId'] == id) createdShare = null;
        shares = [];
        historyLoaded = false;
      });
      await widget.service.revokeShare(id);
      await widget.service.verifySession();
      if (!mounted || !foreground || requestVersion != version) return;
      setState(() => message = 'Link revoked.');
      await readShares(requestVersion);
    } catch (e) {
      handleError(
        e,
        'Revocation or refresh not confirmed. Refresh history to check the link status.',
        requestVersion,
      );
    } finally {
      finishOperation(requestVersion);
    }
  }

  Widget shareCard(Map<String, dynamic> row) {
    final revoked = row['revokedAt'] != null;
    final expired = !unexpired(row);
    final status = revoked
        ? 'Revoked'
        : expired
        ? 'Expired (device time)'
        : 'Not expired or revoked';
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share #${row['shareRideId']} · Ride #${row['rideShareId']}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (row['bookingId'] != null) Text('Booking #${row['bookingId']}'),
            Text(
              row['includeOwnLocation'] == true
                  ? 'Own location permitted'
                  : 'Journey status only',
            ),
            Text('Created: ${dateText(row['createdAt'])}'),
            Text('Expires: ${dateText(row['expiresAt'])}'),
            Text('Status: $status'),
            if (revoked) Text('Revoked: ${dateText(row['revokedAt'])}'),
            if (!revoked)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy || invalidSession
                      ? null
                      : () => revokeShare(row['shareRideId'] as int),
                  child: const Text('Revoke link'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locked =
        busy ||
        invalidSession ||
        creationUnconfirmed ||
        reviewRequired ||
        createdShare != null;
    final result = createdShare;
    final host = result == null
        ? ''
        : Uri.parse(result['shareUrl'] as String).host;
    final localOnly = [
      'localhost',
      '127.0.0.1',
      '::1',
      '10.0.2.2',
    ].contains(host);
    return PopScope(
      canPop: !busy,
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.85,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.rideId == null ? 'Sharing History' : 'Share Ride',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh sharing history',
                    onPressed: busy || invalidSession ? null : loadShares,
                    icon: const Icon(Icons.refresh, color: AppColors.orange),
                  ),
                ],
              ),
              const Text(
                'Anyone with the secret link may see the permitted journey information until access ends. Share only with trusted people.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Both devices must be able to reach the same server. Internet is not required on the local network. This is not an emergency tracking service.',
              ),
              if (widget.rideId != null && !invalidSession) ...[
                const Divider(height: 24),
                Text(
                  'Current ride #${widget.rideId}${widget.bookingId == null ? '' : ' · Booking #${widget.bookingId}'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (!canCreate)
                  const Text(
                    'Journey no longer available for creating or copying links.',
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Sharing option',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeOwnLocation,
                  activeColor: AppColors.orange,
                  onChanged: locked
                      ? null
                      : (value) =>
                            setState(() => includeOwnLocation = value == true),
                  title: const Text('Include my own location'),
                  subtitle: const Text(
                    'Only if available and permitted by existing tracking settings. Unchecked shares journey status only.',
                  ),
                ),
                DropdownButtonFormField<int>(
                  initialValue: minutes,
                  decoration: const InputDecoration(
                    labelText: 'Link expiry',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 15, child: Text('15 minutes')),
                    DropdownMenuItem(value: 30, child: Text('30 minutes')),
                    DropdownMenuItem(value: 60, child: Text('1 hour')),
                    DropdownMenuItem(value: 120, child: Text('2 hours')),
                  ],
                  onChanged: locked
                      ? null
                      : (value) {
                          if (value != null) setState(() => minutes = value);
                        },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.orange,
                  ),
                  onPressed: locked || !historyLoaded || !canCreate
                      ? null
                      : createShare,
                  child: const Text('Create sharing link'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 12),
                  Text('Share #${result['shareRideId']}'),
                  Text('Expires: ${dateText(result['expiresAt'])}'),
                  if (localOnly)
                    const Text(
                      'Warning: this backend address is local to the device/emulator. Configure a reachable LAN IP for another phone.',
                      style: TextStyle(color: Colors.red),
                    ),
                  const Text(
                    'The original token cannot be retrieved from history after this sheet closes or the app goes into the background.',
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        busy ||
                            !canCreate ||
                            !unexpired(result) ||
                            !historyLoaded
                        ? null
                        : copyLink,
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy link'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => revokeShare(result['shareRideId'] as int),
                    child: const Text('Revoke this link'),
                  ),
                ],
                if (creationUnconfirmed)
                  const Text(
                    'A link may already exist. Refresh history and review records before creating another.',
                  ),
                if (reviewRequired && historyLoaded)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            creationUnconfirmed = false;
                            reviewRequired = false;
                          }),
                    child: const Text('I reviewed the sharing records'),
                  ),
              ],
              if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(message!),
                ),
              if (busy) const LinearProgressIndicator(color: AppColors.orange),
              const Divider(height: 24),
              const Text(
                'Your sharing records',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const Text(
                'History does not contain the secret link. The server determines actual access.',
              ),
              if (historyLoaded && shares.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No sharing records yet.'),
                ),
              if (historyLoaded) ...shares.map(shareCard),
              const SizedBox(height: 16),
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
