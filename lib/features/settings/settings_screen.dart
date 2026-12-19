import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_client.dart';

class SettingsScreen extends StatefulWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageChanged;
  final bool isWeightGainNotificationEnabled;
  final ValueChanged<bool> onWeightGainNotificationToggled;
  final bool isSwarmingNotificationEnabled;
  final ValueChanged<bool> onSwarmingNotificationToggled;

  final int telemetryIntervalMinutes;
  final int inspectionTimerMinutes;
  final int transportTimerHours;
  final Function(int, int, int) onSettingsChanged;

  const SettingsScreen({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
    required this.isWeightGainNotificationEnabled,
    required this.onWeightGainNotificationToggled,
    required this.isSwarmingNotificationEnabled,
    required this.onSwarmingNotificationToggled,
    required this.telemetryIntervalMinutes,
    required this.inspectionTimerMinutes,
    required this.transportTimerHours,
    required this.onSettingsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _telemetry;
  late int _inspection;
  late int _transport;
  bool _linking = false;

  @override
  void initState() {
    super.initState();
    _telemetry = widget.telemetryIntervalMinutes;
    _inspection = widget.inspectionTimerMinutes;
    _transport = widget.transportTimerHours;
  }

  void _saveSettings() {
    widget.onSettingsChanged(_telemetry, _inspection, _transport);
  }

  String _formatTime(int minutes) {
    if (minutes < 60)
      return '$minutes ${widget.currentLanguage == 'el' ? 'λεπτά' : 'mins'}';
    double hrs = minutes / 60;
    return '${hrs.toStringAsFixed(hrs.truncateToDouble() == hrs ? 0 : 1)} ${widget.currentLanguage == 'el' ? 'ώρες' : 'hrs'}';
  }

  Future<void> _linkGoogle() async {
    try {
      setState(() => _linking = true);
      await supabase.auth.linkIdentity(
        OAuthProvider.google,
        redirectTo: kIsWeb
            ? Uri.base.origin
            : 'io.supabase.beehive://login-callback/',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.currentLanguage == 'el'
                  ? 'Ολοκληρώθηκε η σύνδεση λογαριασμού!'
                  : 'Account linked successfully!',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message, style: const TextStyle(fontSize: 16)),
          ),
        );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to link Google.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEl = widget.currentLanguage == 'el';
    final user = supabase.auth.currentUser;
    final identities = user?.identities ?? [];
    final hasGoogle = identities.any((i) => i.provider == 'google');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEl ? 'Ρυθμίσεις' : 'Settings',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: const Color(0xFFD97706),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExpansionTile(
              initiallyExpanded: false,
              leading: const Icon(Icons.timer, color: Color(0xFFD97706)),
              title: Text(
                isEl
                    ? 'ΧΡΟΝΟΔΙΑΚΟΠΤΕΣ & ΣΥΧΝΟΤΗΤΑ'
                    : 'SYSTEM TIMERS & INTERVALS',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              childrenPadding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.cell_tower,
                          color: Color(0xFFD97706),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEl ? 'Συχνότητα Τηλεμετρίας' : 'Telemetry Interval',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _formatTime(_telemetry),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _telemetry.toDouble(),
                  min: 30,
                  max: 300,
                  divisions: 9,
                  activeColor: const Color(0xFFD97706),
                  onChanged: (val) {
                    setState(() => _telemetry = val.toInt());
                    _saveSettings();
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    isEl
                        ? '* Οι αλλαγές εφαρμόζονται μετά την επόμενη επικοινωνία της ζυγαριάς.'
                        : '* Changes take effect after the scale\'s next scheduled wake-up.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.build_circle,
                          color: Color(0xFFD97706),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEl ? 'Χρονόμετρο Επιθεώρησης' : 'Inspection Timer',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _formatTime(_inspection),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _inspection.toDouble(),
                  min: 15,
                  max: 120,
                  divisions: 7,
                  activeColor: const Color(0xFFD97706),
                  onChanged: (val) {
                    setState(() => _inspection = val.toInt());
                    _saveSettings();
                  },
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_shipping,
                          color: Color(0xFFD97706),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEl ? 'Χρονόμετρο Μεταφοράς' : 'Transport Timer',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$_transport ${isEl ? 'ώρες' : 'hrs'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _transport.toDouble(),
                  min: 6,
                  max: 48,
                  divisions: 7,
                  activeColor: const Color(0xFFD97706),
                  onChanged: (val) {
                    setState(() => _transport = val.toInt());
                    _saveSettings();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExpansionTile(
              initiallyExpanded: false,
              leading: const Icon(
                Icons.app_settings_alt,
                color: Color(0xFFD97706),
              ),
              title: Text(
                isEl ? 'ΛΕΙΤΟΥΡΓΙΕΣ ΕΦΑΡΜΟΓΗΣ' : 'APP FEATURES',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              childrenPadding: const EdgeInsets.all(16),
              children: [
                // 1kg Gain Notification
                Row(
                  children: [
                    Icon(
                      widget.isWeightGainNotificationEnabled
                          ? Icons.trending_up
                          : Icons.trending_up,
                      color: widget.isWeightGainNotificationEnabled
                          ? const Color(0xFF0284C7)
                          : Colors.grey,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEl
                                ? 'Ειδοποίηση Αύξησης 1kg/24h'
                                : '1kg/24h Gain Alert',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            isEl
                                ? 'Λήψη ειδοποίησης σε μεγάλη νεκταροέκκριση'
                                : 'Get notified during heavy nectar flow',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.isWeightGainNotificationEnabled,
                      activeThumbColor: const Color(0xFF0284C7),
                      onChanged: widget.onWeightGainNotificationToggled,
                    ),
                  ],
                ),
                const Divider(height: 24),
                // Swarming Alert Toggle
                Row(
                  children: [
                    Icon(
                      widget.isSwarmingNotificationEnabled
                          ? Icons.flight_takeoff
                          : Icons.flight_takeoff_outlined,
                      color: widget.isSwarmingNotificationEnabled
                          ? const Color(0xFFD97706)
                          : Colors.grey,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEl
                                ? 'Ειδοποίηση Σμηνουργίας (1.2-3.8kg)'
                                : 'Swarming Event Alert (1.2-3.8kg)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            isEl
                                ? 'Ανίχνευση ξαφνικής απώλειας βάρους σμήνους'
                                : 'Detect sudden colony weight loss from swarming',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.isSwarmingNotificationEnabled,
                      activeThumbColor: const Color(0xFFD97706),
                      onChanged: widget.onSwarmingNotificationToggled,
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(
                      Icons.language,
                      color: Color(0xFFD97706),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEl ? 'Γλώσσα Εφαρμογής' : 'Application Language',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: widget.currentLanguage == 'el'
                              ? const Color(0xFFD97706)
                              : Colors.white,
                          foregroundColor: widget.currentLanguage == 'el'
                              ? Colors.white
                              : const Color(0xFF1E293B),
                        ),
                        onPressed: () => widget.onLanguageChanged('el'),
                        child: const Text(
                          '🇬🇷 Ελληνικά',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: widget.currentLanguage == 'en'
                              ? const Color(0xFFD97706)
                              : Colors.white,
                          foregroundColor: widget.currentLanguage == 'en'
                              ? Colors.white
                              : const Color(0xFF1E293B),
                        ),
                        onPressed: () => widget.onLanguageChanged('en'),
                        child: const Text(
                          '🇬🇧 English',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ExpansionTile(
              initiallyExpanded: false,
              leading: const Icon(Icons.person, color: Color(0xFFD97706)),
              title: Text(
                isEl ? 'ΡΥΘΜΙΣΕΙΣ ΛΟΓΑΡΙΑΣΜΟΥ' : 'ACCOUNT SETTINGS',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              childrenPadding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFFD97706),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEl ? 'Πληροφορίες Χρήστη' : 'User Information',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Text(
                  'Email: ${user?.email ?? "N/A"}',
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'User ID: ${user?.id ?? "N/A"}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const Divider(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.g_mobiledata,
                    size: 38,
                    color: Color(0xFFEA4335),
                  ),
                  title: const Text(
                    'Google',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    hasGoogle
                        ? (isEl ? 'Συνδεδεμένο' : 'Connected')
                        : (isEl ? 'Μη συνδεδεμένο' : 'Not Connected'),
                    style: TextStyle(
                      fontSize: 13,
                      color: hasGoogle ? Colors.green : Colors.grey,
                    ),
                  ),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasGoogle
                          ? Colors.grey.shade300
                          : const Color(0xFFD97706),
                      foregroundColor: hasGoogle
                          ? Colors.black54
                          : Colors.white,
                    ),
                    onPressed: (_linking || hasGoogle) ? null : _linkGoogle,
                    child: Text(
                      hasGoogle
                          ? (isEl ? 'Συνδέθηκε' : 'Linked')
                          : (isEl ? 'Σύνδεση' : 'Connect'),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tileColor: Colors.white,
            leading: const Icon(
              Icons.logout,
              color: Colors.redAccent,
              size: 24,
            ),
            title: Text(
              isEl ? 'Αποσύνδεση Λογαριασμού' : 'Log Out',
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              supabase.auth.signOut();
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ==========================================
// 3. DATA MODELS
// ==========================================
