import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../features/auth/auth_screen.dart';
import '../features/dashboard/multi_hive_dashboard.dart';

class BeehiveApp extends StatefulWidget {
  const BeehiveApp({super.key});

  @override
  State<BeehiveApp> createState() => _BeehiveAppState();
}

class _BeehiveAppState extends State<BeehiveApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<AuthState>? _authStateSubscription;

  String _currentLanguage = 'el';
  bool _isWeightGainNotificationEnabled = true;
  bool _isSwarmingNotificationEnabled = true;

  int _telemetryIntervalMinutes = 60;
  int _inspectionTimerMinutes = 45;
  int _transportTimerHours = 24;

  @override
  void initState() {
    super.initState();
    _authStateSubscription = supabase.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showUpdatePasswordDialog();
        });
      }
    });
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _changeLanguage(String lang) => setState(() => _currentLanguage = lang);
  void _toggleWeightGainNotification(bool val) =>
      setState(() => _isWeightGainNotificationEnabled = val);
  void _toggleSwarmingNotification(bool val) =>
      setState(() => _isSwarmingNotificationEnabled = val);

  void _showUpdatePasswordDialog() {
    final context = _navigatorKey.currentContext;
    if (context == null) return;

    final pwdController = TextEditingController();
    bool isUpdating = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  const Icon(Icons.lock_reset, color: Color(0xFFD97706)),
                  const SizedBox(width: 8),
                  Text(
                    _currentLanguage == 'el'
                        ? 'Επαναφορά Κωδικού'
                        : 'Reset Password',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _currentLanguage == 'el'
                        ? 'Πληκτρολογήστε τον νέο σας κωδικό πρόσβασης.'
                        : 'Enter your new password.',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: pwdController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: _currentLanguage == 'el'
                          ? 'Νέος Κωδικός'
                          : 'New Password',
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isUpdating
                      ? null
                      : () async {
                          if (pwdController.text.length < 6) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _currentLanguage == 'el'
                                      ? 'Πρέπει να έχει 6+ χαρακτήρες.'
                                      : 'Must be at least 6 characters.',
                                ),
                              ),
                            );
                            return;
                          }
                          setDialogState(() => isUpdating = true);
                          try {
                            await supabase.auth.updateUser(
                              UserAttributes(
                                password: pwdController.text.trim(),
                              ),
                            );
                            if (context.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _currentLanguage == 'el'
                                        ? 'Ο κωδικός άλλαξε επιτυχώς!'
                                        : 'Password updated successfully!',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() => isUpdating = false);
                            if (context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                          }
                        },
                  child: isUpdating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(_currentLanguage == 'el' ? 'Αποθήκευση' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'CleverScale',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFD97706),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session = supabase.auth.currentSession;
          if (session == null) {
            return AuthScreen(
              currentLanguage: _currentLanguage,
              onLanguageChanged: _changeLanguage,
            );
          }
          return MultiHiveDashboard(
            currentLanguage: _currentLanguage,
            onLanguageChanged: _changeLanguage,
            isWeightGainNotificationEnabled: _isWeightGainNotificationEnabled,
            onWeightGainNotificationToggled: _toggleWeightGainNotification,
            isSwarmingNotificationEnabled: _isSwarmingNotificationEnabled,
            onSwarmingNotificationToggled: _toggleSwarmingNotification,
            telemetryIntervalMinutes: _telemetryIntervalMinutes,
            inspectionTimerMinutes: _inspectionTimerMinutes,
            transportTimerHours: _transportTimerHours,
            onSettingsChanged: (tel, insp, trans) {
              setState(() {
                _telemetryIntervalMinutes = tel;
                _inspectionTimerMinutes = insp;
                _transportTimerHours = trans;
              });
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 1. AUTH SCREEN
// ==========================================
