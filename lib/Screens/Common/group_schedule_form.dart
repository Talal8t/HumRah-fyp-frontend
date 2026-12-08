import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/group_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';

class GroupScheduleForm extends StatefulWidget {
  final int groupId;
  final String expectedSessionId;
  final List<Map<String, dynamic>> routes;

  const GroupScheduleForm({
    super.key,
    required this.groupId,
    required this.expectedSessionId,
    required this.routes,
  });

  @override
  State<GroupScheduleForm> createState() => _GroupScheduleFormState();
}

class _GroupScheduleFormState extends State<GroupScheduleForm> {
  final api = ApiService();
  final session = SessionService();
  late final protectedApi = ProtectedApiService(api: api, session: session);
  late final groupService = GroupService(
    protectedApi: protectedApi,
    expectedSessionId: widget.expectedSessionId,
  );

  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final selectedDays = List<bool>.filled(7, false);
  int? routeId;
  TimeOfDay? departure;
  TimeOfDay? windowStart;
  TimeOfDay? windowEnd;
  late DateTime effectiveFrom;
  DateTime? effectiveUntil;
  bool saving = false;
  bool sessionInvalid = false;
  bool outcomeUnknown = false;
  String? errorMessage;
  bool get disabled => saving || sessionInvalid || outcomeUnknown;

  // Device ki timezone se independent Pakistan ki calendar date lo.
  DateTime pakistanToday() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 5));
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    effectiveFrom = pakistanToday();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // Monday 1, Tuesday 2 ... Sunday 64. Selected dinon ka total.
  int get daysOfWeekMask {
    int mask = 0;
    for (int i = 0; i < selectedDays.length; i++) {
      if (selectedDays[i]) mask += 1 << i;
    }
    return mask;
  }

  int minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String dateText(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  void showError(String message) {
    if (mounted) setState(() => errorMessage = message);
  }

  Future<void> selectTime(int field) async {
    if (disabled) return;
    final old = field == 0
        ? departure
        : field == 1
        ? windowStart
        : windowEnd;
    final time = await showTimePicker(
      context: context,
      initialTime: old ?? departure ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (!mounted || disabled || time == null) return;
    setState(() {
      if (field == 0) departure = time;
      if (field == 1) windowStart = time;
      if (field == 2) windowEnd = time;
      errorMessage = null;
    });
  }

  Future<void> selectDate({required bool isEnd}) async {
    if (disabled) return;
    final first = isEnd && effectiveFrom.isAfter(pakistanToday())
        ? effectiveFrom
        : pakistanToday();
    final old = isEnd ? effectiveUntil ?? effectiveFrom : effectiveFrom;
    final last = DateTime(2100, 12, 31);
    if (first.isAfter(last)) {
      showError('Date is outside the supported calendar range.');
      return;
    }
    final date = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: old.isBefore(first)
          ? first
          : old.isAfter(last)
          ? last
          : old,
    );
    if (!mounted || disabled || date == null) return;
    setState(() {
      if (isEnd) {
        effectiveUntil = date;
      } else {
        effectiveFrom = date;
        if (effectiveUntil != null && effectiveUntil!.isBefore(date)) {
          effectiveUntil = null;
        }
      }
      errorMessage = null;
    });
  }

  Future<void> saveSchedule() async {
    if (!mounted || disabled) return;
    final id = routeId;
    final start = windowStart;
    final end = windowEnd;
    final time = departure;
    final mask = daysOfWeekMask;
    final from = effectiveFrom;
    final until = effectiveUntil;
    if (id == null || !widget.routes.any((r) => r['groupRouteId'] == id)) {
      showError('Please select a group route.');
      return;
    }
    if (mask == 0) {
      showError('Select at least one day.');
      return;
    }
    if (start == null || end == null || time == null) {
      showError('Select departure and both window times.');
      return;
    }
    if (minutes(start) > minutes(time) || minutes(end) < minutes(time)) {
      showError('Departure must be within the same-day time window.');
      return;
    }
    if (from.isBefore(pakistanToday()) ||
        (until != null && until.isBefore(from))) {
      showError('Please check the effective date range.');
      return;
    }
    setState(() {
      saving = true;
      errorMessage = null;
    });
    bool attempted = false;
    try {
      await groupService.verifySession();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      // Backend group ownership aur route active status dobara validate karega.
      attempted = true;
      final result = await groupService.createSchedule(
        groupId: widget.groupId,
        groupRouteId: id,
        daysOfWeekMask: mask,
        departureTime: time,
        windowStartTime: start,
        windowEndTime: end,
        effectiveFrom: from,
        effectiveUntil: until,
      );
      await groupService.verifySession();
      if (!mounted) return;
      final scheduleId = result['groupScheduleId'];
      if (scheduleId is! int ||
          scheduleId <= 0 ||
          result['groupId'] != widget.groupId ||
          result['groupRouteId'] != id) {
        throw const FormatException('Invalid schedule creation response.');
      }
      setState(() => saving = false);
      Navigator.pop(context, true);
    } on SessionChangedException {
      if (mounted) {
        setState(() {
          sessionInvalid = true;
          errorMessage = 'Session changed. Close this form.';
        });
      }
    } on ApiResponseException catch (error) {
      if (!mounted) return;
      // Server ka confirmed validation error aur uncertain write alag hain.
      final known = [400, 401, 403, 404, 409, 422].contains(error.statusCode);
      setState(() {
        outcomeUnknown = attempted && !known;
        errorMessage = outcomeUnknown
            ? 'Schedule creation could not be confirmed. Go back and check the refreshed list before trying again.'
            : error.message.toString();
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          outcomeUnknown = attempted;
          errorMessage = attempted
              ? 'Schedule creation could not be confirmed. Go back and check the refreshed list before trying again.'
              : 'Unable to verify the session. Please try again.';
        });
      }
    } finally {
      if (mounted && saving) setState(() => saving = false);
    }
  }

  Widget timeRow(String label, TimeOfDay? value, int field) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(value?.format(context) ?? 'Select time'),
    trailing: const Icon(Icons.access_time, color: AppColors.orange),
    enabled: !disabled,
    onTap: disabled ? null : () => selectTime(field),
  );

  Widget section(String title, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text('HumRah'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Create Schedule',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Plan a weekly commute. Times are Pakistan local time (PKT).',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 18),
            section('Group Route', [
              DropdownButton<int>(
                value: routeId,
                isExpanded: true,
                hint: const Text('Select a group route'),
                items: widget.routes
                    .map(
                      (r) => DropdownMenuItem<int>(
                        value: r['groupRouteId'] as int,
                        child: Text(
                          r['routeName']?.toString() ?? 'Group route',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: disabled
                    ? null
                    : (value) => setState(() {
                        routeId = value;
                        errorMessage = null;
                      }),
              ),
            ]),
            section('Repeat on', [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (int i = 0; i < days.length; i++)
                    FilterChip(
                      label: Text(days[i]),
                      selected: selectedDays[i],
                      selectedColor: const Color(0xFFFFE8DB),
                      checkmarkColor: AppColors.orange,
                      onSelected: disabled
                          ? null
                          : (value) => setState(() {
                              selectedDays[i] = value;
                              errorMessage = null;
                            }),
                    ),
                ],
              ),
            ]),
            section('Departure (PKT)', [
              timeRow('Departure time', departure, 0),
              const Divider(height: 1),
              timeRow('Window start', windowStart, 1),
              const Divider(height: 1),
              timeRow('Window end', windowEnd, 2),
              const Text(
                'Departure must be inside the same-day window.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            ]),
            section('Effective dates', [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Start date'),
                subtitle: Text(dateText(effectiveFrom)),
                trailing: const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.orange,
                ),
                enabled: !disabled,
                onTap: disabled ? null : () => selectDate(isEnd: false),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('End date (optional)'),
                subtitle: Text(
                  effectiveUntil == null
                      ? 'No end date'
                      : dateText(effectiveUntil!),
                ),
                trailing: const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.orange,
                ),
                enabled: !disabled,
                onTap: disabled ? null : () => selectDate(isEnd: true),
              ),
              if (effectiveUntil != null)
                TextButton(
                  onPressed: disabled
                      ? null
                      : () => setState(() => effectiveUntil = null),
                  child: const Text('Remove end date'),
                ),
            ]),
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const Text(
              'This creates a schedule, not a published ride.',
              style: TextStyle(color: AppColors.grey),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: disabled ? null : saveSchedule,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(saving ? 'Creating...' : 'Create Schedule'),
          ),
        ),
      ),
    ),
  );
}
