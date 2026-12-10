import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:samy_mossad_assistant/core/dio_helper.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, this.body, this.contentType);
  final int statusCode;
  final String body;
  final String contentType;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(body, statusCode, headers: {
      Headers.contentTypeHeader: [contentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(int status, String body, String contentType) {
  final dio = Dio(BaseOptions(validateStatus: (_) => true));
  dio.httpClientAdapter = _FakeAdapter(status, body, contentType);
  dio.interceptors.add(NonJsonResponseInterceptor());
  return dio;
}

void main() {
  test('HTML error page becomes an API error map', () async {
    final res = await _dio(500, '<!DOCTYPE html><html>Server Error</html>',
            'text/html; charset=UTF-8')
        .get('/x');

    expect(res.data, isA<Map<String, dynamic>>());
    expect(res.data['status'], false);
    expect(res.data['statusCode'], 500);
    expect(res.data['message'], contains('500'));
  });

  test('JSON responses pass through untouched', () async {
    final body = jsonEncode({
      'status': true,
      'data': [
        {'id': 1, 'students': []}
      ],
      'message': 'ok',
    });
    final res = await _dio(200, body, 'application/json').get('/x');

    expect(res.data['status'], true);
    expect(res.data['data'][0]['id'], 1);
  });
}
