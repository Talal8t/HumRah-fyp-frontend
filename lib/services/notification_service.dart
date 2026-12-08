import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:fyp/services/protected_api_service.dart';

class NotificationService {
  static final ValueNotifier<int> readChanges = ValueNotifier<int>(0);
  final ProtectedApiService protectedApi;

  NotificationService({required this.protectedApi});

  // Backend se latest notifications hasil karna
  Future<Map<String, dynamic>> getNotifications({
    int take = 30,
    int? beforeId,
  }) async {
    // Notification API ka path
    String path = '/api/notifications?take=$take';

    // Agar purani notifications chahiye hon
    if (beforeId != null) {
      path = '$path&beforeId=$beforeId';
    }

    // Protected GET request bhejna
    final response = await protectedApi.get(path);

    // Successful response check karna
    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map<String, dynamic> && data['items'] is List) {
        return data;
      }

      throw StateError('Invalid notification response.');
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to load notifications.',
    );
  }

  // Unread notifications ki total tadaad hasil karna
  Future<int> getUnreadCount() async {
    final response = await protectedApi.get('/api/notifications/unread-count');

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map<String, dynamic> && data['unreadCount'] is int) {
        return data['unreadCount'] as int;
      }

      throw StateError('Invalid unread count.');
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to load unread count.',
    );
  }

  // Specific notification ki details hasil karna
  Future<Map<String, dynamic>> getNotificationById(int notificationId) async {
    final response = await protectedApi.get(
      '/api/notifications/$notificationId',
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map<String, dynamic> &&
          data['notificationId'] == notificationId) {
        return data;
      }

      throw StateError('Invalid notification details.');
    }

    throw ApiResponseException(
      response.statusCode,
      'Unable to load notification.',
    );
  } // Notification receive hone ki confirmation backend ko dena

  Future<void> acknowledgeNotification(int notificationId) async {
    final response = await protectedApi.patch(
      '/api/notifications/$notificationId/acknowledge',
    );

    if (response.statusCode != 204) {
      throw ApiResponseException(
        response.statusCode,
        'Unable to acknowledge notification.',
      );
    }
  }

  // User ne notification parh li hai
  Future<void> markAsRead(int notificationId) async {
    final response = await protectedApi.patch(
      '/api/notifications/$notificationId/read',
    );

    if (response.statusCode != 204) {
      throw ApiResponseException(
        response.statusCode,
        'Unable to mark notification as read.',
      );
    }
    readChanges.value++;
  }

  // Tamam notifications ko read mark karna
  Future<void> markAllAsRead() async {
    final response = await protectedApi.patch('/api/notifications/read-all');

    if (response.statusCode != 204) {
      throw ApiResponseException(
        response.statusCode,
        'Unable to mark all notifications as read.',
      );
    }
    readChanges.value++;
  }
}
