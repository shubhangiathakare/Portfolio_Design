import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class MessagingService {
  Future<void> sendSmsViaIntent(String phoneNumber, String body) async {
    final uri = Uri.parse('sms:$phoneNumber?body=${Uri.encodeComponent(body)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> sendWhatsAppIntent(String phoneNumber, String body) async {
    final uri = Uri.parse('https://wa.me/$phoneNumber?text=${Uri.encodeComponent(body)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> sendSmsViaTwilio({
    required String accountSid,
    required String authToken,
    required String fromNumber,
    required String toNumber,
    required String body,
  }) async {
    final uri = Uri.parse('https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json');
    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('$accountSid:$authToken'))}',
      },
      body: {
        'From': fromNumber,
        'To': toNumber,
        'Body': body,
      },
    );
    if (response.statusCode >= 400) {
      throw Exception('Twilio error: ${response.body}');
    }
  }

  Future<void> sendWhatsAppCloud({
    required String phoneNumberId,
    required String accessToken,
    required String toNumber,
    required String body,
  }) async {
    final uri = Uri.parse('https://graph.facebook.com/v19.0/$phoneNumberId/messages');
    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'messaging_product': 'whatsapp',
        'to': toNumber,
        'type': 'text',
        'text': {'body': body},
      }),
    );
    if (response.statusCode >= 400) {
      throw Exception('WhatsApp Cloud error: ${response.body}');
    }
  }

  String buildMapsLink({required double latitude, required double longitude}) {
    return 'https://maps.google.com/?q=$latitude,$longitude';
  }

  String? env(String key) => dotenv.maybeGet(key);
}