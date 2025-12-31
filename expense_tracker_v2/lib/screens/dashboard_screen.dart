import 'package:expense_tracker_v2/models/category.dart';
import 'package:expense_tracker_v2/models/transaction.dart';
import 'package:expense_tracker_v2/models/transfer.dart';
import 'package:expense_tracker_v2/models/user.dart' as my_user;
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/providers/notification_provider.dart';
import 'package:expense_tracker_v2/providers/theme_provider.dart';
import 'package:expense_tracker_v2/providers/transaction_provider.dart';
import 'package:expense_tracker_v2/providers/transfer_provider.dart';
import 'package:expense_tracker_v2/screens/analytics_screen.dart';
import 'package:expense_tracker_v2/screens/contact_screen.dart';
import 'package:expense_tracker_v2/screens/my_qr_code_screen.dart';
import 'package:expense_tracker_v2/screens/profile_screen.dart';
import 'package:expense_tracker_v2/screens/scan_qr_screen.dart';
import 'package:expense_tracker_v2/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Dashboard' : 'History', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.qr_code_scanner_rounded, color: colorScheme.onSurface),
            onPressed: () => _showQrOptions(context),
            tooltip: 'Scan or Show QR Code',
          ),
          _buildNotificationBadge(),
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu_rounded, color: colorScheme.onSurface),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
              tooltip: 'Menu',
            ),
          ),
        ],
      ),
      endDrawer: Drawer(child: _buildRightMenu(context)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 720) {
            return _buildWideLayout();
          } else {
            return _selectedIndex == 0 ? _buildDashboardBody() : _buildHistoryBody();
          }
        },
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width <= 720 ? _buildBottomNavigationBar() : null,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_transaction',
        onPressed: () => _showAddTransactionDialog(context, null),
        label: const Text('New Transaction'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      children: [
        Expanded(flex: 3, child: _buildDashboardBody()),
        const VerticalDivider(width: 1),
        Expanded(flex: 4, child: _buildHistoryBody()),
      ],
    );
  }

  BottomNavigationBar? _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'History'),
      ],
    );
  }

  void _showQrOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.qr_code_scanner_outlined),
            title: const Text('Scan QR to Pay'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanQrScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_2_outlined),
            title: const Text('My QR Code'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MyQrCodeScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBadge() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
              tooltip: 'Notifications',
            ),
            if (provider.unreadCount > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, shape: BoxShape.circle),
                  child: Text('${provider.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRightMenu(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final themeProvider = context.read<ThemeProvider>();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        UserAccountsDrawerHeader(
          accountName: Text(user?.displayName ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
          accountEmail: Text(user?.email ?? ''),
          currentAccountPicture: CircleAvatar(
            radius: 35,
            backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
            child: user?.photoUrl == null ? const Icon(Icons.person, size: 40) : null,
          ),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
        ),
        ListTile(leading: const Icon(Icons.analytics_outlined), title: const Text('Analytics'), onTap: () => Navigator.pushNamed(context, '/analytics')),
        ListTile(leading: const Icon(Icons.person_outline), title: const Text('Profile'), onTap: () => Navigator.pushNamed(context, '/profile')),
        ListTile(leading: const Icon(Icons.contacts_outlined), title: const Text('Contacts'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactsPage()))),
        ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('Settings'), onTap: () => Navigator.pushNamed(context, '/settings')),
        SwitchListTile(
          title: const Text('Dark Mode'),
          value: themeProvider.themeMode == ThemeMode.dark,
          onChanged: (value) => themeProvider.toggleTheme(value),
          secondary: const Icon(Icons.dark_mode_outlined),
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
          title: Text('Sign Out', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          onTap: () => context.read<AuthProvider>().signOut(),
        ),
      ],
    );
  }

  Widget _buildDashboardBody() {
    return Consumer3<TransactionProvider, TransferProvider, AuthProvider>(
      builder: (context, txProvider, transferProvider, auth, _) {
        final summary = txProvider.monthlySummary;
        final pendingTransfers = transferProvider.pendingTransfers;
        final currentUser = auth.currentUser;

        return RefreshIndicator(
          onRefresh: () async {
            if (currentUser != null) {
              txProvider.loadMonthTransactions(currentUser, DateTime.now());
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 if (pendingTransfers.isNotEmpty && currentUser != null)
                  _buildPendingTransferCard(context, pendingTransfers.first, transferProvider, txProvider, currentUser),
                const SizedBox(height: 16),
                _buildBalanceCard(summary['balance'] ?? 0, currentUser),
                const SizedBox(height: 24),
                _buildSummaryCards(summary['income'] ?? 0, summary['expense'] ?? 0),
                const SizedBox(height: 24),
                const Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildRecentList(txProvider, context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPendingTransferCard(BuildContext context, Transfer transfer, TransferProvider transferProvider, TransactionProvider txProvider, my_user.User currentUser) {
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: ListTile(
        leading: const Icon(Icons.call_received_rounded),
        title: Text('${transfer.senderName} sent you \$${transfer.amount.toStringAsFixed(2)}'),
        trailing: ElevatedButton(onPressed: () => transferProvider.claimTransfer(transfer, txProvider, currentUser), child: const Text('Claim')),
      ),
    );
  }
  
  Widget _buildBalanceCard(double balance, my_user.User? user) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        child: Column(
          children: [
            Text('AVAILABLE BALANCE', style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text('\$${balance.toStringAsFixed(2)}', style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(double income, double expense) {
    return Row(
      children: [
        Expanded(
          child: Card(
            color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('Income', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\$${income.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('Expense', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\$${expense.toStringAsFixed(2)}', style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildRecentList(TransactionProvider provider, BuildContext context) {
    if (provider.transactions.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('No transactions this month.')));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.take(5).length,
      itemBuilder: (context, index) => _buildTransactionTile(provider.transactions[index], context),
    );
  }

  Widget _buildHistoryBody() {
     return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        if (provider.transactions.isEmpty) {
          return const Center(child: Text('No transactions this month.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(8),
          itemCount: provider.transactions.length,
          itemBuilder: (context, index) => _buildTransactionTile(provider.transactions[index], context),
          separatorBuilder: (context, index) => const Divider(height: 1),
        );
      },
    );
  }

  Widget _buildTransactionTile(Transaction transaction, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: transaction.isIncome ? colorScheme.primaryContainer : colorScheme.errorContainer,
        child: Icon(transaction.category.icon, color: transaction.isIncome ? colorScheme.onPrimaryContainer : colorScheme.onErrorContainer),
      ),
      title: Text(transaction.description, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(DateFormat.yMMMd().format(transaction.date)),
      trailing: Text(
        '${transaction.isIncome ? '+' : '-'} \$${transaction.amount.toStringAsFixed(2)}',
        style: TextStyle(color: transaction.isIncome ? Colors.green : colorScheme.error, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      onTap: () => _showEditDeleteDialog(context, transaction),
    );
  }

  void _showEditDeleteDialog(BuildContext context, Transaction transaction) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Transaction Options'),
        actions: [
          TextButton(onPressed: () {
            context.read<TransactionProvider>().deleteTransaction(transaction.id);
            Navigator.of(ctx).pop();
          }, child: const Text('Delete', style: TextStyle(color: Colors.red))),
          TextButton(onPressed: () {
            Navigator.of(ctx).pop();
            _showAddTransactionDialog(context, transaction);
          }, child: const Text('Edit')),
        ],
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context, Transaction? transaction) {
    showDialog(context: context, builder: (_) => _AddTransactionDialog(transaction: transaction));
  }
}

class _AddTransactionDialog extends StatefulWidget {
  final Transaction? transaction;
  const _AddTransactionDialog({this.transaction});

  @override
  State<_AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<_AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descController;
  late TextEditingController _amountController;
  late TransactionCategory _selectedCategory;
  late bool _isIncome;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController(text: widget.transaction?.description ?? '');
    _amountController = TextEditingController(text: widget.transaction?.amount.toString() ?? '');
    _selectedCategory = widget.transaction?.category ?? TransactionCategory.other;
    _isIncome = widget.transaction?.isIncome ?? false;
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<TransactionProvider>();
    final user = context.read<AuthProvider>().currentUser!;
    final amount = double.parse(_amountController.text);

    bool success = false;
    if (widget.transaction == null) {
      success = await provider.addTransaction(
        user: user,
        description: _descController.text,
        amount: amount,
        category: _selectedCategory,
        isIncome: _isIncome,
      );
    } else {
      final updatedTx = widget.transaction!.copyWith(
        description: _descController.text,
        amount: amount,
        category: _selectedCategory,
        isIncome: _isIncome,
      );
      await provider.updateTransaction(updatedTx);
      success = true; // Assume update is always successful for now
    }

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'An unknown error occurred.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.transaction == null ? 'Add Transaction' : 'Edit Transaction'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(controller: _descController, decoration: const InputDecoration(labelText: 'Description')),
            TextFormField(controller: _amountController, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
            DropdownButtonFormField<TransactionCategory>(
              value: _selectedCategory,
              items: TransactionCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.displayName))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!)),
            SwitchListTile(title: const Text('Income'), value: _isIncome, onChanged: (val) => setState(() => _isIncome = val)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitData,
          child: _isSubmitting ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
        ),
      ],
    );
  }
}

// Helper extension for icons
extension on TransactionCategory {
  IconData get icon {
    switch (this) {
      case TransactionCategory.food:
        return Icons.fastfood_rounded;
      case TransactionCategory.transport:
        return Icons.directions_bus_rounded;
      case TransactionCategory.shopping:
        return Icons.shopping_bag_rounded;
      case TransactionCategory.utilities:
        return Icons.receipt_long_rounded;
      case TransactionCategory.entertainment:
        return Icons.movie_rounded;
      case TransactionCategory.health:
        return Icons.health_and_safety_rounded;
      case TransactionCategory.salary:
        return Icons.attach_money_rounded;
      case TransactionCategory.investment:
        return Icons.trending_up_rounded;
      case TransactionCategory.other:
        return Icons.money_rounded;
    }
  }
}
