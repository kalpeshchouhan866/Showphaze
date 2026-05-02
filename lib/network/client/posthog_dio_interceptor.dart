import 'package:dio/dio.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class PostHogDioInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    options.extra['posthog_start_time'] = startTime;

    try {
      final Map<String, Object> properties = {
        'method': options.method,
        'url': options.uri.toString(),
        'path': options.path,
        'query_params': options.queryParameters,
      };
      Posthog().capture(
        eventName: 'network_request',
        properties: properties,
      );
    } catch (e) {
      // Ignore PostHog errors to avoid disrupting app flow
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final startTime =
        response.requestOptions.extra['posthog_start_time'] as int?;
    final duration = startTime != null
        ? DateTime.now().millisecondsSinceEpoch - startTime
        : null;

    try {
      final Map<String, Object> properties = {
        'method': response.requestOptions.method,
        'url': response.requestOptions.uri.toString(),
        'path': response.requestOptions.path,
        'status_code': response.statusCode ?? 0,
        'duration_ms': duration ?? 0,
        // 'response_data': response.data, // Uncomment to log full response (careful with PII)
      };
      Posthog().capture(
        eventName: 'network_response',
        properties: properties,
      );
    } catch (e) {
      // Ignore PostHog errors
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final startTime = err.requestOptions.extra['posthog_start_time'] as int?;
    final duration = startTime != null
        ? DateTime.now().millisecondsSinceEpoch - startTime
        : null;

    try {
      final Map<String, Object> properties = {
        'method': err.requestOptions.method,
        'url': err.requestOptions.uri.toString(),
        'path': err.requestOptions.path,
        'status_code': err.response?.statusCode ?? 0,
        'error_type': err.type.toString(),
        'message': err.message ?? '',
        'duration_ms': duration ?? 0,
        'response_data': err.response?.data?.toString() ?? '',
      };
      Posthog().capture(
        eventName: 'network_error',
        properties: properties,
      );
    } catch (e) {
      // Ignore PostHog errors
    }

    super.onError(err, handler);
  }
}
