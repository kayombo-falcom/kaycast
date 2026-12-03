import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failure.dart';

/// Downloads the raw JSON lists from the iptv-org API.
class IptvOrgApi {
  IptvOrgApi(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> countries() =>
      _getList(ApiConstants.countries);
  Future<List<Map<String, dynamic>>> channels() =>
      _getList(ApiConstants.channels);
  Future<List<Map<String, dynamic>>> streams() =>
      _getList(ApiConstants.streams);
  Future<List<Map<String, dynamic>>> logos() => _getList(ApiConstants.logos);
  Future<List<Map<String, dynamic>>> blocklist() =>
      _getList(ApiConstants.blocklist);

  Future<List<Map<String, dynamic>>> _getList(String file) async {
    try {
      final response = await _dio.get<List<dynamic>>(file);
      return (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList();
    } on DioException catch (e) {
      throw Failure('Could not load $file. Check your internet connection. '
          '(${e.type.name})');
    }
  }
}
