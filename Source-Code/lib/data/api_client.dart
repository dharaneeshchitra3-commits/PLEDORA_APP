import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/app_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  ApiClient({String? baseUrl, http.Client? client, Duration? timeout})
      : baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client(),
        timeout = timeout ?? AppConfig.requestTimeout;

  Uri _uri(String path) => Uri.parse('$baseUrl${path.startsWith('/') ? '' : '/'}$path');

  Future<dynamic> _send(String method, String path, {Map<String, dynamic>? body}) async {
    try {
      final request = http.Request(method, _uri(path));
      request.headers['Content-Type'] = 'application/json';
      request.headers['Accept'] = 'application/json';
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return null;
        return jsonDecode(response.body);
      }
      String message = 'Server returned ${response.statusCode}';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['error'] is String) message = decoded['error'];
      } catch (_) {}
      throw ApiException(message, statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Request timed out. Showing offline data.');
    } catch (e) {
      throw ApiException('Network unavailable: $e');
    }
  }

  Future<Map<String, dynamic>> health() async =>
      Map<String, dynamic>.from(await _send('GET', '/health') as Map);

  Future<List<dynamic>> getPledges() async =>
      List<dynamic>.from(await _send('GET', '/pledges') as List);

  Future<Map<String, dynamic>> createPledge({
    required String category,
    required String title,
    required String commitment,
    String status = 'accepted',
  }) async =>
      Map<String, dynamic>.from(await _send('POST', '/pledges', body: {
        'category': category,
        'title': title,
        'commitment': commitment,
        'status': status,
      }) as Map);

  Future<void> updatePledge(int id, Map<String, dynamic> fields) async =>
      await _send('PUT', '/pledges/$id', body: fields);

  Future<void> deletePledge(int id) async => await _send('DELETE', '/pledges/$id');

  Future<List<dynamic>> getActivities() async =>
      List<dynamic>.from(await _send('GET', '/activities') as List);

  Future<void> setActivity(int id, bool done) async =>
      await _send('POST', '/activities/$id', body: {'done': done});

  Future<List<dynamic>> getResources() async =>
      List<dynamic>.from(await _send('GET', '/resources') as List);

  Future<List<dynamic>> getQuizzes() async =>
      List<dynamic>.from(await _send('GET', '/quizzes') as List);

  Future<void> submitQuizResult(int score, int total) async =>
      await _send('POST', '/quizzes/results', body: {'score': score, 'total': total});

  Future<Map<String, dynamic>> getProgress() async =>
      Map<String, dynamic>.from(await _send('GET', '/progress') as Map);

  void dispose() => _client.close();
}
