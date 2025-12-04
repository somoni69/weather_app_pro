import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../locator.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = getIt<WeatherService>();
  final LocationService _locationService = getIt<LocationService>();

  Weather? _currentWeather;
  List<Weather> _hourlyForecast = [];
  List<Weather> _dailyForecast = [];

  bool _isLoading = false;
  String _error = '';

  Weather? get weather => _currentWeather;
  List<Weather> get hourlyForecast => _hourlyForecast;
  List<Weather> get dailyForecast => _dailyForecast;

  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchWeatherByLocation() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();

      // 1. Текущая погода (параллельно)
      _currentWeather = await _weatherService.getWeather(
          position.latitude, position.longitude);

      // 2. Прогноз (параллельно)
      final fullForecast = await _weatherService.getForecast(
          position.latitude, position.longitude);

      _filterForecast(fullForecast);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherByCity(String cityName) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getWeatherByCity(cityName);

      // OpenWeather бесплатный API не дает поиск прогноза по имени города напрямую координаты.
      // Но у нас уже есть координаты в _currentWeather (если бы мы их хранили).
      // Для простоты пока оставим только текущую погоду при поиске,
      // или нужно делать два запроса (сначала найти координаты города, потом прогноз).
      // Пока оставим так:
      _hourlyForecast = [];
      _dailyForecast = [];
    } catch (e) {
      _error = "Не удалось найти город";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Логика разделения списка на "По часам" и "По дням"
  void _filterForecast(List<Weather> fullList) {
    // 1. Почасовой: берем первые 8 записей (24 часа)
    _hourlyForecast = fullList.take(8).toList();

    // 2. По дням: берем погоду, которая будет в 12:00 каждого следующего дня
    // (Это упрощение, в идеале нужно искать макс/мин температуру за день)
    _dailyForecast = fullList.where((w) {
      // Оставляем только те записи, где время 12:00 или 15:00
      return w.date.hour == 12 ||
          w.date.hour == 13 ||
          w.date.hour == 14 ||
          w.date.hour == 15;
    }).toList();

    // Убираем "сегодня" из списка дней, если оно туда попало
    final now = DateTime.now();
    _dailyForecast.removeWhere((w) => w.date.day == now.day);
  }

  // ... (метод getLottieAnimation оставляем без изменений, но можно сделать его static или принимать код)
  String getLottieAnimation(String? iconCode) {
    if (iconCode == null) return 'assets/loading.json';
    switch (iconCode) {
      case '01d':
        return 'assets/sunny.json';
      case '01n':
        return 'assets/moon.json';
      case '02d':
      case '02n':
        return 'assets/cloudy.json';
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        return 'assets/cloudy.json';
      case '09d':
      case '09n':
        return 'assets/rain.json';
      case '10d':
      case '10n':
        return 'assets/rain.json';
      case '11d':
      case '11n':
        return 'assets/thunder.json';
      case '13d':
      case '13n':
        return 'assets/snow.json';
      case '50d':
      case '50n':
        return 'assets/mist.json';
      default:
        return 'assets/sunny.json';
    }
  }
}
