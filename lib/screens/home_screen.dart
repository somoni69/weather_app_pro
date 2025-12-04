import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../providers/weather_provider.dart';
import '../models/weather_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  List<Color> _getBackgroundColors(String? iconCode) {
    if (iconCode == null) {
      return [const Color(0xFF4A00E0), const Color(0xFF8E2DE2)];
    }
    
    switch (iconCode) {
      case '01d': return [const Color(0xFF2980B9), const Color(0xFF6DD5FA)];
      case '01n': return [const Color(0xFF0F2027), const Color(0xFF203A43)];
      case '02d': case '03d': case '04d':
        return [const Color(0xFF4B6CB7), const Color(0xFF182848)];
      case '02n': case '03n': case '04n':
        return [const Color(0xFF232526), const Color(0xFF414345)];
      case '09d': case '10d': case '11d':
        return [const Color(0xFF373B44), const Color(0xFF4286f4)];
      case '13d': return [const Color(0xFF83a4d4), const Color(0xFFb6fbff)];
      case '50d': return [const Color(0xFF3E5151), const Color(0xFFDECBA4)];
      default: return [const Color(0xFF654EA3), const Color(0xFFEAAFC8)];
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(context, listen: false).fetchWeatherByLocation();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    if (_searchController.text.isNotEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      Provider.of<WeatherProvider>(context, listen: false)
          .fetchWeatherByCity(_searchController.text);
      _searchController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    final weather = provider.weather;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ФОН
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _getBackgroundColors(weather?.iconCode),
              ),
            ),
          ),
          
          // ДЕКОРАТИВНЫЕ КРУГИ
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(0.1),
              ),
            ),
          ),

          // КОНТЕНТ
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  onRefresh: () async => await provider.fetchWeatherByLocation(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: 10),
                            
                            // ПОИСК
                            _buildSearchField(provider),

                            const SizedBox(height: 20),

                            // ИНФОРМАЦИЯ
                            provider.isLoading
                                ? const SizedBox(
                                    height: 400,
                                    child: Center(
                                      child: CircularProgressIndicator(color: Colors.white),
                                    ),
                                  )
                                : provider.error.isNotEmpty
                                    ? SizedBox(
                                        height: 400,
                                        child: Center(
                                          child: Text(
                                            provider.error,
                                            style: const TextStyle(color: Colors.white, fontSize: 16),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      )
                                    : weather == null
                                        ? const SizedBox(
                                            height: 400,
                                            child: Center(
                                              child: Text(
                                                'Введите город',
                                                style: TextStyle(color: Colors.white),
                                              ),
                                            ),
                                          )
                                        : _buildWeatherInfo(weather, provider),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(WeatherProvider provider) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    hintText: 'Найти город...',
                    hintStyle: TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.my_location, color: Colors.white),
                onPressed: () => provider.fetchWeatherByLocation(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(Weather weather, WeatherProvider provider) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          weather.cityName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 5.0,
                color: Color.fromARGB(150, 0, 0, 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Text(
          DateFormat('EEEE, d MMMM', 'ru').format(DateTime.now()).capitalize(),
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 30),
        
        // АНИМАЦИЯ ПОГОДЫ
        SizedBox(
          height: 200,
          width: 200,
          child: Lottie.asset(
            provider.getLottieAnimation(weather.iconCode),
            fit: BoxFit.contain,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // ТЕМПЕРАТУРА
        Text(
          '${weather.temperature.round()}°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 80,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(2, 2),
                blurRadius: 10.0,
                color: Color.fromARGB(100, 0, 0, 0),
              ),
            ],
          ),
        ),
        
        // ОПИСАНИЕ
        Text(
          weather.description.toUpperCase(),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 20,
            letterSpacing: 2,
          ),
        ),
        
        const SizedBox(height: 40),

        // КАРТОЧКА ДЕТАЛЕЙ
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(Icons.wind_power, '${weather.windSpeed} м/с', 'Ветер'),
                  _buildDetailItem(Icons.water_drop, '${weather.humidity}%', 'Влажность'),
                  _buildDetailItem(Icons.thermostat, '${weather.feelsLike}°', 'Ощущается'),
                ],
              ),
              const Divider(color: Colors.white24, height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(Icons.visibility, '${(weather.visibility / 1000).toStringAsFixed(1)} км', 'Видимость'),
                  _buildDetailItem(Icons.speed, '${weather.pressure} гПа', 'Давление'),
                  _buildDetailItem(Icons.wb_sunny, '12 ч', 'Свет. день'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ПОЧАСОВОЙ ПРОГНОЗ
        if (provider.hourlyForecast.isNotEmpty) _buildHourlyForecast(provider),

        const SizedBox(height: 20),

        // ПРОГНОЗ НА НЕДЕЛЮ
        if (provider.dailyForecast.isNotEmpty) _buildDailyForecast(provider),
        
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildHourlyForecast(WeatherProvider provider) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Сегодня", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: provider.hourlyForecast.length,
              itemBuilder: (ctx, i) {
                final item = provider.hourlyForecast[i];
                return Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('HH:mm').format(item.date),
                        style: const TextStyle(color: Colors.white),
                      ),
                      SizedBox(
                        height: 30,
                        width: 30,
                        child: Lottie.asset(provider.getLottieAnimation(item.iconCode)),
                      ),
                      Text(
                        '${item.temperature.round()}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDailyForecast(WeatherProvider provider) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("На неделю", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Column(
            children: provider.dailyForecast.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        DateFormat('EEEE', 'ru').format(item.date).capitalize(),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                    SizedBox(
                      height: 30,
                      width: 30,
                      child: Lottie.asset(provider.getLottieAnimation(item.iconCode)),
                    ),
                    Text(
                      '${item.temperature.round()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}