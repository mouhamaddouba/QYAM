// Standalone mock server for the Qyam app.
//
// It serves the same contract as the original "qiam-api" backend, from the
// same data the app uses offline (lib/app/core/network/mock/mock_database.dart).
//
//   dart run backend/bin/server.dart            # http://localhost:8080/qiam-api
//   PORT=4041 dart run backend/bin/server.dart
//
// Then run the app against it:
//   flutter run --dart-define=USE_MOCK_API=false \
//               --dart-define=API_BASE_URL=http://10.0.2.2:8080/qiam-api

import 'dart:convert';
import 'dart:io';

import '../../lib/app/core/network/mock/mock_database.dart';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);

  stdout.writeln('Qyam mock API listening on http://0.0.0.0:$port/qiam-api');

  await for (final request in server) {
    _handle(request);
  }
}

Future<void> _handle(HttpRequest request) async {
  final response = request.response;

  response.headers
    ..contentType = ContentType.json
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Headers', 'Authorization, Content-Type')
    ..set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');

  try {
    if (request.method == 'OPTIONS') {
      response.statusCode = HttpStatus.noContent;
      return;
    }

    final path = request.uri.path;

    if (path == '/' || path == '/qiam-api' || path == '/qiam-api/') {
      response.write(jsonEncode(MockDatabase.instance.health()));
      return;
    }

    final rawBody = await utf8.decoder.bind(request).join();

    final result = MockDatabase.instance.handle(
      method: request.method,
      uri: request.uri,
      body: _parseBody(rawBody, request.headers.contentType),
      authorization: request.headers.value(HttpHeaders.authorizationHeader),
    );

    response.statusCode = result.statusCode;
    response.write(jsonEncode(result.body));
  } catch (error) {
    response.statusCode = HttpStatus.internalServerError;
    response.write(jsonEncode({
      'succeeded': false,
      'key': '',
      'message': error.toString(),
      'pagedList': null,
      'data': null,
    }));
  } finally {
    stdout.writeln(
      '${DateTime.now().toIso8601String()} ${request.method} ${request.uri} -> ${response.statusCode}',
    );
    await response.close();
  }
}

Object? _parseBody(String rawBody, ContentType? contentType) {
  if (rawBody.isEmpty) {
    return null;
  }

  if (contentType?.mimeType == 'application/x-www-form-urlencoded') {
    return Uri.splitQueryString(rawBody);
  }

  // Multipart (profile update): keep the plain text fields only
  if (contentType?.mimeType == 'multipart/form-data') {
    final fields = <String, String>{};
    final matches = RegExp(
      r'name="([^"]+)"\r\n\r\n([^\r]*)\r\n',
    ).allMatches(rawBody);

    for (final match in matches) {
      fields[match.group(1)!] = match.group(2)!;
    }

    return fields;
  }

  try {
    return jsonDecode(rawBody);
  } catch (_) {
    return rawBody;
  }
}
