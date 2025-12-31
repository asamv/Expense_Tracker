import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'dart:convert';

class GenerateQrScreen extends StatefulWidget {
  const GenerateQrScreen({super.key});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  final _amountController = TextEditingController();
  String? _qrData;

  void _generateQrCode() {
    final amount = double.tryParse(_amountController.text);
    final userId = context.read<AuthProvider>().currentUser?.id;

    if (amount != null && amount > 0 && userId != null) {
      setState(() {
        final data = {
          'userId': userId,
          'amount': amount,
        };
        _qrData = jsonEncode(data);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receive Funds')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_qrData == null)
              Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _generateQrCode,
                    child: const Text('Generate QR Code'),
                  ),
                ],
              )
            else
              Center(
                child: QrImageView(
                  data: _qrData!,
                  version: QrVersions.auto,
                  size: 250.0,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
