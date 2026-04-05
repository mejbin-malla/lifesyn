class WeatherCondition {
  final String condition; // sunny, rainy, cloudy, snowy, etc.
  final double temperature;
  final int humidity;
  final double windSpeed;
  final DateTime date;

  WeatherCondition({
    required this.condition,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.date,
  });

  bool get isFavorableForWork {
    // Favorable conditions for outdoor work
    final isSunny = condition.toLowerCase().contains('sunny') ||
        condition.toLowerCase().contains('clear');
    final isTempGood = temperature >= 15 && temperature <= 28;
    final isWindGood = windSpeed < 30;

    return isSunny && isTempGood && isWindGood;
  }

  bool get isUnfavorableForWork {
    final isRainy = condition.toLowerCase().contains('rain') ||
        condition.toLowerCase().contains('storm');
    final isSnowy = condition.toLowerCase().contains('snow');
    final isTempBad = temperature < 0 || temperature > 35;
    final isWindBad = windSpeed >= 30;

    return isRainy || isSnowy || isTempBad || isWindBad;
  }

  String get recommendation {
    if (isUnfavorableForWork) {
      return '⚠️ Unfavorable weather. Consider indoor tasks.';
    } else if (isFavorableForWork) {
      return '✅ Great weather for outdoor activities!';
    }
    return '📌 Moderate weather conditions.';
  }
}

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();

  factory WeatherService() {
    return _instance;
  }

  WeatherService._internal();

  // Mock weather data - in production, use OpenWeatherMap API
  // For now, returning realistic mock data based on current date
  WeatherCondition getWeatherForDate(DateTime date) {
    final now = DateTime.now();
    final daysDifference = date.difference(now).inDays;

    // Simulate weather patterns
    final conditions = ['Sunny', 'Cloudy', 'Rainy', 'Partly Cloudy', 'Clear'];
    final conditionIndex =
        (daysDifference.abs() + date.day) % conditions.length;
    final condition = conditions[conditionIndex];

    // Simulate temperature (18-28°C range)
    final baseTemp = 22 + (daysDifference * 0.5).toInt();
    final temperature =
        (baseTemp + (date.day % 5) - 2).toDouble().clamp(10.0, 35.0);

    return WeatherCondition(
      condition: condition,
      temperature: temperature,
      humidity: 60 + (date.day % 30),
      windSpeed: (5.0 + (date.day % 20)).toDouble(),
      date: date,
    );
  }

  // Get current weather
  WeatherCondition getCurrentWeather() {
    return getWeatherForDate(DateTime.now());
  }

  // Get weather for next 7 days
  List<WeatherCondition> getWeatherForecast(int days) {
    final forecast = <WeatherCondition>[];
    for (int i = 0; i < days; i++) {
      forecast.add(getWeatherForDate(DateTime.now().add(Duration(days: i))));
    }
    return forecast;
  }

  // Find best days for rescheduling based on weather
  List<DateTime> findBestDaysForWork(DateTime from, DateTime to) {
    final bestDays = <DateTime>[];
    var current = from;

    while (current.isBefore(to)) {
      final weather = getWeatherForDate(current);
      if (weather.isFavorableForWork) {
        bestDays.add(current);
      }
      current = current.add(Duration(days: 1));
    }

    return bestDays;
  }
}
