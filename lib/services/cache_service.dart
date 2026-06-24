import 'package:hive/hive.dart';

import '../models/weather.dart';
import '../utils/constants.dart';

/// Thin wrapper over Hive. Isolates storage logic from providers and UI.
class CacheService {
  Box<Weather> get _box =>
      Hive.box<Weather>(AppConstants.weatherBoxName);

  /// Save / overwrite weather for a city, keyed by lowercased city name.
  Future<void> saveWeather(Weather weather) async {
    await _box.put(weather.city.toLowerCase(), weather);
  }

  /// Save a batch.
  Future<void> saveAll(List<Weather> list) async {
    final map = {for (final w in list) w.city.toLowerCase(): w};
    await _box.putAll(map);
  }

  /// Return all cached weather, sorted by most recently fetched.
  List<Weather> loadAll() {
    final list = _box.values.toList();
    list.sort((a, b) => b.fetchedAt.compareTo(a.fetchedAt));
    return list;
  }

  Weather? loadOne(String city) => _box.get(city.toLowerCase());

  Future<void> clear() async => _box.clear();
}
