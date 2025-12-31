import 'dart:async';
import 'package:expense_tracker_v2/models/category.dart';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:expense_tracker_v2/models/transfer.dart';
import 'package:expense_tracker_v2/models/user.dart';
import 'package:expense_tracker_v2/providers/transaction_provider.dart';
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:expense_tracker_v2/services/transfer_service.dart';
import 'package:flutter/material.dart' hide Notification;

class TransferProvider extends ChangeNotifier {
  final _transferService = TransferService();
  final _notificationService = NotificationService();
  List<Transfer> _pendingTransfers = [];
  StreamSubscription? _transferSubscription;
  String? _userId;

  List<Transfer> get pendingTransfers => _pendingTransfers;

  void updateUser(String? userId) {
    if (userId != null && _userId != userId) {
      _userId = userId;
      watchForTransfers(userId);
    } else if (userId == null) {
      _userId = null;
      _pendingTransfers = [];
      _transferSubscription?.cancel();
      notifyListeners();
    }
  }

  void watchForTransfers(String userId) {
    _transferSubscription?.cancel();
    _transferSubscription = _transferService.watchPendingTransfers(userId).listen((transfers) {
      for (var transfer in transfers) {
        if (!_pendingTransfers.any((t) => t.id == transfer.id)) {
          _notificationService.createNotification(
            userId: transfer.receiverId,
            type: app_notification.NotificationType.transferReceived,
            title: 'You Received Money!',
            body: '${transfer.senderName} sent you \$${transfer.amount.toStringAsFixed(2)}',
            relatedId: transfer.id,
          );
        }
      }
      _pendingTransfers = transfers;
      notifyListeners();
    });
  }

  Future<void> claimTransfer(Transfer transfer, TransactionProvider txProvider, User receiver) async {
    await txProvider.addTransaction(
      user: receiver,
      description: 'Received from ${transfer.senderName}',
      amount: transfer.amount,
      category: TransactionCategory.other, 
      isIncome: true,
    );

    await _transferService.updateTransferStatus(transfer.id, TransferStatus.claimed);
  }

  @override
  void dispose() {
    _transferSubscription?.cancel();
    super.dispose();
  }
}
