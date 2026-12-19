import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/beehive_app.dart';

export 'app/beehive_app.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  debugPrint(
    "🚨 ΞΥΠΝΗΜΑ ΣΤΟ ΠΑΡΑΣΚΗΝΙΟ: Ήρθε ειδοποίηση με ID: ${message.messageId}",
  );

  final prefs = await SharedPreferences.getInstance();
  await prefs.reload();

  final title = message.notification?.title ?? message.data['title'] ?? '';
  final type = message.data['type'] ?? '';
  final hiveName = message.data['hive_name'] ?? 'Κυψέλη';
  final hiveId = message.data['hive_id'] ?? '';

  final isTheft =
      type == 'theft' ||
      title.contains('ΚΛΟΠΗ') ||
      title.contains('THEFT') ||
      title.contains('ΣΥΝΑΓΕΡΜΟΣ');

  // --- ΑΥΣΤΗΡΗ ΑΠΟΦΥΓΗ ΔΙΠΛΟΤΥΠΩΝ (5-minute Debounce) ---
  final history = prefs.getStringList('alerts_history_log') ?? [];
  bool isDuplicate = false;

  for (var log in history) {
    try {
      final item = jsonDecode(log);
      final logTime = DateTime.parse(item['date']);
      // Αν υπάρχει ήδη κλοπή για αυτή την κυψέλη τα τελευταία 5 λεπτά, είναι διπλότυπο!
      if (isTheft &&
          item['isTheft'] == true &&
          item['hive_id'] == hiveId &&
          DateTime.now().difference(logTime).inMinutes < 5) {
        isDuplicate = true;
        break;
      }
    } catch (_) {}
  }

  // Αγνόησε άδεια μηνύματα ή διπλότυπα
  if (isDuplicate ||
      (title.isEmpty &&
          (message.notification?.body ?? message.data['body'] ?? '').isEmpty &&
          !isTheft)) {
    return;
  }

  // Καταγραφή στο ιστορικό
  final logEntry = jsonEncode({
    'title': isTheft
        ? '🚨 Συναγερμός Κλοπής'
        : (title.isNotEmpty ? title : 'Ειδοποίηση'),
    'body': message.notification?.body ?? message.data['body'] ?? '',
    'date': DateTime.now().toIso8601String(),
    'isTheft': isTheft,
    'hive_id': hiveId,
    'hive_name': hiveName,
  });
  history.insert(0, logEntry);
  await prefs.setStringList('alerts_history_log', history);

  // The native Firebase service owns alarm playback. Keeping a second Dart
  // player here allowed the notification action to silence only one alarm.
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://epushislkdntilbobdgk.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVwdXNoaXNsa2RudGlsYm9iZGdrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgwNzc3MjUsImV4cCI6MjEwMzY1MzcyNX0.HjmJPQEKs_GHQtaN9Jk7kHB7AwaQdnJeq5_BvaCL3c0',
    );
  } catch (e) {
    debugPrint("⚠️ Supabase Init Error: $e");
  }

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await FirebaseMessaging.instance.requestPermission();

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    final fcmToken = await FirebaseMessaging.instance.getToken().timeout(
      const Duration(seconds: 4),
      onTimeout: () => null,
    );
    if (fcmToken != null) {
      debugPrint("📱 TO ΜΟΝΑΔΙΚΟ FCM TOKEN ΑΥΤΟΥ ΤΟΥ ΚΙΝΗΤΟΥ ΕΙΝΑΙ: $fcmToken");
    }
  } catch (e) {
    debugPrint("⚠️ Firebase Init Error: $e");
  }

  runApp(const BeehiveApp());
}
