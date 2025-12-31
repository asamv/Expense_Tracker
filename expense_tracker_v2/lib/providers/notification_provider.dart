import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:expense_tracker_v2/services/sound_service.dart';
import 'package:flutter/material.dart' hide Notification;

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService;
  final SoundService _soundService;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription? _subscription;
  String? _userId;
  List<app_notification.Notification> _notifications = [];
  final Set<String> _processedNotificationIds = {};

  // CORRECTED: Constructor now accepts the required services.
  NotificationProvider(this._notificationService, this._soundService);

  List<app_notification.Notification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void updateUser(String? userId) {
    if (userId != null && _userId != userId) {
      _userId = userId;
      _watchNotifications(userId);
    } else if (userId == null) {
      _userId = null;
      _subscription?.cancel();
      _notifications = [];
      _processedNotificationIds.clear();
      notifyListeners();
    }
  }

  void _watchNotifications(String userId) {
    _subscription?.cancel();
    _subscription = _notificationService.watchNotifications(userId).listen((newNotifications) {
      final unread = newNotifications.where((n) => !n.isRead && !_processedNotificationIds.contains(n.id));
      if (unread.isNotEmpty) {
        _soundService.playNotificationSound();
        for (var n in unread) {
          _notificationService.showNotification(title: n.title, body: n.body);
          _processedNotificationIds.add(n.id);
        }
      }
      _notifications = newNotifications;
      notifyListeners();
    });
  }

  Future<void> markAsRead(String notificationId) async {
    await _notificationService.markAsRead(notificationId);
     final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// Helper extension to make the Notification model immutable but updatable
extension on app_notification.Notification {
  app_notification.Notification copyWith({bool? isRead}) {
    return app_notification.Notification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      createdAt: createdAt,
      relatedId: relatedId,
      isRead: isRead ?? this.isRead,
    );
  }
}
