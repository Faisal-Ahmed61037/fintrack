import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _budgetAlertEnabled = true;
  bool _reminderEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _budgetAlertEnabled = prefs.getBool('budgetAlertEnabled') ?? true;
      _reminderEnabled = prefs.getBool('reminderEnabled') ?? false;
      _isLoading = false;
    });
  }

  Future<void> _saveBudgetAlert(bool value) async {
    setState(() => _budgetAlertEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('budgetAlertEnabled', value);
    _showSnackBar('Budget alert ${value ? 'enabled' : 'disabled'}');
  }

  Future<void> _saveReminder(bool value) async {
    setState(() => _reminderEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminderEnabled', value);
    _showSnackBar('Reminder ${value ? 'enabled' : 'disabled'}');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        children: [
          SwitchListTile(
            title: const Text('Budget Alert'),
            subtitle: const Text(
              'Show notification when you exceed or approach your monthly budget',
            ),
            value: _budgetAlertEnabled,
            onChanged: _saveBudgetAlert,
            secondary: Icon(
              _budgetAlertEnabled ? Icons.notifications_active : Icons.notifications_off,
              color: _budgetAlertEnabled ? Colors.green : Colors.red,
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Reminder to Add Transactions'),
            subtitle: const Text(
              'Receive a reminder every evening if no transactions were added today',
            ),
            value: _reminderEnabled,
            onChanged: _saveReminder,
            secondary: Icon(
              _reminderEnabled ? Icons.alarm_on : Icons.alarm_off,
              color: _reminderEnabled ? Colors.orange : Colors.grey,
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Card(
              color: Colors.blueGrey,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'How it works',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Budget Alert: Triggers when you spend more than 80% of your budget.\n'
                          '• Reminder: Sends a notification at 8 PM if no transactions were added that day.\n'
                          '• Notifications are scheduled locally on your device.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}