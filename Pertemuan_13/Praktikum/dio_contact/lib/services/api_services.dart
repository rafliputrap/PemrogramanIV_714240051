import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:dio_contact/model/contact_model.dart';
import 'package:dio_contact/model/login_model.dart';

class ApiServices {
  final Dio dio = Dio(
    BaseOptions(baseUrl: 'https://contactsapi-production.up.railway.app'),
  );

  // Mengambil semua kontak
  Future<List<ContactsModel>?> getAllContact() async {
    try {
      final response = await dio.get('/contacts');

      if (response.statusCode == 200) {
        final list = (response.data['data'] as List? ?? [])
            .map((e) => ContactsModel.fromJson(e))
            .toList();

        return list;
      }

      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // Mengambil satu kontak berdasarkan ID
  Future<ContactsModel?> getSingleContact(String id) async {
    try {
      final response = await dio.get('/contacts/$id');

      if (response.statusCode == 200) {
        return ContactsModel.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // Menambahkan kontak
  Future<ContactResponse?> postContact(ContactInput ct) async {
    try {
      final response = await dio.post('/insert', data: ct.toJson());

      if (response.statusCode == 201) {
        return ContactResponse.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // Memperbarui kontak
  Future<ContactResponse?> putContact(String id, ContactInput ct) async {
    try {
      final response = await dio.put('/update/$id', data: ct.toJson());

      if (response.statusCode == 200) {
        return ContactResponse.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // Menghapus kontak
  Future<ContactResponse?> deleteContact(String id) async {
    try {
      final response = await dio.delete('/delete/$id');

      if (response.statusCode == 200) {
        return ContactResponse.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.statusCode} - ${e.message}');
      return null;
    }
  }

  // Login menggunakan endpoint API
  Future<LoginResponse?> login(LoginInput loginInput) async {
    try {
      final response = await dio.post('/login', data: loginInput.toJson());
      if (response.data is Map<String, dynamic>) {
        return LoginResponse.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      // API dapat mengirim response JSON untuk error seperti 401.
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        return LoginResponse.fromJson(data);
      }
      debugPrint('Login error: ${e.message}');
      return null;
    }
  }
}
