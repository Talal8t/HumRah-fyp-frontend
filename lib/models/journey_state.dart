// Shared rules: UI state backend ke actual status se decide hogi.
class JourneyState {
  static const activeBookings = ['Confirmed', 'Arrived', 'PickedUp'];

  static bool validId(dynamic value) => value is int && value > 0;

  static bool driverCanOpen(Map<String, dynamic>? ride, int rideId) {
    return ride?['rideShareId'] == rideId &&
        ['Scheduled', 'InProgress'].contains(ride?['rideStatus']);
  }

  static bool riderCanOpen(Map<String, dynamic>? booking) {
    return validId(booking?['bookingId']) &&
        validId(booking?['rideShareId']) &&
        [...activeBookings, 'Completed'].contains(booking?['bookingStatus']);
  }

  // Backend ki offset ke baghair date UTC hai.
  static DateTime? utcDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    if (date == null || date.isUtc) return date;
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  // Sirf display ke liye local date aur complete AM/PM format karo.
  static String displayLocalDateTime(
    DateTime? value, {
    String fallback = 'Unavailable',
  }) {
    if (value == null) return fallback;
    return displayDateTimeFields(value.toLocal());
  }

  static String displayPakistanDateTime(dynamic value) {
    final utc = utcDate(value);
    return utc == null
        ? 'Unavailable'
        : '${displayDateTimeFields(utc.add(const Duration(hours: 5)))} PKT';
  }

  // PKT clock ko dobara device timezone mein convert na karein.
  static String displayDateTimeFields(DateTime local) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '${local.day} ${months[local.month - 1]} ${local.year}, '
        '$hour:$minute $period';
  }

  // Backend ki timezone-less date ko existing UTC rule se parse karo.
  static String displayBackendDateTime(dynamic value) {
    return displayLocalDateTime(utcDate(value));
  }

  static DateTime? searchEnd(Map<String, dynamic>? plan) {
    final expiry = utcDate(plan?['expiresAt']);
    final departure = utcDate(plan?['departureWindowEnd']);
    if (expiry == null || departure == null) return null;
    return expiry.isBefore(departure) ? expiry : departure;
  }

  static bool canSearch(Map<String, dynamic>? plan, {DateTime? now}) {
    final end = searchEnd(plan);
    return plan?['planStatus'] == 'Active' &&
        end != null &&
        end.isAfter(now ?? DateTime.now().toUtc());
  }

  static double? remainingProgress(
    Map<String, dynamic>? plan, {
    dynamic startAt,
    DateTime? now,
  }) {
    final start = utcDate(startAt ?? plan?['createdAt']);
    final end = searchEnd(plan);
    if (start == null || end == null) return null;
    final total = end.difference(start).inMilliseconds;
    if (total <= 0) return 0.0;
    final remaining = end
        .difference(now ?? DateTime.now().toUtc())
        .inMilliseconds;
    return (remaining / total).clamp(0.0, 1.0).toDouble();
  }

  // Sirf selected trip aur current rider ke records consider karo.
  static List<Map<String, dynamic>> tripBookings(
    List<Map<String, dynamic>> rows,
    int tripId,
    int userId,
  ) {
    return rows
        .where(
          (row) =>
              row['tripPlanId'] == tripId &&
              row['riderUserId'] == userId &&
              riderCanOpen(row),
        )
        .toList();
  }

  static List<Map<String, dynamic>> pendingRequests(
    List<Map<String, dynamic>> rows,
    int tripId,
    int userId,
  ) {
    return rows
        .where(
          (row) =>
              row['tripPlanId'] == tripId &&
              row['riderUserId'] == userId &&
              validId(row['requestId']) &&
              row['requestStatus'] == 'Pending',
        )
        .toList();
  }

  static bool outgoingRequest(Map<String, dynamic> row) =>
      row['requestType'] == 'RiderRequest' && row['direction'] == 'Outgoing';

  static bool reviewableInvitation(Map<String, dynamic> row) =>
      row['requestType'] == 'DriverInvitation' &&
      row['direction'] == 'Incoming' &&
      row['canAccept'] == true;
}
