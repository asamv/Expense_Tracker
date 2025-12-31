import 'dart:io';
import 'dart:typed_data'; // Added missing import for Uint8List
import 'package:expense_tracker_v2/models/transaction.dart';
import 'package:expense_tracker_v2/models/category.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

// Use a conditional import for the web-only 'dart:html' library
import 'package:expense_tracker_v2/services/web_download_service.dart'
    if (dart.library.html) 'dart:html' as html;

class PdfReportService {
  Future<String> generateReport(
      List<Transaction> transactions, String period) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(text: 'Transaction Report - $period', level: 0),
          pw.Table.fromTextArray(
            headers: ['Date', 'Description', 'Category', 'Amount'],
            data: transactions
                .map((tx) => [
                      tx.date.toLocal().toString().split(' ')[0],
                      tx.description,
                      tx.category.displayName,
                      '\$${tx.amount.toStringAsFixed(2)} ${tx.isIncome ? "(I)" : "(E)"}',
                    ])
                .toList(),
          ),
        ],
      ),
    );

    final Uint8List bytes = await pdf.save();

    if (kIsWeb) {
      // On web, trigger a download in the browser
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", "ExpenseReport.pdf")
        ..click();
      html.Url.revokeObjectUrl(url);
      return 'downloaded'; // We don't have a file path on web
    } else {
      // On mobile, save the file to the device
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/ExpenseReport.pdf");
      await file.writeAsBytes(bytes);
      return file.path;
    }
  }
}
