import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class NotificationViewModel extends GetxController {
  // final ApiService _apiService = Get.find<ApiService>();

  final notifications = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
    loadNotifications();
  }

  Future<void> _initializeNotifications() async {
    await AwesomeNotifications().isNotificationAllowed().then((
      isAllowed,
    ) async {
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });

    // Set up notification listeners
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
      onNotificationCreatedMethod: _onNotificationCreatedMethod,
      onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
    );
  }

  static Future<void> _onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    // Handle notification actions
    // final notificationId = receivedAction.id;
    final payload = receivedAction.payload;

    if (payload != null && payload.containsKey('route')) {
      Get.toNamed(payload['route']!, arguments: payload);
    }
  }

  static Future<void> _onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    // Handle notification creation
  }

  static Future<void> _onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    // Handle notification display
  }

  static Future<void> _onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    // Handle notification dismissal
  }

  Future<void> loadNotifications() async {
    try {
      isLoading.value = true;

      // Load notifications from API (when backend endpoint is available)
      // For now, create some mock notifications
      _loadMockNotifications();

      _updateUnreadCount();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load notifications: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _loadMockNotifications() {
    final mockNotifications = [
      {
        'id': 1,
        'type': 'urgent_alert',
        'title': 'Urgent: Abnormal Heart Reading',
        'message':
            'Your recent heart sound analysis shows irregularities. Please consult a doctor immediately.',
        'is_read': false,
        'created_at':
            DateTime.now()
                .subtract(const Duration(minutes: 5))
                .toIso8601String(),
        'data': {'record_id': 123, 'model': 'heart_sound', 'confidence': 0.92},
      },
      {
        'id': 2,
        'type': 'analysis_complete',
        'title': 'ECG Analysis Complete',
        'message': 'Your ECG image analysis is ready. Results look normal.',
        'is_read': false,
        'created_at':
            DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'data': {'record_id': 122, 'model': 'ecg_image'},
      },
      {
        'id': 3,
        'type': 'doctor_message',
        'title': 'Message from Dr. Smith',
        'message':
            'Please schedule a follow-up appointment to discuss your recent test results.',
        'is_read': true,
        'created_at':
            DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'data': {'doctor_id': 456},
      },
      {
        'id': 4,
        'type': 'appointment',
        'title': 'Upcoming Appointment',
        'message':
            'Reminder: You have an appointment with Dr. Johnson tomorrow at 2:00 PM.',
        'is_read': true,
        'created_at':
            DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'data': {'appointment_id': 789},
      },
      {
        'id': 5,
        'type': 'system',
        'title': 'App Update Available',
        'message':
            'A new version of the app is available with improved analysis features.',
        'is_read': true,
        'created_at':
            DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
        'data': {'version': '2.1.0'},
      },
    ];

    notifications.value = mockNotifications;
  }

  void _updateUnreadCount() {
    unreadCount.value =
        notifications.where((n) => !(n['is_read'] ?? false)).length;
  }

  Future<void> refreshNotifications() async {
    await loadNotifications();
  }

  void handleNotificationTap(Map<String, dynamic> notification, int index) {
    // Mark as read
    if (!notification['is_read']) {
      notifications[index]['is_read'] = true;
      notifications.refresh();
      _updateUnreadCount();
    }

    // Handle navigation based on notification type
    final type = notification['type'];
    final data = notification['data'] as Map<String, dynamic>?;

    switch (type) {
      case 'urgent_alert':
      case 'analysis_complete':
        if (data != null && data.containsKey('record_id')) {
          Get.toNamed(
            '/ecg-results',
            arguments: {
              'recordId': data['record_id'],
              'analysisType': data['model'] ?? 'ecg_image',
            },
          );
        }
        break;
      case 'doctor_message':
        Get.toNamed('/doctor-messages');
        break;
      case 'appointment':
        Get.toNamed('/appointments');
        break;
      case 'system':
        // Handle system notifications
        break;
    }
  }

  void dismissNotification(int index) {
    notifications.removeAt(index);
    _updateUnreadCount();

    Get.snackbar(
      'Dismissed',
      'Notification removed',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void markAllAsRead() {
    for (var notification in notifications) {
      notification['is_read'] = true;
    }
    notifications.refresh();
    _updateUnreadCount();

    Get.snackbar(
      'Success',
      'All notifications marked as read',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void clearAllNotifications() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear All Notifications'),
        content: const Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              notifications.clear();
              unreadCount.value = 0;
              Get.back();
              Get.snackbar(
                'Cleared',
                'All notifications cleared',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void viewRelatedRecord(Map<String, dynamic> data) {
    if (data.containsKey('record_id')) {
      Get.toNamed(
        '/ecg-results',
        arguments: {
          'recordId': data['record_id'],
          'analysisType': data['model'] ?? 'ecg_image',
        },
      );
    }
  }

  // Method to show local push notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    String channel = 'basic_channel',
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: channel,
        title: title,
        body: body,
        payload: payload != null ? {'data': payload} : null,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  // Method to show urgent notification
  Future<void> showUrgentNotification({
    required String title,
    required String body,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'urgent_channel',
        title: title,
        body: body,
        payload: payload,
        notificationLayout: NotificationLayout.BigText,
        category: NotificationCategory.Alarm,
        criticalAlert: true,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'VIEW',
          label: 'View Details',
          actionType: ActionType.Default,
        ),
        NotificationActionButton(
          key: 'DISMISS',
          label: 'Dismiss',
          actionType: ActionType.DismissAction,
        ),
      ],
    );
  }
}
