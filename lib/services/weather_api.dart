import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/weather.dart';
import '../utils/constants.dart';
import '../utils/exceptions.dart';

/// Pure HTTP layer. Knows nothing about caching or UI.
/// Only responsibility: talk to OpenWeather and return [Weather] objects or throw typed exceptions.
class WeatherApi {
  final Dio _dio;

  WeatherApi({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  String get _apiKey => dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  /// Fetch current weather for a single city.
  Future<Weather> fetchWeather(String city) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': city,
          'appid': _apiKey,
          'units': 'metric',
        },
      );
      return Weather.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioError(e, city);
    } catch (_) {
      throw const UnknownException();
    }
  }

  /// Fetch multiple cities concurrently. Failures for individual cities are
  /// swallowed so one bad city doesn't break the whole list.
  Future<List<Weather>> fetchMany(List<String> cities) async {
    final futures = cities.map((c) async {
      try {
        return await fetchWeather(c);
      } catch (_) {
        return null;
      }
    });
    final results = await Future.wait(futures);
    return results.whereType<Weather>().toList();
  }

  AppException _mapDioError(DioException e, String city) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NoInternetException();
    }
    if (e.response?.statusCode == 404) {
      return CityNotFoundException(city);
    }
    return ApiException(
      'Gagal memuat data cuaca.',
      statusCode: e.response?.statusCode,
    );
  }
}
