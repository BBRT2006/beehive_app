import 'package:latlong2/latlong.dart' hide Path;

import 'day_forecast.dart';
import 'hive_note.dart';

class HiveData {
  String id;
  String name;
  String apiaryName;
  String regionDescription;
  DateTime sitePlacedDate;
  DateTime? lastTelemetryTime;
  double currentWeight;
  double baselineWeight;
  double preInspectionWeight;
  double outdoorTemp;
  double outdoorHumidity;
  double batteryVolts;
  int batteryPct;
  int signalDbm;
  double latitude;
  double longitude;
  int satellitesLocked;

  int fireRiskCategoryToday;
  int fireRiskCategoryTomorrow;

  bool isTheftAlertTriggered;
  bool isInspectionMode;
  int inspectionRemaining;
  bool isTransportMode;
  DateTime? transportStartTime;
  int transportRemaining;

  List<HiveNote> notes;
  List<DayForecast> weatherForecast;
  List<double> hourlyWeights48h;
  List<Map<String, dynamic>> locationHistory;
  Map<String, List<Map<String, dynamic>>> archivedYears;

  List<LatLng> recentPath;

  HiveData({
    required this.id,
    required this.name,
    required this.apiaryName,
    required this.regionDescription,
    required this.sitePlacedDate,
    this.lastTelemetryTime,
    required this.currentWeight,
    required this.baselineWeight,
    this.preInspectionWeight = 0.0,
    required this.outdoorTemp,
    required this.outdoorHumidity,
    required this.batteryVolts,
    required this.batteryPct,
    required this.signalDbm,
    required this.satellitesLocked,
    required this.latitude,
    required this.longitude,
    this.fireRiskCategoryToday = 2,
    this.fireRiskCategoryTomorrow = 2,
    this.isTheftAlertTriggered = false,
    this.isInspectionMode = false,
    this.inspectionRemaining = 2700,
    this.isTransportMode = false,
    this.transportStartTime,
    this.transportRemaining = 86400,
    required this.notes,
    required this.weatherForecast,
    required this.hourlyWeights48h,
    required this.locationHistory,
    required this.archivedYears,
    this.recentPath = const [],
  });
}
