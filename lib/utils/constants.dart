class AppConstants {
  AppConstants._();

  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String weatherBoxName = 'weather_cache';
  static const String cachedCitiesKey = 'cached_cities';

  // Default cities shown on first launch
  static const List<String> defaultCities = [
    'Batam',
    'Jakarta',
    'Singapore',
    'Kuala Lumpur',
    'Bangkok',
    'Tokyo',
    'Seoul',
    'Sydney',
    'London',
    'New York',
  ];
}
