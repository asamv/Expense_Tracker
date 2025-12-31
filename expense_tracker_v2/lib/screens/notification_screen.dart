import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:expense_tracker_v2/providers/notification_provider.dart';
import 'package:expense_tracker_v2/screens/contact_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final notifications = provider.notifications;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.isEmpty
          ? const Center(child: Text('You have no notifications.'))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return ListTile(
                  leading: Icon(
                    notification.type == app_notification.NotificationType.contactRequest
                        ? Icons.person_add
                        : Icons.attach_money,
                    color: notification.isRead ? Colors.grey : Theme.of(context).primaryColor,
                  ),
                  title: Text(notification.title, style: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold)),
                  subtitle: Text(notification.body),
                  onTap: () {
                    provider.markAsRead(notification.id);
                    if (notification.type == app_notification.NotificationType.contactRequest) {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactsPage()));
                    }
                  },
                );
              },
            ),
    );
  }
}
