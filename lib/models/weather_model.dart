class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final double windSpeed;
  final int humidity;
  final int feelsLike;
  final String iconCode;
  final DateTime date; // <-- Новое поле: Время прогноза
  final int pressure; // Давление
  final int visibility; // Видимость (в метрах)

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.windSpeed,
    required this.humidity,
    required this.feelsLike,
    required this.iconCode,
    required this.date,
    required this.pressure,
    required this.visibility,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: '', // Имя города берем отдельно, в списке его нет
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      feelsLike: (json['main']['feels_like'] as num).toInt(),
      iconCode: json['weather'][0]['icon'] ?? '01d',
      // API отдает дату в секундах (Unix timestamp)
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      pressure: json['main']['pressure'] ?? 0,
      visibility: json['visibility'] ?? 0,
    );
  }
}
