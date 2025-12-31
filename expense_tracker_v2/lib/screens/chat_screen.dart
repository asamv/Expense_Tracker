import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/contact.dart';
import 'package:expense_tracker_v2/models/message.dart';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/screens/send_payment_screen.dart';
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ChatScreen extends StatefulWidget {
  final Contact contact;

  const ChatScreen({super.key, required this.contact});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  late final String _chatRoomId;
  late final String _myId;
  late final String _otherUserId;
  late final String _otherUserName;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    _myId = authProvider.currentUser!.id;

    _otherUserId = _myId == widget.contact.senderId ? widget.contact.receiverId : widget.contact.senderId;
    _otherUserName = _myId == widget.contact.senderId ? widget.contact.receiverName : widget.contact.senderName;

    List<String> ids = [_myId, _otherUserId];
    ids.sort();
    _chatRoomId = ids.join('_');
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final myUser = context.read<AuthProvider>().currentUser!;
    final messageText = _messageController.text.trim();

    final message = Message(
      id: const Uuid().v4(),
      senderId: _myId,
      receiverId: _otherUserId,
      text: messageText,
      createdAt: DateTime.now(),
    );

    FirebaseFirestore.instance.collection('chat_rooms').doc(_chatRoomId).collection('messages').doc(message.id).set(message.toMap());

    _notificationService.createNotification(
      userId: _otherUserId,
      type: app_notification.NotificationType.messageReceived,
      title: myUser.displayName ?? 'New Message',
      body: messageText,
      relatedId: myUser.id,
    );

    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_otherUserName),
        actions: [
          IconButton(
            icon: const Icon(Icons.payment),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SendPaymentScreen(
                  receiverId: _otherUserId,
                  receiverName: _otherUserName,
                ),
              ),
            ),
            tooltip: 'Send Money',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chat_rooms')
                  .doc(_chatRoomId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('Say hello to $_otherUserName!'));
                }

                final messages = snapshot.data!.docs.map((doc) => Message.fromMap(doc.data() as Map<String, dynamic>)).toList();

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == _myId;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Theme.of(context).primaryColor : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(message.text, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageComposer(),
        ],
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(labelText: 'Type a message...'),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
