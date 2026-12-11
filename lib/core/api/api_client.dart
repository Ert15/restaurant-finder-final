import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/storage/secure_store.dart';

/// The ONLY class that talks to the network (R5).
/// Repositories give it a path, it gives back decoded JSON or throws an
/// ApiException. Nobody else ever sees http.Response.
class ApiClient {
  ApiClient(
    this._http, {
    required this.host,
    required SecureStore store,
    this.sendToken = true,
    this.timeout = const Duration(seconds: 10),
    this.onUnauthorized,
  }) : _store = store;

  /// The real client used by the app. main.dart calls this so that main.dart
  /// does not need to import package:http (R10).
  factory ApiClient.real({
    required String host,
    required SecureStore store,
    bool sendToken = true,
    Future<void> Function()? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    host: host,
    store: store,
    sendToken: sendToken,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _http;
  final SecureStore _store;
  final String host;

  /// Public APIs (countries) must not get our token.
  final bool sendToken;
  final Duration timeout;

  /// Called on every 401 from an API that gets our token (F3): the app
  /// clears the token and goes back to the login screen.
  final Future<void> Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  Future<dynamic> post(String path, Object body) =>
      _request('POST', path, body: body);

  Future<dynamic> put(String path, Object body) =>
      _request('PUT', path, body: body);

  Future<dynamic> delete(String path) => _request('DELETE', path);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.https(host, path, query);
    final response = await _send(method, uri, body);
    await _check(response);
    return _decode(response.body);
  }

  Future<http.Response> _send(String method, Uri uri, Object? body) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };
    if (sendToken) {
      final token = await _store.readToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    final watch = Stopwatch()..start();
    try {
      final encoded = body == null ? null : jsonEncode(body);
      final Future<http.Response> future = switch (method) {
        'POST' => _http.post(uri, headers: headers, body: encoded),
        'PUT' => _http.put(uri, headers: headers, body: encoded),
        'DELETE' => _http.delete(uri, headers: headers),
        _ => _http.get(uri, headers: headers),
      };
      final response = await future.timeout(timeout);
      _log(method, uri, response.statusCode, watch);
      return response;
    } on HandshakeException {
      _log(method, uri, 0, watch);
      log('TLS certificate validation failed for ${uri.host}', name: 'api');
      throw const TlsHandshakeException();
    } on SocketException {
      _log(method, uri, 0, watch);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(method, uri, 0, watch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(method, uri, 0, watch);
      throw const NoConnectionException();
    }
  }

  Future<void> _check(http.Response response) async {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401) {
      if (sendToken) await onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    throw BadRequestException(code);
  }

  dynamic _decode(String body) {
    if (body.trim().isEmpty) return null; // e.g. 204 No Content
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const BadResponseException('The answer is not valid JSON');
    }
  }

  /// Debug only: method, path, status, time. Never the token (R11).
  void _log(String method, Uri uri, int status, Stopwatch watch) {
    if (!kDebugMode) return;
    log(
      '$method ${uri.host}${uri.path} -> $status in ${watch.elapsedMilliseconds} ms',
      name: 'api',
    );
  }
}
