import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class SelaAccount {
  const SelaAccount(this.name, this.email, this.demo);

  factory SelaAccount.fromJson(Map<String, dynamic> data) => SelaAccount(
    data['name'] as String,
    data['email'] as String?,
    data['demo'] == true,
  );

  final String name;
  final String? email;
  final bool demo;
}

class PlaceVisit {
  const PlaceVisit(this.placeId, this.visitedAt, this.stars, this.review);

  factory PlaceVisit.fromJson(Map<String, dynamic> data) => PlaceVisit(
    data['placeId'] as String,
    DateTime.parse(data['visitedAt'] as String).toLocal(),
    data['stars'] as int?,
    data['review'] as String?,
  );

  final String placeId;
  final DateTime visitedAt;
  final int? stars;
  final String? review;
}

class _AccountRequestException implements Exception {
  const _AccountRequestException(this.status, this.message);

  final int status;
  final String message;
}

class AccountSession extends ChangeNotifier {
  AccountSession(String baseUrl) : _base = Uri.parse(baseUrl);

  static const _storage = MethodChannel('sela/profile');
  final Uri _base;
  String? _token;
  SelaAccount? account;
  List<PlaceVisit> visits = const [];
  String? error;
  bool busy = false;
  bool _disposed = false;

  Future<void> _remember(String? token) async {
    try {
      await _storage.invokeMethod<void>('saveAccountSession', token);
    } on PlatformException {
      // The session is still available until the app is closed.
    } on MissingPluginException {
      // Local persistence is only available on Android.
    }
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, Object>? body,
    String? authorization,
  }) async {
    final request = http.Request(method, _base.resolve(path));
    request.headers['Accept'] = 'application/json';
    if (authorization != null) {
      request.headers['Authorization'] = 'Bearer $authorization';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final client = http.Client();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw _AccountRequestException(
          response.statusCode,
          data['error'] as String? ?? 'Data akun belum bisa diproses.',
        );
      }
      return data;
    } finally {
      client.close();
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (busy || _disposed) return false;
    error = null;
    busy = true;
    notifyListeners();
    try {
      await action();
      return true;
    } on _AccountRequestException catch (failure) {
      error = failure.message;
      if (failure.status == 401 && _token != null) {
        _token = null;
        account = null;
        visits = const [];
        await _remember(null);
      }
      return false;
    } on Exception {
      error = 'Server akun belum terhubung. Coba lagi.';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> restore() async {
    String? token;
    try {
      token = await _storage.invokeMethod<String>('readAccountSession');
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
    if (token == null || _disposed) return;
    _token = token;
    await _run(() async {
      final data = await _request('GET', '/account', authorization: token);
      final history = await _request('GET', '/visits', authorization: token);
      account = SelaAccount.fromJson(data);
      _readVisits(history);
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
    String? name,
  }) => _signIn(name == null ? '/auth/login' : '/auth/register', {
    'email': email,
    'password': password,
    'name': ?name,
  });

  Future<bool> useDemo() => _signIn('/auth/demo');

  Future<bool> _signIn(String path, [Map<String, Object>? body]) =>
      _run(() async {
        final data = await _request('POST', path, body: body);
        final token = data['token'] as String;
        final history = await _request('GET', '/visits', authorization: token);
        _token = token;
        account = SelaAccount.fromJson(data['account'] as Map<String, dynamic>);
        _readVisits(history);
        await _remember(token);
      });

  Future<bool> signOut() => _run(() async {
    try {
      await _request('POST', '/auth/logout', authorization: _token);
    } finally {
      _token = null;
      account = null;
      visits = const [];
      await _remember(null);
    }
  });

  Future<bool> rename(String name) => _run(() async {
    final data = await _request(
      'PATCH',
      '/account',
      authorization: _token,
      body: {'name': name},
    );
    account = SelaAccount.fromJson(data);
  });

  PlaceVisit? visitFor(String id) =>
      visits.where((visit) => visit.placeId == id).firstOrNull;

  Future<bool> recordVisit(String id) =>
      _changeVisits('POST', '/visits', {'placeId': id});

  Future<bool> saveReview(PlaceVisit visit, int stars, String review) =>
      _changeVisits('PUT', '/reviews', {
        'placeId': visit.placeId,
        'stars': stars,
        'review': review,
      });

  Future<bool> _changeVisits(
    String method,
    String path,
    Map<String, Object> body,
  ) => _run(
    () async => _readVisits(
      await _request(method, path, authorization: _token, body: body),
    ),
  );

  void _readVisits(Map<String, dynamic> data) {
    visits = List.unmodifiable(
      (data['visits'] as List).map(
        (item) => PlaceVisit.fromJson(item as Map<String, dynamic>),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class AccountScope extends InheritedNotifier<AccountSession> {
  const AccountScope({
    super.key,
    required AccountSession session,
    required super.child,
  }) : super(notifier: session);

  static AccountSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>()?.notifier;
}
