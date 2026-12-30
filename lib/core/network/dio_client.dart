import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_app/core/network/api_contants.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static const String _boxName = 'api_settings';
  static const String _urlKey = 'base_url';

  // Load saved URL when app starts
  static Future<void> initialize() async {
    final box = Hive.box<String>(_boxName);
    final savedUrl = box.get(_urlKey);

    if (savedUrl != null && savedUrl.isNotEmpty) {
      dio.options.baseUrl = savedUrl;
    }
  }

  // Update and save URL
  static Future<void> updateBaseUrl(String url) async {
    final cleanUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(cleanUrl);

    if (uri == null ||
        uri.host.isEmpty ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      throw Exception('Please enter a valid URL');
    }

    final box = Hive.box<String>(_boxName);

    await box.put(_urlKey, cleanUrl);

    dio.options.baseUrl = cleanUrl;
  }

  // Get current URL
  static String get currentBaseUrl => dio.options.baseUrl;
}