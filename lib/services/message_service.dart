import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import 'auth_service.dart';

class MessageService {
  MessageService(
    this._authService, {
    http.Client? client,
  }) : _client = client ?? http.Client();

  final AuthService _authService;
  final http.Client _client;

  Future<void> sendIncomingMessage(String messageBody) async {
    final token = await _authService.getAccessToken();
    if (token == null) {
      debugPrint('No token available for sending SMS payload');
      return;
    }

    try {
      final response = await _client.post(
        Uri.parse('$serverBaseUrl/v1/ds/message'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'message': messageBody}),
      );

      if (response.statusCode >= 300) {
        debugPrint('SMS ingest failed with ${response.statusCode}');
      }
    } catch (err) {
      debugPrint('Error forwarding SMS to API: $err');
    }
  }
}
