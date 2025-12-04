import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class WeatherService {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Weather> getWeather(double lat, double lon) async {
    try {
      final apiKey = dotenv.env['WEATHER_KEY'];

      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': apiKey,
          'units': 'metric',
          'lang': 'ru',
        },
      );

      if (response.statusCode == 200) {
        return Weather.fromJson(response.data);
      } else {
        throw Exception('Ошибка загрузки погоды');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  Future<Weather> getWeatherByCity(String cityName) async {
    final apiKey = dotenv.env['WEATHER_KEY'];

    // ОТЛАДКА:
    print('Ищу город: $cityName с ключом: $apiKey');

    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'q': cityName,
          'appid': apiKey,
          'units': 'metric',
          'lang': 'ru',
        },
      );

      print('Ответ сервера: ${response.statusCode}'); // 200 = ОК

      if (response.statusCode == 200) {
        return Weather.fromJson(response.data);
      } else {
        throw Exception('Город не найден');
      }
    } catch (e) {
      print('ОШИБКА ПОИСКА: $e'); // Увидим ошибку в консоли
      throw Exception('Ошибка: $e');
    }
  }

  // Получение прогноза на 5 дней
  Future<List<Weather>> getForecast(double lat, double lon) async {
    try {
      final apiKey = dotenv.env['WEATHER_KEY'];
      // ВНИМАНИЕ: Другой URL (forecast)
      final url = 'https://api.openweathermap.org/data/2.5/forecast';

      final response = await _dio.get(url, queryParameters: {
        'lat': lat,
        'lon': lon,
        'appid': apiKey,
        'units': 'metric',
        'lang': 'ru',
      });

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['list'];
        // Превращаем JSON-список в список объектов Weather
        return list.map((json) => Weather.fromJson(json)).toList();
      } else {
        throw Exception('Ошибка загрузки прогноза');
      }
    } catch (e) {
      throw Exception('Ошибка сети (прогноз): $e');
    }
  }
}
