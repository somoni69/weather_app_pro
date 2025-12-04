import 'package:get_it/get_it.dart';
import 'services/weather_service.dart';
import 'services/location_service.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // 1. Сервис геолокации
  getIt.registerLazySingleton<LocationService>(() => LocationService());

  // 2. Сервис погоды
  getIt.registerLazySingleton<WeatherService>(() => WeatherService());
}