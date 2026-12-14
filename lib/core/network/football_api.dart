import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class FootballApi {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.backendUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        if (AppConfig.demoAccessToken.isNotEmpty)
          'Authorization': 'Bearer ${AppConfig.demoAccessToken}',
      },
    ),
  );
  bool lastResponseFromCache = false;
  Future<List<Map<String, dynamic>>> get(
    String endpoint,
    Map<String, String> params,
  ) async {
    final keys = params.keys.toList()..sort();
    final query = Uri(
      queryParameters: {for (final key in keys) key: params[key]!},
    ).query;
    final cacheKey =
        'football_cache_v1:${AppConfig.backendUrl}:$endpoint?$query';
    final preferences = await SharedPreferences.getInstance();
    try {
      final response = await _dio.get<dynamic>(
        '/api/football/$endpoint',
        queryParameters: params,
      );
      final data = response.data;
      if (data is! Map || data['response'] is! List) {
        throw const FormatException('Invalid server response');
      }
      final result = (data['response'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      lastResponseFromCache = false;
      try {
        await preferences.setString(cacheKey, jsonEncode(result));
      } catch (_) {
        // Valid network data remains usable.
      }
      return result;
    } catch (_) {
      final cached = preferences.getString(cacheKey);
      if (cached == null) {
        rethrow;
      }
      final decoded = jsonDecode(cached) as List;
      final result = decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      lastResponseFromCache = true;
      return result;
    }
  }

  void dispose() {
    _dio.close();
  }
}
