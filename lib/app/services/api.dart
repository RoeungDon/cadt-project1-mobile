import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../utils/base_url.dart';

class ApiException implements Exception {
  final int status;
  final String message;
  const ApiException(this.status, this.message);

  bool get isNetwork => status == 0;

  @override
  String toString() => message;
}

/// Small HTTP client: JSON in and out, the bearer token, and Laravel's error messages.
class Api {
  static String? token;

  /// Called when the server says the login is no longer valid (401)
  static void Function()? onUnauthorized;

  static const _timeout = Duration(seconds: 15);
  static const _uploadTimeout = Duration(seconds: 60);

  static Uri _uri(String path) => Uri.parse('${BaseUrl.api}/$path');

  static Map<String, String> get headers => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static Map<String, String> get _jsonHeaders => {
    ...headers,
    'Content-Type': 'application/json',
  };

  static Future<dynamic> get(String path) =>
      _send(() => http.get(_uri(path), headers: headers));

  static Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send(
        () => http.post(
          _uri(path),
          headers: _jsonHeaders,
          body: jsonEncode(body ?? {}),
        ),
      );

  static Future<dynamic> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: headers));

  /// Form with an image (repair photo, ABA receipt)
  static Future<dynamic> upload(
    String path,
    Map<String, String> fields, {
    String? fileField,
    XFile? file,
  }) {
    return _send(() async {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(headers)
        ..fields.addAll(fields);
      if (fileField != null && file != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileField, file.path),
        );
      }
      return http.Response.fromStream(await request.send());
    }, timeout: _uploadTimeout);
  }

  static Future<dynamic> _send(
    Future<http.Response> Function() call, {
    Duration timeout = _timeout,
  }) async {
    final http.Response res;
    try {
      res = await call().timeout(timeout);
    } on SocketException {
      throw const ApiException(0, 'network');
    } on TimeoutException {
      throw const ApiException(0, 'network');
    } on http.ClientException {
      throw const ApiException(0, 'network');
    }

    dynamic body;
    try {
      body = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      body = null;
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    if (res.statusCode == 401 && token != null) onUnauthorized?.call();

    throw ApiException(
      res.statusCode,
      _message(body) ?? 'Server error ${res.statusCode}',
    );
  }

  /// Laravel 422: { message, errors: { field: [first, ...] } } -> the first field message
  static String? _message(dynamic body) {
    if (body is! Map) return null;
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return '${first.first}';
    }
    final message = body['message'];
    return message is String && message.isNotEmpty ? message : null;
  }
}
