import 'package:dio/dio.dart';

import 'package:qyam_novers_mobile/app/core/network/mock/mock_database.dart';
import 'package:qyam_novers_mobile/app/core/values/constants/app_constants.dart';

/// Answers every request locally from [MockDatabase], so the app shows real
/// looking data while the original "qiam-api" server is offline.
///
/// Enabled by default. Run with `--dart-define=USE_MOCK_API=false` to talk to
/// a real server (see `AppUrls.baseUrl` and `backend/README.md`).
class MockApiInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Small delay so loading states and entrance animations are visible
    await Future.delayed(
      const Duration(
        milliseconds: AppConstants.mockApiLatency,
      ),
    );

    Object? body = options.data;

    if (body is FormData) {
      body = {
        for (final field in body.fields) field.key: field.value,
      };
    }

    final mockResponse = MockDatabase.instance.handle(
      method: options.method,
      uri: options.uri,
      body: body,
      authorization: options.headers['Authorization']?.toString(),
    );

    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: mockResponse.statusCode,
        data: mockResponse.body,
      ),
      true,
    );
  }
}
