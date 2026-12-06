import 'dart:convert';

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:fyp/models/stopover.dart';
import 'package:fyp/services/protected_api_service.dart';

// Groups ki tamam REST API calls aik class mein rakho.
// UI data display karegi; asli permission checks backend karega.
class GroupService {
  final ProtectedApiService protectedApi;

  // Jis session mein Groups screen open hui, usi session ka data use karo.
  final String expectedSessionId;

  GroupService({required this.protectedApi, required this.expectedSessionId});

  static const String _basePath = '/api/groups';

  // =====================================
  // GROUPS AND MEMBERSHIP
  // =====================================

  // 1. Logged-in user ke active groups hasil karo.
  Future<List<Map<String, dynamic>>> getMyGroups() async {
    final response = await _send(() => protectedApi.get(_basePath));
    return _readList(response);
  }

  // 2. Naya group create karo. Creator ID backend JWT se lega.
  Future<Map<String, dynamic>> createGroup({
    required String groupName,
    String? description,
  }) async {
    final data = _groupBody(groupName, description);
    final response = await _send(() => protectedApi.post(_basePath, data));
    return _readRecord(response);
  }

  // 3. Group ki details aur active members ki IDs retrieve karo.
  Future<Map<String, dynamic>> getGroup(int groupId) async {
    final path = _groupPath(groupId);
    final response = await _send(() => protectedApi.get(path));
    return _readRecord(response);
  }

  // 4. Creator group ka naam aur description update kar sakta hai.
  Future<Map<String, dynamic>> updateGroup({
    required int groupId,
    required String groupName,
    String? description,
  }) async {
    final path = _groupPath(groupId);
    final data = _groupBody(groupName, description);
    final response = await _send(() => protectedApi.put(path, data));
    return _readRecord(response);
  }

  // 5. Active member group leave kar sakta hai. Creator nahi.
  Future<void> leaveGroup(int groupId) async {
    final path = '${_groupPath(groupId)}/leave';
    final response = await _send(() => protectedApi.post(path, {}));
    _expectStatus(response, 204);
  }

  // 6. Creator kisi doosre member ko remove kar sakta hai.
  Future<void> removeMember(int groupId, int memberUserId) async {
    _requireId(memberUserId);
    final path = '${_groupPath(groupId)}/members/$memberUserId';
    final response = await _send(() => protectedApi.delete(path));
    _expectStatus(response, 204);
  }

  // 7. Group deactivate karo; backend outstanding rides check karega.
  Future<void> deactivateGroup(int groupId) async {
    final path = '${_groupPath(groupId)}/deactivate';
    final response = await _send(() => protectedApi.post(path, {}));
    _expectStatus(response, 204);
  }

  // =====================================
  // GROUP INVITATIONS
  // =====================================

  // 8. Existing HumRah user ko uski database ID se invite karo.
  Future<Map<String, dynamic>> inviteUser({
    required int groupId,
    required int receiverUserId,
  }) async {
    _requireId(receiverUserId);
    final path = '${_groupPath(groupId)}/invitations';
    final response = await _send(
      () => protectedApi.post(path, {'receiverUserId': receiverUserId}),
    );
    return _readRecord(response);
  }

  // 9. Sent aur received invitations aik hi endpoint se aati hain.
  Future<List<Map<String, dynamic>>> getInvitations() async {
    final response = await _send(
      () => protectedApi.get('$_basePath/invitations'),
    );
    return _readList(response);
  }

  // 10. Received invitation accept karo.
  Future<Map<String, dynamic>> acceptInvitation(int invitationId) async {
    _requireId(invitationId);
    final response = await _send(
      () =>
          protectedApi.post('$_basePath/invitations/$invitationId/accept', {}),
    );
    return _readRecord(response);
  }

  // 11. Received invitation reject karo.
  Future<Map<String, dynamic>> rejectInvitation(int invitationId) async {
    _requireId(invitationId);
    final response = await _send(
      () =>
          protectedApi.post('$_basePath/invitations/$invitationId/reject', {}),
    );
    return _readRecord(response);
  }

  // =====================================
  // GROUP ROUTES
  // =====================================

  // 12. Creator reusable route template save karega.
  Future<Map<String, dynamic>> createRoute({
    required int groupId,
    required String routeName,
    required String origin,
    required String destination,
    required LatLng pickup,
    required LatLng dropOff,
    List<Stopover> stops = const [],
  }) async {
    if (stops.length > 5) {
      throw StateError('Maximum five stopovers are allowed.');
    }

    final path = '${_groupPath(groupId)}/routes';
    final data = <String, dynamic>{
      'routeName': _requiredText(routeName, 100, 'Route name'),
      'origin': _requiredText(origin, 200, 'Origin'),
      'destination': _requiredText(destination, 200, 'Destination'),
      'pickup': _coordinate(pickup),
      'dropOff': _coordinate(dropOff),
      // List ka order backend StopOrder mein save karega.
      'stops': stops
          .map(
            (stop) => {
              'locationName': _requiredText(stop.name, 200, 'Stopover name'),
              'location': _coordinate(stop.point),
            },
          )
          .toList(),
    };

    // Backend OSRM call karta hai, is liye routing timeout use karo.
    final response = await _send(
      () => protectedApi.post(
        path,
        data,
        timeout: ProtectedApiService.routingTimeout,
      ),
    );
    return _readRecord(response);
  }

  // 13. Group ke active route templates retrieve karo.
  Future<List<Map<String, dynamic>>> getRoutes(int groupId) async {
    final path = '${_groupPath(groupId)}/routes';
    final response = await _send(() => protectedApi.get(path));
    return _readList(response);
  }

  // 14. Route deactivate karo. Existing published rides delete nahi hoti.
  Future<void> deactivateRoute(int groupId, int routeId) async {
    _requireId(routeId);
    final path = '${_groupPath(groupId)}/routes/$routeId/deactivate';
    final response = await _send(() => protectedApi.post(path, {}));
    _expectStatus(response, 204);
  }

  // =====================================
  // GROUP SCHEDULES
  // =====================================

  // 15. Weekly schedule template save karo, actual ride publish nahi hoti.
  Future<Map<String, dynamic>> createSchedule({
    required int groupId,
    required int groupRouteId,
    required int daysOfWeekMask,
    required TimeOfDay departureTime,
    required TimeOfDay windowStartTime,
    required TimeOfDay windowEndTime,
    required DateTime effectiveFrom,
    DateTime? effectiveUntil,
  }) async {
    _requireId(groupRouteId);
    if (daysOfWeekMask < 1 || daysOfWeekMask > 127) {
      throw StateError('Please select at least one valid weekday.');
    }
    if (_minutes(windowStartTime) > _minutes(departureTime) ||
        _minutes(windowEndTime) < _minutes(departureTime)) {
      throw StateError('Departure must be within the same-day time window.');
    }

    // Date picker se selected calendar date lo, timezone conversion nahi karni.
    final startDate = _date(effectiveFrom);
    final endDate = effectiveUntil == null ? null : _date(effectiveUntil);
    final pakistanToday = _date(
      DateTime.now().toUtc().add(const Duration(hours: 5)),
    );
    if (startDate.compareTo(pakistanToday) < 0 ||
        (endDate != null && endDate.compareTo(startDate) < 0)) {
      throw StateError('Invalid schedule date range.');
    }

    final path = '${_groupPath(groupId)}/schedules';
    final data = <String, dynamic>{
      'groupRouteId': groupRouteId,
      'daysOfWeekMask': daysOfWeekMask,
      // TimeOnly: Pakistan wall-clock time (HH:mm:ss), UTC timestamp nahi.
      'departureTime': _time(departureTime),
      'windowStartTime': _time(windowStartTime),
      'windowEndTime': _time(windowEndTime),
      'effectiveFrom': startDate,
      'effectiveUntil': endDate,
    };
    final response = await _send(() => protectedApi.post(path, data));
    return _readRecord(response);
  }

  // 16. Group ke active schedules retrieve karo.
  Future<List<Map<String, dynamic>>> getSchedules(int groupId) async {
    final path = '${_groupPath(groupId)}/schedules';
    final response = await _send(() => protectedApi.get(path));
    return _readList(response);
  }

  // 17. Recurring schedule deactivate karo.
  Future<void> deactivateSchedule(int groupId, int scheduleId) async {
    _requireId(scheduleId);
    final path = '${_groupPath(groupId)}/schedules/$scheduleId/deactivate';
    final response = await _send(() => protectedApi.post(path, {}));
    _expectStatus(response, 204);
  }

  // 18. Agle selected dinon ki derived occurrences retrieve karo.
  Future<List<Map<String, dynamic>>> getOccurrences({
    required int groupId,
    required int scheduleId,
    int days = 14,
  }) async {
    _requireId(scheduleId);
    if (days < 1 || days > 31) {
      throw StateError('Days must be between 1 and 31.');
    }
    final path =
        '${_groupPath(groupId)}/schedules/$scheduleId/occurrences?days=$days';
    final response = await _send(() => protectedApi.get(path));
    return _readList(response);
  }

  // =====================================
  // COMMON HELPERS
  // =====================================

  // Purani screen ka data naye account mein use na karo.
  Future<void> verifySession() async {
    final id = await protectedApi.session.getSessionId();
    if (id == null || id.isEmpty || id != expectedSessionId) {
      throw SessionChangedException();
    }
  }

  // Har request se pehle aur baad original session check karo.
  // ProtectedApiService actual token, refresh aur request binding manage karta hai.
  Future<http.Response> _send(
    Future<http.Response> Function() operation,
  ) async {
    await verifySession();
    try {
      final response = await operation();
      await verifySession();
      return response;
    } catch (_) {
      await verifySession();
      // Uncertain write ko automatic repeat nahi karna.
      rethrow;
    }
  }

  void _requireId(int id) {
    if (id <= 0) throw StateError('Invalid record ID.');
  }

  String _groupPath(int groupId) {
    _requireId(groupId);
    return '$_basePath/$groupId';
  }

  String _requiredText(String value, int maxLength, String label) {
    final text = value.trim();
    if (text.isEmpty || text.length > maxLength) {
      throw StateError('$label must contain 1 to $maxLength characters.');
    }
    return text;
  }

  Map<String, dynamic> _groupBody(String name, String? description) {
    final text = description?.trim();
    if (text != null && text.length > 500) {
      throw StateError('Description must not exceed 500 characters.');
    }
    return {
      'groupName': _requiredText(name, 100, 'Group name'),
      'description': text == null || text.isEmpty ? null : text,
    };
  }

  Map<String, dynamic> _coordinate(LatLng point) {
    if (!point.latitude.isFinite ||
        !point.longitude.isFinite ||
        point.latitude < -90 ||
        point.latitude > 90 ||
        point.longitude < -180 ||
        point.longitude > 180) {
      throw StateError('Invalid route coordinates.');
    }
    return {'latitude': point.latitude, 'longitude': point.longitude};
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';

  String _time(TimeOfDay time) =>
      '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}:00';

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  // UTF-8 decode karo taake Urdu text bhi correctly receive ho.
  Map<String, dynamic> _readRecord(http.Response response) {
    _expectStatus(response, 200);
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid group response.');
    }
    return data;
  }

  List<Map<String, dynamic>> _readList(http.Response response) {
    _expectStatus(response, 200);
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) {
      throw const FormatException('Invalid group list response.');
    }
    final records = <Map<String, dynamic>>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid group list item.');
      }
      records.add(item);
    }
    return records;
  }

  // 204 response mein JSON nahi hota. Sirf status verify karo.
  void _expectStatus(http.Response response, int expected) {
    if (response.statusCode == expected) return;

    String message = 'Unable to complete group operation.';
    switch (response.statusCode) {
      case 400:
        message = 'Please check the group details.';
        break;
      case 401:
        message = 'Please log in again.';
        break;
      case 403:
        message = 'You are not allowed to perform this action.';
        break;
      case 404:
        message = 'Group or record is not available.';
        break;
      case 409:
        message = 'Group information changed. Refresh and check again.';
        break;
      case 422:
        message = 'No suitable road route found.';
        break;
      case 502:
        message = 'Routing engine returned invalid data.';
        break;
      case 503:
        message = 'The local service is unavailable.';
        break;
      case 504:
        message = 'Operation timed out. Refresh and check before retrying.';
        break;
    }

    // Expected client errors mein backend ki validation message use karo.
    // Unexpected server errors ki raw details user ko expose nahi karni.
    if ([400, 403, 404, 409, 422].contains(response.statusCode)) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map<String, dynamic>) {
          final detail = data['message'];
          if (detail is String && detail.trim().isNotEmpty) message = detail;
        }
      } catch (_) {
        // Invalid error JSON par default message preserve karo.
      }
    }
    throw ApiResponseException(response.statusCode, message);
  }
}
