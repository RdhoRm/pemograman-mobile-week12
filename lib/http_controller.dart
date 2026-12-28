import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:week12/user_model.dart';

class HttpController {
  static const String _usersUrl =
      'https://6b0e70949c7de9cee406358e.mockapi.io/kuda-api/user';

  // CRUD create, read, update, delete
  static Future<void> createUser({
    required String title,
    required String description,
  }) async {
    final response = await http.post(
      Uri.parse(_usersUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'title': title, 'description': description}),
    );
    if (response.statusCode != 201) {
      throw Exception('Gagal membuat data (${response.statusCode})');
    }
  }

  static Future<List<UserModel>> getUsers() async {
    final response = await http.get(Uri.parse(_usersUrl));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is! List) {
        throw const FormatException('Format data pengguna tidak valid.');
      }
      return data
          .map((user) => UserModel.fromJson(user as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal mengambil data (${response.statusCode})');
    }
  }

  static Future<void> updateUser(UserModel user) async {
    final id = user.id;
    if (id == null || id.isEmpty) {
      throw ArgumentError('ID pengguna tidak boleh kosong.');
    }

    final response = await http.put(
      Uri.parse('$_usersUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'title': user.title, 'description': user.description}),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah data (${response.statusCode})');
    }
  }

  static Future<void> deleteUser(String id) async {
    final response = await http.delete(Uri.parse('$_usersUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data (${response.statusCode})');
    }
  }
}
