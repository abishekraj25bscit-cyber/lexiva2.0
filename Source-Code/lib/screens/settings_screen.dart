import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../providers/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _kPushNotifications = 'settings_push_notifications';
  static const _kWeeklyDigest = 'settings_weekly_digest';
  static const _kNotificationSound = 'settings_notification_sound';
  static const _kProfileVisible = 'settings_profile_visible';
  static const _kShareAnalytics = 'settings_share_analytics';
  static const _kCloudSync = 'settings_cloud_sync';
  static const _kCompactMode = 'settings_compact_mode';
  static const _kHaptics = 'settings_haptics';
  static const _kLanguage = 'settings_language';
  static const _kThemeLabel = 'settings_theme_label';

  SharedPreferences? _prefs;
  bool _isLoading = true;

  bool _pushNotifications = true;
  bool _weeklyDigest = false;
  bool _notificationSound = true;
  bool _profileVisible = true;
  bool _shareAnalytics = false;
  bool _cloudSync = true;
  bool _compactMode = false;
  bool _haptics = true;
  String _language = 'English';
  String _themeLabel = 'System';

  static const List<String> _languages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Hindi',
  ];

  static const List<String> _themeOptions = [
    'System',
    'Light',
    'Dark',
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _pushNotifications = prefs.getBool(_kPushNotifications) ?? true;
      _weeklyDigest = prefs.getBool(_kWeeklyDigest) ?? false;
      _notificationSound = prefs.getBool(_kNotificationSound) ?? true;
      _profileVisible = prefs.getBool(_kProfileVisible) ?? true;
      _shareAnalytics = prefs.getBool(_kShareAnalytics) ?? false;
      _cloudSync = prefs.getBool(_kCloudSync) ?? true;
      _compactMode = prefs.getBool(_kCompactMode) ?? false;
      _haptics = prefs.getBool(_kHaptics) ?? true;
      _language = prefs.getString(_kLanguage) ?? 'English';
      _themeLabel = prefs.getString(_kThemeLabel) ?? 'System';
      _isLoading = false;
    });
  }

  Future<void> _setBool(String key, bool value, VoidCallback updateState) async {
    setState(updateState);
    await _prefs?.setBool(key, value);
  }

  Future<void> _setString(
    String key,
    String value,
    VoidCallback updateState,
  ) async {
    setState(updateState);
    await _prefs?.setString(key, value);
  }

  void _showOptionPicker({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                title,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            ...options.map(
              (option) => ListTile(
                title: Text(option),
                trailing: option == current
                    ? Icon(
                        Icons.check_rounded,
                        color: Theme.of(sheetContext).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  onSelected(option);
                  Navigator.of(sheetContext).pop();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _resetPreferences() async {
    await _prefs?.clear();
    await _loadPreferences();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All preferences reset to defaults.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const _SectionHeader('Account'),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            Icons.cloud_sync_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Cloud Sync'),
                          subtitle: const Text('Keep preferences in sync'),
                          value: _cloudSync,
                          onChanged: (v) => _setBool(
                            _kCloudSync,
                            v,
                            () => _cloudSync = v,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: Icon(
                            Icons.language_rounded,
                            color: colors.primary,
                          ),
                          title: const Text('Language'),
                          trailing: Text(
                            _language,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () => _showOptionPicker(
                            title: 'Select Language',
                            options: _languages,
                            current: _language,
                            onSelected: (v) => _setString(
                              _kLanguage,
                              v,
                              () => _language = v,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const _SectionHeader('Privacy'),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            Icons.visibility_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Profile Visibility'),
                          subtitle: const Text('Allow teammates to find you'),
                          value: _profileVisible,
                          onChanged: (v) => _setBool(
                            _kProfileVisible,
                            v,
                            () => _profileVisible = v,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.analytics_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Usage Analytics'),
                          subtitle: const Text('Share anonymous diagnostics'),
                          value: _shareAnalytics,
                          onChanged: (v) => _setBool(
                            _kShareAnalytics,
                            v,
                            () => _shareAnalytics = v,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const _SectionHeader('Notifications'),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            Icons.notifications_active_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Push Notifications'),
                          subtitle: const Text('Alerts and updates'),
                          value: _pushNotifications,
                          onChanged: (v) => _setBool(
                            _kPushNotifications,
                            v,
                            () => _pushNotifications = v,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.volume_up_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Notification Sound'),
                          value: _notificationSound,
                          onChanged: (v) => _setBool(
                            _kNotificationSound,
                            v,
                            () => _notificationSound = v,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.mark_email_read_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Weekly Digest'),
                          subtitle: const Text('Summary every Monday'),
                          value: _weeklyDigest,
                          onChanged: (v) => _setBool(
                            _kWeeklyDigest,
                            v,
                            () => _weeklyDigest = v,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const _SectionHeader('Application Preferences'),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.palette_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Theme'),
                          trailing: Text(
                            _themeLabel,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () => _showOptionPicker(
                            title: 'Choose Theme',
                            options: _themeOptions,
                            current: _themeLabel,
                            onSelected: (v) {
                              _setString(
                                _kThemeLabel,
                                v,
                                () => _themeLabel = v,
                              );
                              ThemeScope.of(context).setThemeLabel(v);
                            },
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.view_compact_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Compact Layout'),
                          subtitle: const Text('Show more content per screen'),
                          value: _compactMode,
                          onChanged: (v) => _setBool(
                            _kCompactMode,
                            v,
                            () => _compactMode = v,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.vibration_rounded,
                            color: colors.primary,
                          ),
                          title: const Text('Haptic Feedback'),
                          value: _haptics,
                          onChanged: (v) => _setBool(
                            _kHaptics,
                            v,
                            () => _haptics = v,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  OutlinedButton.icon(
                    onPressed: _resetPreferences,
                    icon: const Icon(Icons.restore_rounded),
                    label: const Text('Reset Preferences to Default'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
