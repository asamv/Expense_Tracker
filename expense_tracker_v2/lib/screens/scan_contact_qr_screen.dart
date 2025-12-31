import 'dart:convert';
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/providers/contact_provider.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class ScanContactQrScreen extends StatefulWidget {
  const ScanContactQrScreen({super.key});

  @override
  State<ScanContactQrScreen> createState() => _ScanContactQrScreenState();
}

class _ScanContactQrScreenState extends State<ScanContactQrScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR to Add Contact')),
      body: MobileScanner(
        onDetect: (capture) {
          if (_isProcessing) return;
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            setState(() {
              _isProcessing = true;
            });
            _processScannedData(barcodes.first.rawValue);
          }
        },
      ),
    );
  }

  void _processScannedData(String? rawValue) {
    if (rawValue == null) {
      _showError('Invalid QR Code');
      return;
    }

    try {
      final data = jsonDecode(rawValue) as Map<String, dynamic>;
      final contactId = data['userId'] as String?;

      if (contactId != null) {
        final me = context.read<AuthProvider>().currentUser;
        if (me == null) {
          _showError("You must be logged in to add contacts.");
          return;
        }
        context.read<ContactProvider>().sendRequestById(me, contactId).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact request sent!')));
          Navigator.pop(context);
        }).catchError((e) {
          _showError(e.toString());
        });
      } else {
        _showError('Invalid contact QR code.');
      }
    } catch (e) {
      _showError('Could not process QR code.');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      setState(() {
        _isProcessing = false; // Allow scanning again after error
      });
    }
  }
}
