import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/expense.dart';
import 'auth_service.dart';

class ExpenseService {
  ExpenseService(this._authService, {http.Client? client})
      : _client = client ?? http.Client();

  final AuthService _authService;
  final http.Client _client;

  Future<List<Expense>> fetchExpenses() async {
    final token = await _authService.getAccessToken();
    if (token == null) {
      throw StateError('Missing access token');
    }

    final response = await _client.get(
      Uri.parse('$serverBaseUrl/expense/v1/getExpense'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
      },
    );

    if (response.statusCode != 200) {
      throw StateError('Failed to fetch expenses (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((raw) => Expense.fromJson(raw as Map<String, dynamic>))
        .toList();
  }
}
