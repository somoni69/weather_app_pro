import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('GPS отключен');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Нет разрешения на геолокацию');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Геолокация запрещена навсегда. Измените настройки.');
    }

    return await Geolocator.getCurrentPosition();
  }
}
