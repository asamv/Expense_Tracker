import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  final String _serviceId = 'service_za8nsla';
  final String _templateId = 'template_zdtimvo';
  final String _userId = 'A2YwVjejb12eDMnM1';

  Future<void> sendSpendingLimitWarning({
    required String toEmail,
    required String toName,
    required String category,
    required double limit,
    required double spent,
    required String dashboardLink, // Added for the template
  }) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _userId,
          'template_params': {
            // Match the template variables exactly
            'email': toEmail,
            'to_name': toName,
            'category': category,
            'limit': limit.toStringAsFixed(2),
            'spent': spent.toStringAsFixed(2),
            'dashboardLink': dashboardLink,
          },
        }),
      );
      print('EmailJS Response: ${response.body}');
    } catch (e) {
      print('Failed to send email: $e');
    }
  }
}
