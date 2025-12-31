import 'package:expense_tracker_v2/models/contact.dart';
import 'package:expense_tracker_v2/screens/chat_screen.dart';
import 'package:expense_tracker_v2/screens/my_qr_code_screen.dart';
import 'package:expense_tracker_v2/screens/scan_contact_qr_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_v2/providers/contact_provider.dart';
import 'package:expense_tracker_v2/providers/auth_provider.dart';

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();
    final auth = context.watch<AuthProvider>();
    final myId = auth.currentUser?.id;

    if (myId == null) {
      return const Scaffold(body: Center(child: Text("Not logged in.")));
    }

    final pendingRequests = contactProvider.contacts.where((c) => c.status == ContactStatus.pending && c.receiverId == myId).toList();
    final acceptedContacts = contactProvider.contacts.where((c) => c.status == ContactStatus.accepted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyQrCodeScreen())),
            tooltip: 'My QR Code',
          ),
        ],
      ),
      body: contactProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                // Placeholder for a formal refresh mechanism if needed
              },
              child: ListView(
                children: [
                  if (pendingRequests.isNotEmpty) ...[
                    _buildSectionHeader('Pending Requests'),
                    ...pendingRequests.map((contact) => _buildRequestTile(context, contact, contactProvider)),
                    const Divider(),
                  ],
                  _buildSectionHeader('Contacts'),
                  if (acceptedContacts.isEmpty)
                    const ListTile(title: Text("You don't have any contacts yet.")),
                  ...acceptedContacts.map((contact) => _buildContactTile(context, contact, myId)),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.person_add),
        onPressed: () => _showAddContactOptions(context),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _buildRequestTile(BuildContext context, Contact contact, ContactProvider provider) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: contact.senderPhotoUrl != null ? NetworkImage(contact.senderPhotoUrl!) : null,
        child: contact.senderPhotoUrl == null ? const Icon(Icons.person) : null,
      ),
      title: Text(contact.senderName),
      subtitle: const Text("Wants to connect"),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => provider.acceptRequest(contact.id)),
          IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => provider.deleteContact(contact.id)),
        ],
      ),
    );
  }

  Widget _buildContactTile(BuildContext context, Contact contact, String myId) {
    final otherUserName = myId == contact.senderId ? contact.receiverName : contact.senderName;
    final otherUserPhoto = myId == contact.senderId ? contact.receiverPhotoUrl : contact.senderPhotoUrl;

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: otherUserPhoto != null ? NetworkImage(otherUserPhoto) : null,
        child: otherUserPhoto == null ? const Icon(Icons.person) : null,
      ),
      title: Text(otherUserName),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(contact: contact))),
    );
  }

  void _showAddContactOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Add by Email'),
              onTap: () {
                Navigator.pop(ctx);
                _showAddDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner),
              title: const Text('Scan QR to Add'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ScanContactQrScreen()));
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final emailController = TextEditingController();
    final authProvider = context.read<AuthProvider>();
    final me = authProvider.currentUser;

    if (me == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Contact by Email"),
        content: TextField(controller: emailController, decoration: const InputDecoration(hintText: "Email"), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () {
                final email = emailController.text.trim();
                if (email.isNotEmpty) {
                  context.read<ContactProvider>().sendRequestByEmail(me, email);
                  Navigator.pop(context);
                }
              },
              child: const Text("Send Request")
          )
        ],
      ),
    );
  }
}
