import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/hive_data.dart';
import '../models/hive_note.dart';

class HiveRepository {
  HiveRepository(this._client);

  final SupabaseClient _client;

  Future<void> syncHive(HiveData hive) async {
    try {
      await _client
          .from('hives')
          .update({
            'apiary_name': hive.apiaryName,
            'baseline_weight': hive.baselineWeight,
            'notes': hive.notes
                .map((note) => {'date': note.date, 'text': note.text})
                .toList(),
            'location_history': hive.locationHistory,
            'archived_years': hive.archivedYears,
          })
          .eq('hive_id', hive.id);
    } catch (error) {
      debugPrint('Failed to sync hive data: $error');
    }
  }

  Future<List<HiveData>> loadOwnedHives({
    required String ownerId,
    required String language,
  }) async {
    final response = await _client
        .from('hives')
        .select()
        .eq('owner_id', ownerId)
        .order('created_at');
    final rows = response as List<dynamic>;

    return rows.map((rawRow) {
      final row = rawRow as Map<String, dynamic>;
      final notesRaw = row['notes'] as List<dynamic>? ?? [];
      final notes = notesRaw
          .map((note) => HiveNote(date: note['date'], text: note['text']))
          .toList();

      final historyRaw =
          row['location_history'] as List<dynamic>? ??
          [
            {
              'day': language == 'el' ? '1η Ημέρα (Άφιξη)' : 'Day 1 (Arrival)',
              'weight': 40.0,
              'gain': '+0.00 kg',
            },
          ];
      final locationHistory = historyRaw
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList();

      final archivedYearsRaw =
          row['archived_years'] as Map<String, dynamic>? ?? {};
      final archivedYears = <String, List<Map<String, dynamic>>>{};
      archivedYearsRaw.forEach((year, entries) {
        archivedYears[year] = (entries as List<dynamic>)
            .map((entry) => Map<String, dynamic>.from(entry as Map))
            .toList();
      });

      return HiveData(
        id: row['hive_id'] ?? 'N/A',
        name: row['hive_name'] ?? 'Κυψέλη',
        apiaryName: row['apiary_name'] ?? 'Μελισσοκομείο ΞΑΝΘΗΣ',
        regionDescription: 'ΞΑΝΘΗΣ',
        sitePlacedDate: DateTime.now(),
        lastTelemetryTime: DateTime.now().subtract(const Duration(minutes: 5)),
        currentWeight: 45.0,
        baselineWeight: ((row['baseline_weight'] as num?) ?? 40.0).toDouble(),
        outdoorTemp: 28.0,
        outdoorHumidity: 50.0,
        batteryVolts: 3.32,
        batteryPct: 95,
        signalDbm: -78,
        latitude: 41.1349,
        longitude: 24.8880,
        satellitesLocked: 8,
        isTheftAlertTriggered: row['is_theft_alert_triggered'] ?? false,
        notes: notes,
        weatherForecast: [],
        hourlyWeights48h: [45.0, 45.1, 45.3, 45.2, 45.5, 45.6],
        locationHistory: locationHistory,
        archivedYears: archivedYears,
        recentPath: [],
      );
    }).toList();
  }

  Future<List<Map<String, dynamic>>> loadRecentTelemetry(String hiveId) async {
    final response = await _client
        .from('telemetry')
        .select()
        .eq('hive_id', hiveId)
        .order('created_at', ascending: false)
        .limit(48);

    return (response as List<dynamic>)
        .map((row) => row as Map<String, dynamic>)
        .toList();
  }
}
