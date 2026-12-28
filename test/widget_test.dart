import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week12/http_controller.dart';
import 'package:week12/user_model.dart';

void main() {
  test('HTTP CRUD uses the user endpoint and sends updated data', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode([
            {'id': '1', 'title': 'Kuda', 'description': 'Data contoh'},
          ]),
          200,
        );
      }
      return http.Response('{}', request.method == 'POST' ? 201 : 200);
    });

    await http.runWithClient(() async {
      final users = await HttpController.getUsers();
      expect(users.single.title, 'Kuda');

      await HttpController.createUser(title: 'Baru', description: 'Data baru');
      await HttpController.updateUser(
        UserModel(id: '1', title: 'Diubah', description: 'Data diubah'),
      );
      await HttpController.deleteUser('1');
    }, () => client);

    expect(requests.map((request) => request.method), [
      'GET',
      'POST',
      'PUT',
      'DELETE',
    ]);
    expect(requests.map((request) => request.url.path), [
      '/kuda-api/user',
      '/kuda-api/user',
      '/kuda-api/user/1',
      '/kuda-api/user/1',
    ]);
    expect(jsonDecode(requests[2].body), {
      'title': 'Diubah',
      'description': 'Data diubah',
    });
  });
}
