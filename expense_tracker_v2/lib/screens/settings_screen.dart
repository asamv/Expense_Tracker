import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/providers/settings_provider.dart';
import 'package:expense_tracker_v2/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: user == null
          ? const Center(child: Text("Please log in."))
          : ListView(
              children: [
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Receive alerts for new messages and transfers'),
                  value: settingsProvider.notificationsEnabled,
                  onChanged: (bool value) {
                    settingsProvider.setNotificationsEnabled(value);
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Monthly Spending Limit'),
                  subtitle: Text(user.spendingLimit > 0 ? '\$${user.spendingLimit.toStringAsFixed(2)}' : 'Not set'),
                  onTap: () => _showSpendingLimitDialog(context, user.id, user.spendingLimit),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Theme'),
                  subtitle: Text(settingsProvider.themeMode.name.capitalize()),
                  onTap: () => _showThemeDialog(context, settingsProvider),
                ),
              ],
            ),
    );
  }

  void _showSpendingLimitDialog(BuildContext context, String userId, double currentLimit) {
    final controller = TextEditingController(text: currentLimit > 0 ? currentLimit.toStringAsFixed(2) : '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Spending Limit'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount', prefixText: '\$'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newLimit = double.tryParse(controller.text) ?? 0.0;
              DatabaseService().updateUserProfile(userId, {'spendingLimit': newLimit}).then((_) {
                context.read<AuthProvider>().refreshUser();
                Navigator.pop(context);
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, SettingsProvider settingsProvider) {
    // ... (theme dialog code remains the same)
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
