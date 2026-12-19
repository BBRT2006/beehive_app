class DayForecast {
  final String dayName;
  final String dateStr;
  final double maxTemp;
  final double minTemp;
  final double maxWindSpeedKmH;
  final int maxHumidity;
  final int weatherCode;
  final int rainProbability;

  DayForecast({
    required this.dayName,
    required this.dateStr,
    required this.maxTemp,
    required this.minTemp,
    required this.maxWindSpeedKmH,
    required this.maxHumidity,
    required this.weatherCode,
    required this.rainProbability,
  });
}
