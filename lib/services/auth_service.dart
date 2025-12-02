import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/auth_tokens.dart';
import 'token_storage.dart';

class AuthService {
  AuthService({
    http.Client? client,
    TokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Map<String, String> _baseHeaders([String? token]) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<AuthTokens?> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$serverBaseUrl/auth/v1/login'),
      headers: _baseHeaders(),
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tokens = AuthTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['token'] as String,
    );
    await _tokenStorage.saveTokens(tokens);
    return tokens;
  }

  Future<AuthTokens?> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$serverBaseUrl/auth/v1/signup'),
      headers: _baseHeaders(),
      body: jsonEncode({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone_number': phoneNumber,
        'password': password,
        'username': username,
      }),
    );

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tokens = AuthTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['token'] as String,
    );
    await _tokenStorage.saveTokens(tokens);
    return tokens;
  }

  Future<bool> isLoggedIn() async {
    final tokens = await _tokenStorage.readTokens();
    if (tokens == null) {
      return false;
    }

    final response = await _client.get(
      Uri.parse('$serverBaseUrl/auth/v1/ping'),
      headers: _baseHeaders(tokens.accessToken),
    );

    if (response.statusCode != 200) {
      return false;
    }

    final body = response.body.trim();
    final regex = RegExp(uuidPattern, caseSensitive: false);
    return regex.hasMatch(body);
  }

  Future<bool> refreshToken() async {
    final tokens = await _tokenStorage.readTokens();
    final refreshToken = tokens?.refreshToken;

    if (refreshToken == null) {
      return false;
    }

    final response = await _client.post(
      Uri.parse('$serverBaseUrl/auth/v1/refreshToken'),
      headers: _baseHeaders(),
      body: jsonEncode({'token': refreshToken}),
    );

    if (response.statusCode != 200) {
      return false;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final newTokens = AuthTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['token'] as String,
    );
    await _tokenStorage.saveTokens(newTokens);
    return true;
  }

  Future<String?> getAccessToken() async {
    final tokens = await _tokenStorage.readTokens();
    return tokens?.accessToken;
  }

  Future<void> logout() => _tokenStorage.clear();
}
