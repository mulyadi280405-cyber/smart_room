import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);

  Future<bool> getDarkMode() async {
    return await _prefs.getBool('dark_mode') ?? false;
  }

  Future<void> setDefaultSetPoint(double value) =>
      _prefs.setDouble('default_set_point', value);

  Future<double> getDefaultSetPoint() async {
    return await _prefs.getDouble('default_set_point') ?? 26.0;
  }

  Future<void> setAutomationEnabled(bool value) =>
      _prefs.setBool('automation_enabled', value);

  Future<bool> getAutomationEnabled() async {
    return await _prefs.getBool('automation_enabled') ?? true;
  }

  Future<void> resetAutomationPrefs() async {
    await _prefs.remove('default_set_point');
    await _prefs.remove('automation_enabled');
  }
}
