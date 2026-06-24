import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import '../services/cache_service.dart';
import '../services/connectivity_service.dart';
import '../services/weather_api.dart';
import '../utils/constants.dart';
import '../utils/exceptions.dart';

// ---------------------------------------------------------------------------
// Service providers (singletons, injected anywhere)
// ---------------------------------------------------------------------------

final weatherApiProvider = Provider<WeatherApi>((ref) => WeatherApi());
final cacheServiceProvider = Provider<CacheService>((ref) => CacheService());
final connectivityServiceProvider =
    Provider<ConnectivityService>((ref) => ConnectivityService());

/// Live connectivity status stream.
final connectivityStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).onStatusChange();
});

// ---------------------------------------------------------------------------
// Search & filter state (plain providers, trivially testable)
// ---------------------------------------------------------------------------

/// Current search query typed by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Current filter: all, warm (>25°C), cold (<=25°C), rainy.
enum WeatherFilter { all, warm, cold, rainy }

final filterProvider =
    StateProvider<WeatherFilter>((ref) => WeatherFilter.all);

// ---------------------------------------------------------------------------
// Main weather list — offline-first, cache-aware.
// ---------------------------------------------------------------------------

/// Async state for the dashboard weather list.
/// - If online: fetch from API, save to cache, return fresh data.
/// - If offline: return cached data, or throw NoInternetException if cache empty.
class WeatherListNotifier extends AsyncNotifier<List<Weather>> {
  @override
  Future<List<Weather>> build() async {
    return _load();
  }

  Future<List<Weather>> _load() async {
    final cache = ref.read(cacheServiceProvider);
    final api = ref.read(weatherApiProvider);
    final connectivity = ref.read(connectivityServiceProvider);

    final online = await connectivity.isOnline();

    if (!online) {
      final cached = cache.loadAll();
      if (cached.isEmpty) {
        throw const NoInternetException();
      }
      return cached;
    }

    // Online — fetch fresh data for default cities.
    final fresh = await api.fetchMany(AppConstants.defaultCities);
    if (fresh.isEmpty) {
      // API reachable but returned nothing useful — fall back to cache.
      final cached = cache.loadAll();
      if (cached.isNotEmpty) return cached;
      throw const ApiException('Tidak ada data cuaca yang tersedia.');
    }
    await cache.saveAll(fresh);
    return fresh;
  }

  /// Pull-to-refresh handler.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  /// Add a specific city searched by the user.
  Future<void> addCity(String city) async {
    if (city.trim().isEmpty) return;
    final api = ref.read(weatherApiProvider);
    final cache = ref.read(cacheServiceProvider);

    try {
      final weather = await api.fetchWeather(city.trim());
      await cache.saveWeather(weather);
      // Rebuild list from cache.
      state = AsyncData(cache.loadAll());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final weatherListProvider =
    AsyncNotifierProvider<WeatherListNotifier, List<Weather>>(
  WeatherListNotifier.new,
);

// ---------------------------------------------------------------------------
// Derived provider: apply search + filter to the weather list.
// Recomputes automatically when list / query / filter change.
// ---------------------------------------------------------------------------

final filteredWeatherProvider = Provider<List<Weather>>((ref) {
  final async = ref.watch(weatherListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final filter = ref.watch(filterProvider);

  final data = async.value ?? const <Weather>[];

  return data.where((w) {
    // Search match
    final matchesQuery = query.isEmpty ||
        w.city.toLowerCase().contains(query) ||
        w.country.toLowerCase().contains(query);
    if (!matchesQuery) return false;

    // Filter match
    switch (filter) {
      case WeatherFilter.all:
        return true;
      case WeatherFilter.warm:
        return w.temperature > 25;
      case WeatherFilter.cold:
        return w.temperature <= 25;
      case WeatherFilter.rainy:
        return w.condition.toLowerCase().contains('rain') ||
            w.condition.toLowerCase().contains('drizzle');
    }
  }).toList();
});
