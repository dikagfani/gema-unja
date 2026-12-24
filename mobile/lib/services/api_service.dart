import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/information_model.dart';

class ApiService {
  // Ganti ke IP laptop jika tes di HP fisik
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );

  static Map<String, String> _headers({String? token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  // Simpan & ambil token login
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // 1. POST Login (Admin atau Mahasiswa)
  static Future login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers(),
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final token = body['accessToken'] ??
          body['token'] ??
          body['access_token'] ??
          body['data']?['accessToken'] ??
          body['data']?['token'];

      if (token != null && token.toString().isNotEmpty) {
        await saveToken(token.toString());
        return {'success': true, 'data': body};
      }

      // Bantu cek di console kalau nama key token dari backend berbeda
      debugPrint('LOGIN RESPONSE TANPA TOKEN: $body');
      return {
        'success': false,
        'message': 'Token tidak ditemukan di response login.'
      };
    } else {
      return {'success': false, 'message': body['message'] ?? 'Login gagal'};
    }
  }

  // 2. GET Daftar Informasi
  static Future<List<Information>> getInformations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/informations'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List listData = decoded is List
          ? decoded
          : decoded['informations'] ?? decoded['data'] ?? [];
      return listData.map((item) => Information.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat daftar informasi (${response.statusCode})');
    }
  }

  // 3. GET Detail Informasi
  static Future<Information> getInformationDetail(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/informations/$id'),
      headers: _headers(),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final data = decoded['data'] ?? decoded;
      return Information.fromJson(data);
    } else {
      throw Exception('Gagal memuat detail informasi (${response.statusCode})');
    }
  }

  // 4. POST Tambah Data (Khusus Admin)
  static Future createInformation(Information info) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi habis. Silakan login ulang.'
      };
    }

    final response = await http.post(
      Uri.parse('$baseUrl/informations'),
      headers: _headers(token: token),
      body: jsonEncode(info.toJson()),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return {'success': true, 'data': body};
    } else if (response.statusCode == 403) {
      return {
        'success': false,
        'message': 'Akses ditolak: hanya Admin yang boleh menambah data.'
      };
    } else if (response.statusCode == 422) {
      return {
        'success': false,
        'message': body['message'] ?? 'Data tidak valid.',
        'errors': body['errors']
      };
    } else {
      return {
        'success': false,
        'message': body['message'] ?? 'Gagal menambah data'
      };
    }
  }

  // 5. PUT Edit Informasi (Khusus Admin)
  static Future updateInformation(
    int id,
    Map<String, dynamic> data,
  ) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi habis. Silakan login ulang.'
      };
    }

    final response = await http.put(
      Uri.parse('$baseUrl/informations/$id'),
      headers: _headers(token: token),
      body: jsonEncode(data),
    );

    final body = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return {'success': true, 'data': body};
    } else if (response.statusCode == 403) {
      return {
        'success': false,
        'message': 'Akses ditolak: hanya Admin yang boleh mengubah data.'
      };
    } else if (response.statusCode == 422) {
      return {
        'success': false,
        'message': body['message'] ?? 'Data tidak valid.',
        'errors': body['errors']
      };
    } else {
      return {
        'success': false,
        'message': body['message'] ?? 'Gagal memperbarui data'
      };
    }
  }

  // 6. DELETE Hapus Informasi (Khusus Admin)
  static Future<void> deleteInformation(int id) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Sesi habis. Silakan login ulang.');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/informations/$id'),
      headers: _headers(token: token),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
      throw Exception(body['message'] ?? 'Gagal menghapus data (${response.statusCode})');
    }
  }
}