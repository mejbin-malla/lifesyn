import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../providers/app_state.dart';
import '../services/notification_service.dart';
import '../navigation/app_routes.dart';

class SettingsScreen extends StatefulWidget {
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  bool weatherReminders = true;
  int dailyGoalMinutes = 480; // 8 hours
  String selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final appState = Provider.of<AppState>(context, listen: false);

    setState(() {
      notificationsEnabled =
          prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
      darkModeEnabled = appState.isDarkMode;
      weatherReminders = prefs.getBool('weather_reminders') ?? true;
      dailyGoalMinutes = prefs.getInt('daily_goal_minutes') ?? 480;
      selectedLanguage =
          prefs.getString(AppConstants.prefLanguage) ?? 'English';
    });
  }

  Future<void> _saveNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotificationsEnabled, value);
  }

  Future<void> _saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefThemeMode, value);
    Provider.of<AppState>(context, listen: false).setDarkMode(value);
  }

  Future<void> _saveWeatherReminders(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('weather_reminders', value);
  }

  Future<void> _saveDailyGoal(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_goal_minutes', value);
  }

  Future<void> _saveLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefLanguage, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text('Settings & Preferences'),
        backgroundColor: Color(0xFF1976D2),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            children: [
              // NOTIFICATIONS SECTION
              _buildSectionHeader('Notifications'),
              _buildCard(
                children: [
                  SwitchListTile(
                    title: Text('Enable Notifications'),
                    subtitle: Text('Get alerts for upcoming tasks'),
                    value: notificationsEnabled,
                    onChanged: (value) {
                      setState(() => notificationsEnabled = value);
                      _saveNotificationsEnabled(value);
                      _showSnackBar(
                          'Notifications ${value ? 'enabled' : 'disabled'}');
                    },
                  ),
                  Divider(),
                  SwitchListTile(
                    title: Text('Weather Reminders'),
                    subtitle: Text('Adjust plans based on weather'),
                    value: weatherReminders,
                    onChanged: notificationsEnabled
                        ? (value) {
                            setState(() => weatherReminders = value);
                            _saveWeatherReminders(value);
                            _showSnackBar(
                                'Weather reminders ${value ? 'enabled' : 'disabled'}');
                          }
                        : null,
                  ),
                  Divider(),
                  SwitchListTile(
                    title: Text('Dark Mode'),
                    subtitle: Text('Enable dark theme'),
                    value: darkModeEnabled,
                    onChanged: (value) {
                      setState(() => darkModeEnabled = value);
                      _saveDarkMode(value);
                      _showSnackBar(
                          'Dark mode ${value ? 'enabled' : 'disabled'}');
                    },
                  ),
                  Divider(),
                  ListTile(
                    title: Text('Daily Goal'),
                    subtitle: Text('$dailyGoalMinutes minutes of work'),
                    trailing: PopupMenuButton(
                      onSelected: (value) {
                        setState(() => dailyGoalMinutes = value);
                        _saveDailyGoal(value);
                        _showSnackBar('Daily goal set to $value minutes');
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(value: 240, child: Text('4 hours')),
                        PopupMenuItem(value: 360, child: Text('6 hours')),
                        PopupMenuItem(value: 480, child: Text('8 hours')),
                        PopupMenuItem(value: 600, child: Text('10 hours')),
                      ],
                    ),
                  ),
                ],
              ), // buttons for testing notifications
              if (notificationsEnabled) ...[
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    NotificationService().showNotification(
                      0,
                      'Test Notification',
                      'This is an immediate test alert',
                      payload: AppRoutes.tasks,
                    );
                  },
                  child: Text('Send Test Notification Now'),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    final when = DateTime.now().add(Duration(seconds: 10));
                    NotificationService().scheduleNotification(
                      1,
                      'Scheduled Reminder',
                      '10 seconds have passed',
                      when,
                      payload: AppRoutes.tasks,
                    );
                    _showSnackBar('Scheduled notification in 10 seconds');
                  },
                  child: Text('Schedule Test Notification (10s)'),
                ),
              ],
              SizedBox(height: 24),

              // DISPLAY SECTION
              _buildSectionHeader('Display & Appearance'),
              _buildCard(
                children: [
                  ListTile(
                    leading: Icon(Icons.brightness_6),
                    title: Text('Dark Mode'),
                    subtitle: Text(darkModeEnabled
                        ? 'Dark theme is enabled'
                        : 'Light theme is enabled'),
                    trailing: Switch(
                      value: darkModeEnabled,
                      onChanged: (value) {
                        setState(() => darkModeEnabled = value);
                        _saveDarkMode(value);
                        _showSnackBar(
                            'Dark mode ${value ? 'enabled' : 'disabled'}');
                      },
                    ),
                  ),
                  Divider(),
                  ListTile(
                    title: Text('Language'),
                    subtitle: Text(selectedLanguage),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showLanguageDialog(),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // SMART PLANNER SECTION
              _buildSectionHeader('Smart Planner'),
              _buildCard(
                children: [
                  SwitchListTile(
                    title: Text('Auto-Reschedule'),
                    subtitle: Text('Automatically adjust task deadlines'),
                    value: true,
                    onChanged: (value) {
                      _showSnackBar(
                          'Auto-reschedule ${value ? 'enabled' : 'disabled'}');
                    },
                  ),
                  Divider(),
                  SwitchListTile(
                    title: Text('AI Suggestions'),
                    subtitle: Text('Get smart task scheduling recommendations'),
                    value: true,
                    onChanged: (value) {
                      _showSnackBar(
                          'AI suggestions ${value ? 'enabled' : 'disabled'}');
                    },
                  ),
                  Divider(),
                  ListTile(
                    title: Text('Exam Periods'),
                    subtitle: Text('Manage exam schedules'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showExamDialog(),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // DATA & PRIVACY SECTION
              _buildSectionHeader('Data & Privacy'),
              _buildCard(
                children: [
                  ListTile(
                    title: Text('Export Data'),
                    subtitle: Text('Download your tasks and profile'),
                    trailing: Icon(Icons.download, color: Color(0xFF1976D2)),
                    onTap: () {
                      _showSnackBar('Data export initiated');
                    },
                  ),
                  Divider(),
                  ListTile(
                    title: Text('Privacy Policy'),
                    subtitle: Text('View our privacy policy'),
                    trailing: Icon(Icons.open_in_new, size: 20),
                    onTap: () {
                      _showSnackBar('Opening privacy policy...');
                    },
                  ),
                ],
              ),

              SizedBox(height: 24),

              // APP VERSION
              Center(
                child: Text(
                  'LifeSync v1.0.0',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: children.map((child) => child).toList(),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Spanish', 'French', 'German', 'Mandarin']
              .map((lang) => ListTile(
                    title: Text(lang),
                    trailing: selectedLanguage == lang
                        ? Icon(Icons.check, color: Color(0xFF1976D2))
                        : null,
                    onTap: () {
                      setState(() => selectedLanguage = lang);
                      Navigator.pop(context);
                      _showSnackBar('Language changed to $lang');
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showExamDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Exam Periods'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Manage your exam schedules to get smart task prioritization'),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _showSnackBar('Add exam period feature coming soon!');
              },
              icon: Icon(Icons.add),
              label: Text('Add Exam Period'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF1976D2),
                minimumSize: Size(double.infinity, 45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
