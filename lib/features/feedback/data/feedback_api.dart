import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/errors/failure.dart';

/// Sends feedback to the developer's inbox through Formspree, so the user
/// never leaves the app. No server of our own.
class FeedbackApi {
  FeedbackApi(this._dio);

  final Dio _dio;

  /// Throws a [Failure] if the message could not be sent.
  Future<void> send({required String message, String? email}) async {
    try {
      await _dio.post<void>(
        'https://formspree.io/f/${AppInfo.feedbackFormId}',
        data: {
          'message': message,
          if (email != null && email.isNotEmpty) 'email': email,
          '_subject': '${AppInfo.name} feedback (v${AppInfo.version})',
          'app': '${AppInfo.name} ${AppInfo.version}',
          'system': Platform.operatingSystemVersion,
        },
        options: Options(headers: {'Accept': 'application/json'}),
      );
    } on DioException {
      throw const Failure(
          'Could not send your message. Check your internet connection '
          'and try again.');
    }
  }
}
