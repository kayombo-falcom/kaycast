import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failure.dart';
import '../domain/live_station.dart';

/// Downloads live.json, which a GitHub Action refreshes every 15 minutes.
class LiveApi {
  LiveApi(this._dio);

  final Dio _dio;

  Future<LiveList> list() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
          '${ApiConstants.liveBaseUrl}${ApiConstants.liveList}');
      return LiveList.fromJson(response.data!);
    } on DioException catch (e) {
      throw Failure('Could not load the YouTube Live list. (${e.type.name})');
    }
  }
}
