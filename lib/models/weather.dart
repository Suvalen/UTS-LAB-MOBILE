import 'package:hive/hive.dart';

/// Weather data model.
///
/// We implement the Hive TypeAdapter manually instead of using code generation.
/// This keeps the project buildable without running `build_runner` and makes
/// the serialization logic explicit and easy to review.
class Weather {
  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String condition; // "Clouds", "Rain", etc.
  final String description; // "light rain"
  final String iconCode; // "10d"
  final DateTime fetchedAt;

  const Weather({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.fetchedAt,
  });

  /// Parse from OpenWeather /weather endpoint response.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final weatherList = (json['weather'] as List?) ?? [];
    final first = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    final main = (json['main'] as Map<String, dynamic>?) ?? {};
    final wind = (json['wind'] as Map<String, dynamic>?) ?? {};
    final sys = (json['sys'] as Map<String, dynamic>?) ?? {};

    return Weather(
      city: json['name'] as String? ?? 'Unknown',
      country: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0.0,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      condition: first['main'] as String? ?? 'Unknown',
      description: first['description'] as String? ?? '',
      iconCode: first['icon'] as String? ?? '01d',
      fetchedAt: DateTime.now(),
    );
  }

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';
}

/// Manual Hive TypeAdapter for [Weather].
class WeatherAdapter extends TypeAdapter<Weather> {
  @override
  final int typeId = 0;

  @override
  Weather read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Weather(
      city: fields[0] as String,
      country: fields[1] as String,
      temperature: fields[2] as double,
      feelsLike: fields[3] as double,
      humidity: fields[4] as int,
      windSpeed: fields[5] as double,
      condition: fields[6] as String,
      description: fields[7] as String,
      iconCode: fields[8] as String,
      fetchedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Weather obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.city)
      ..writeByte(1)
      ..write(obj.country)
      ..writeByte(2)
      ..write(obj.temperature)
      ..writeByte(3)
      ..write(obj.feelsLike)
      ..writeByte(4)
      ..write(obj.humidity)
      ..writeByte(5)
      ..write(obj.windSpeed)
      ..writeByte(6)
      ..write(obj.condition)
      ..writeByte(7)
      ..write(obj.description)
      ..writeByte(8)
      ..write(obj.iconCode)
      ..writeByte(9)
      ..write(obj.fetchedAt);
  }
}
