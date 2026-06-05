import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://www.fatmasudeavan.com.tr';

  static Future<List<dynamic>> getBlocks() async {
    final response = await http.get(Uri.parse('$baseUrl/api/blocks/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Bloklar alınamadı');
    }
  }

  static Future<List<dynamic>> getApartments() async {
    final response = await http.get(Uri.parse('$baseUrl/api/apartments/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Daireler alınamadı');
    }
  }

  static Future<List<dynamic>> getNotices() async {
    final response = await http.get(Uri.parse('$baseUrl/api/notices/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Duyurular alınamadı');
    }
  }

  static Future<List<dynamic>> getResidents() async {
    final response = await http.get(Uri.parse('$baseUrl/api/residents/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Sakinler alınamadı');
    }
  }

  static Future<List<dynamic>> getPayments() async {
    final response = await http.get(Uri.parse('$baseUrl/api/payments/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Aidatlar alınamadı');
    }
  }

  static Future<List<dynamic>> getFaults() async {
    final response = await http.get(Uri.parse('$baseUrl/api/faults/'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Arıza bildirimleri alınamadı');
    }
  }

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
    String loginType,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login/'),

      body: {
        'username': username,
        'password': password,
        'login_type': loginType,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
    bool isManager,
    String siteName,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register/'),
      body: {
        'username': username,
        'email': email,
        'password': password,
        'is_manager': isManager.toString(),
        'site_name': siteName,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addNotice(
    String title,
    String content,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/notices/'),
      body: {'title': title, 'content': content},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addFault(
    String title,
    String description,
    int apartmentId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/faults/'),
      body: {
        'title': title,
        'description': description,
        'apartment': apartmentId.toString(),
      },
    );

    debugPrint('FAULT STATUS: ${response.statusCode}');
    debugPrint('FAULT BODY: ${response.body}');

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateNotice(
    int id,
    String title,
    String content,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/notices/$id/'),
      body: {'title': title, 'content': content},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteNotice(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/notices/$id/'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateFault(
    int id,
    String title,
    String description,
    int apartmentId,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/faults/$id/'),

      body: {
        'title': title,
        'description': description,
        'apartment': apartmentId.toString(),
        'status': status,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteFault(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/faults/$id/'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addPayment(
    int apartmentId,
    String amount,
    bool paid,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/payments/'),
      body: {
        'apartment': apartmentId.toString(),
        'amount': amount,
        'paid': paid.toString(),
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePayment(
    int id,
    int apartmentId,
    String amount,
    bool paid,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/payments/$id/'),
      body: {
        'apartment': apartmentId.toString(),
        'amount': amount,
        'paid': paid.toString(),
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deletePayment(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/payments/$id/'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addBlock(String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/blocks/'),
      body: {'name': name},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateBlock(int id, String name) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/blocks/$id/'),
      body: {'name': name},
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteBlock(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/blocks/$id/'));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addApartment(
    int blockId,
    String apartmentNumber,
    String floor,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/apartments/'),
      body: {
        'block': blockId.toString(),
        'apartment_number': apartmentNumber,
        'floor': floor,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateApartment(
    int id,
    int blockId,
    String apartmentNumber,
    String floor,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/apartments/$id/'),
      body: {
        'block': blockId.toString(),
        'apartment_number': apartmentNumber,
        'floor': floor,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteApartment(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/apartments/$id/'),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addResident(
    int apartmentId,
    String fullName,
    String phone,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/residents/'),
      body: {
        'apartment': apartmentId.toString(),
        'full_name': fullName,
        'phone': phone,
      },
    );

    debugPrint('RESIDENT STATUS: ${response.statusCode}');
    debugPrint('RESIDENT BODY: ${response.body}');

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateResident(
    int id,
    int apartmentId,
    String fullName,
    String phone,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/residents/$id/'),
      body: {
        'apartment': apartmentId.toString(),
        'full_name': fullName,
        'phone': phone,
      },
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteResident(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/residents/$id/'),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/forgot-password/'),
      body: {'email': email},
    );

    return jsonDecode(response.body);
  }
}
