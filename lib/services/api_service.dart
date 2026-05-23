import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'db_service.dart';

class ApiService {

  // Android Emulator:
  // 10.0.2.2

  // Physical Device:
  // Use your PC IP
  static const baseUrl = 'http://192.168.1.3:8000/api';

  static final _storage = FlutterSecureStorage();

  // ═══════════════════════════════════════════════════════════════════════════
  // TOKEN
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<void> saveToken(String token) async {
    await _storage.write(
      key: 'api_token',
      value: token,
    );
  }

  static Future<String?> getToken() async {
    return await _storage.read(
      key: 'api_token',
    );
  }

  static Future<void> deleteToken() async {
    await _storage.delete(
      key: 'api_token',
    );
  }

  static Future<Map<String, String>> _authHeaders() async {

    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // INTERNET CHECK
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<bool> _isConnected() async {

    try {

      final result = await InternetAddress.lookup('google.com');

      return result.isNotEmpty &&
          result[0].rawAddress.isNotEmpty;

    } catch (_) {

      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // REGISTER
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> register({
    required String username,
    required String phone,
    required String password,
  }) async {

    try {

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'phone': phone,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      // SUCCESS
      if (response.statusCode == 201 &&
          data['token'] != null) {

        // SAVE TOKEN
        await saveToken(data['token']);

        // SAVE SESSION
        if (data['user'] != null) {

          await DbService.saveSession(
            token: data['token'],
            user: Map<String, dynamic>.from(data['user']),
          );
        }

        return {
          'success': true,
          'message': 'Registration successful',
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Registration failed',
      };

    } on TimeoutException {

      return {
        'success': false,
        'message': 'Server timeout. Please try again.',
      };

    } catch (e) {

      debugPrint('REGISTER ERROR: $e');

      return {
        'success': false,
        'message': 'Connection error',
      };
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // LOGIN
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {

    final isOnline = await _isConnected();

    if (!isOnline) {

      return {
        'success': false,
        'message':
            'No internet connection.\nPlease connect to the internet to log in.',
      };
    }

    try {

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      // SUCCESS
      if (response.statusCode == 200 &&
          data['token'] != null) {

        // SAVE TOKEN
        await saveToken(data['token']);

        // SAVE SESSION
        if (data['user'] != null) {

          await DbService.saveSession(
            token: data['token'],
            user: Map<String, dynamic>.from(data['user']),
          );
        }

        return {
          'success': true,
          'message': 'Login successful',
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Login failed',
      };

    } on TimeoutException {

      return {
        'success': false,
        'message': 'Login timed out. Please try again.',
      };

    } catch (e) {

      debugPrint('LOGIN ERROR: $e');

      return {
        'success': false,
        'message': 'Connection error. Try again.',
      };
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // LOGOUT
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<void> logout() async {

    try {

      final headers = await _authHeaders();

      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: headers,
      );

    } catch (_) {}

    await deleteToken();

    await DbService.logout();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SAVE ORDER
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<bool> saveOrder({
    required double total,
    required String address,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
    String? stripePaymentId,
  }) async {

    try {

      final headers = await _authHeaders();

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: headers,
        body: jsonEncode({
          'total': total,
          'address': address,
          'payment_method': paymentMethod,
          'stripe_payment_id': stripePaymentId,
          'items': items,
        }),
      );

      return response.statusCode == 201;

    } catch (e) {

      debugPrint('SAVE ORDER ERROR: $e');

      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GET ORDERS
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<List<dynamic>> getOrders() async {

    try {

      final token = await getToken();

      if (token == null) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {

        return jsonDecode(response.body);
      }

      debugPrint(
        'GET ORDERS FAILED: ${response.statusCode}',
      );

      return [];

    } on TimeoutException {

      debugPrint('GET ORDERS TIMEOUT');

      return [];

    } catch (e) {

      debugPrint('GET ORDERS ERROR: $e');

      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STRIPE PAYMENT
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>?> createPaymentIntent(
    double amount,
  ) async {

    try {

      debugPrint('==========================');
      debugPrint('CREATE PAYMENT INTENT');
      debugPrint('AMOUNT: $amount');

      final token = await getToken();

      debugPrint('TOKEN: $token');

      final response = await http.post(
        Uri.parse('$baseUrl/create-payment-intent'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null)
            'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'amount': amount,
        }),
      ).timeout(const Duration(seconds: 20));

      debugPrint(
        'STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'RESPONSE: ${response.body}',
      );

      if (response.statusCode == 200) {

        return jsonDecode(response.body);
      }

      return null;

    } catch (e) {

      debugPrint('PAYMENT ERROR: $e');

      return null;
    }
  }
}