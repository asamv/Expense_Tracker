import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // Initializes local notifications for in-app alerts
  Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _localNotifications.initialize(initializationSettings);
  }

  // Registers the device for push notifications (FCM)
  Future<void> registerDeviceForUser(String userId) async {
    await _fcm.requestPermission();
    final fcmToken = await _fcm.getToken();
    if (fcmToken != null && userId.isNotEmpty) {
      await _db.collection('users').doc(userId).update({'fcmToken': fcmToken});
    }
  }

  // Shows a visible notification to the user (used for in-app events)
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'your_channel_id', 
      'Your channel name',
      channelDescription: 'your channel description',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'), 
    );
    
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
    
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  // Creates a notification document in the database
  Future<void> createNotification({
    required String userId,
    required app_notification.NotificationType type,
    required String title,
    required String body,
    String? relatedId,
  }) async {
    final id = _db.collection('notifications').doc().id;
    final notification = app_notification.Notification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      relatedId: relatedId,
    );
    await _db.collection('notifications').doc(id).set(notification.toMap());
  }

  // Watches for changes to the notifications collection
  Stream<List<app_notification.Notification>> watchNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => app_notification.Notification.fromMap(doc.data()))
            .toList());
  }

  Future<void> markAsRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({'isRead': true});
  }
}
