import 'package:expense_tracker_v2/screens/send_payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: Stack(
        children: [
          MobileScanner(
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
          _buildScannerOverlay(),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.teal, width: 4),
          borderRadius: BorderRadius.circular(12),
        ),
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
      final receiverId = data['userId'] as String?;
      final receiverName = data['name'] as String?;

      if (receiverId != null && receiverName != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SendPaymentScreen(
              receiverId: receiverId,
              receiverName: receiverName,
            ),
          ),
        );
      } else {
        _showError('Invalid QR data format.');
      }
    } catch (e) {
      _showError('Could not process QR code.');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      setState(() {
        _isProcessing = false;
      });
    }
  }
}
