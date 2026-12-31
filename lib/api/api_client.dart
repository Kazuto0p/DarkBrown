import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.unauthorized = false, this.statusCode});
  final String message;
  final bool unauthorized;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({this.token});

  String? token;

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (token != null && token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, String>? fields,
    bool auth = true,
  }) async {
    final body = <String, String>{...?fields};
    if (auth && token != null && token!.isNotEmpty) {
      body.putIfAbsent('token', () => token!);
    }
    final response = await _runRequest(
      () => http
          .post(
            ApiConfig.uri(path),
            headers: {
              ..._headers,
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 30)),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) async {
    final response = await _runRequest(
      () => http
          .get(ApiConfig.uri(path, query), headers: _headers)
          .timeout(const Duration(seconds: 30)),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> multipart(
    String path, {
    Map<String, String>? fields,
    Map<String, String>? files,
  }) async {
    final request = http.MultipartRequest('POST', ApiConfig.uri(path));
    request.headers.addAll(_headers);
    request.fields.addAll(fields ?? {});
    if (token != null && token!.isNotEmpty) {
      request.fields.putIfAbsent('token', () => token!);
    }
    if (files != null) {
      for (final entry in files.entries) {
        if (entry.value.isEmpty) continue;
        final bytes = await XFile(entry.value).readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: entry.value.split(RegExp(r'[\\/]')).last,
          contentType: _mediaType(entry.value),
        ));
      }
    }
    final response = await _runRequest(() async {
      final streamed = await request.send().timeout(const Duration(seconds: 45));
      return http.Response.fromStream(streamed);
    });
    return _decode(response);
  }

  Future<http.Response> _runRequest(Future<http.Response> Function() call) async {
    try {
      return await call();
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } on http.ClientException {
      throw ApiException('Network error. Please check your connection.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final status = response.statusCode;
    final body = response.body.trim();
    Map<String, dynamic>? json;
    if (body.isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          json = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        json = null;
      }
    }

    if (json == null) {
      if (status == 401) {
        throw ApiException(
          'Session expired. Please login again.',
          unauthorized: true,
          statusCode: status,
        );
      }
      if (status >= 500) {
        throw ApiException(
          'Server error (HTTP $status). Please try again later.',
          statusCode: status,
        );
      }
      if (status >= 400) {
        throw ApiException(
          'Request failed (HTTP $status).',
          statusCode: status,
        );
      }
      throw ApiException(
        'Could not read the server response.',
        statusCode: status,
      );
    }

    final msg = '${json['msg'] ?? json['message'] ?? ''}'.trim();
    final lowerMsg = msg.toLowerCase();
    if (status == 401 ||
        lowerMsg.contains('invalid or expired token') ||
        lowerMsg.contains('please login again')) {
      throw ApiException(
        msg.isEmpty ? 'Please login again.' : msg,
        unauthorized: true,
        statusCode: status,
      );
    }
    if (status >= 400) {
      final fallback = status >= 500
          ? 'Server error (HTTP $status). Please try again later.'
          : 'Request failed (HTTP $status).';
      throw ApiException(msg.isEmpty ? fallback : msg, statusCode: status);
    }
    return json;
  }

  MediaType _mediaType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    return MediaType('image', 'jpeg');
  }
}

bool apiOk(Map<String, dynamic> json) => '${json['status']}' == '1';

String apiMsg(Map<String, dynamic> json, [String fallback = 'Something went wrong']) {
  final msg = '${json['msg'] ?? ''}'.trim();
  if (msg.isNotEmpty) return msg;
  final alt = '${json['message'] ?? ''}'.trim();
  return alt.isEmpty ? fallback : alt;
}

List<Map<String, dynamic>> apiList(dynamic value) {
  if (value is List) {
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
  return const [];
}

Map<String, dynamic> apiMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  if (value is List && value.isNotEmpty && value.first is Map) {
    return Map<String, dynamic>.from(value.first as Map);
  }
  return {};
}

String s(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = '$value'.trim();
  return text.isEmpty || text == 'null' ? fallback : text;
}

double n(dynamic value) => double.tryParse('$value') ?? 0;
int i(dynamic value) => int.tryParse('$value') ?? 0;
