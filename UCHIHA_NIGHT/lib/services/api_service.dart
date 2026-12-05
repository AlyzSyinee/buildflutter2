import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiService {
  static const String workerBase = 'https://proxy.alyzsaderz.workers.dev';
  static const String nexadevBase = 'https://api.nexadev.my.id';

  Uri _proxy(String path, Map<String, String> query) {
    // Worker proxy path contract: /proxy?url=<full upstream URL>.
    final upstream = Uri.parse('$nexadevBase$path').replace(queryParameters: query);
    return Uri.parse(workerBase).replace(
      path: '/proxy',
      queryParameters: {'url': upstream.toString()},
    );
  }

  Future<Map<String, dynamic>> getJson(String path, Map<String, String> query) async {
    final response = await http.get(_proxy(path, query)).timeout(const Duration(seconds: 45));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server error ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) throw Exception('Format respons tidak valid.');
    return decoded;
  }

  Future<Uint8List> getBinary(String path, Map<String, String> query) async {
    final response = await http.get(_proxy(path, query)).timeout(const Duration(seconds: 90));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server error ${response.statusCode}');
    }
    return response.bodyBytes;
  }

  Future<Map<String, dynamic>> ffStalk(String uid) =>
      getJson('/api/ff', {'id': uid});
  Future<Map<String, dynamic>> tiktokStalk(String username) =>
      getJson('/api/tiktokstalker', {'username': username});
  Future<Map<String, dynamic>> wink(String url) =>
      getJson('/api/wink', {'url': url});
  Future<Uint8List> removeBackground(String url) =>
      getBinary('/tools/remove/', {'url': url});
  Future<Map<String, dynamic>> mediaFire(String url) =>
      getJson('/api/mediafire', {'url': url});
}
