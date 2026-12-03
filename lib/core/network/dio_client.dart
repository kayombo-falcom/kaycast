import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Shared HTTP client for the whole app.
Dio createDio() {
  return Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      responseType: ResponseType.json,
    ),
  );
}
