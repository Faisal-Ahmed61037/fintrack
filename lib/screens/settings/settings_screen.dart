import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/settings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../database/database_helper.dart';
import 'profile_screen.dart';
import 'security_screen.dart';
import '../extras/savings_goal_screen.dart';
import '../extras/notifications_screen.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isProcessing = false;

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============== BACKUP DATA ==============
  Future<void> _backupData() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final helper = DatabaseHelper();

      // Check if database exists
      final dbPath = await helper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        _showSnackBar('No data to backup.', isError: true);
        return;
      }

      // Export database
      final XFile? backupFile = await helper.exportDatabase();

      if (backupFile == null) {
        _showSnackBar('Failed to create backup.', isError: true);
        return;
      }

      // Share the backup file
      await Share.shareXFiles(
        [backupFile],
        text: 'FinTrack Database Backup\nCreated on: ${DateTime.now()}',
      );

      _showSnackBar('Backup created and shared successfully!');
    } catch (e) {
      _showSnackBar('Backup failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ============== RESTORE DATA ==============
  Future<void> _restoreData() async {
    if (_isProcessing) return;

    try {
      // Step 1: Pick a file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Select a FinTrack backup file',
        allowedExtensions: ['db'],
        type: FileType.custom,
      );

      if (result == null || result.files.single.path == null) {
        return; // User cancelled
      }

      final String filePath = result.files.single.path!;
      final File selectedFile = File(filePath);

      // Step 2: Check if the selected file is valid
      if (!await selectedFile.exists()) {
        _showSnackBar('Selected file does not exist.', isError: true);
        return;
      }

      // Step 3: Confirm restore
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('⚠️ Restore Data'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This will REPLACE all current data with the data from the backup file.',
              ),
              const SizedBox(height: 12),
              Text(
                'File: ${selectedFile.path.split('\\').last}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'This action cannot be undone!',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() => _isProcessing = true);

      // Step 4: Perform restore
      final helper = DatabaseHelper();
      final success = await helper.importDatabase(selectedFile);

      if (success) {
        // Clear settings to avoid inconsistencies
        final settings = Provider.of<SettingsProvider>(context, listen: false);
        await settings.clearAllData();

        // Logout to refresh all state
        final auth = Provider.of<AuthProvider>(context, listen: false);
        await auth.logout();

        _showSnackBar('Data restored successfully! Please log in again.');

        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
          );
        }
      } else {
        _showSnackBar('Restore failed. The file may be corrupted.', isError: true);
      }
    } catch (e) {
      _showSnackBar('Restore error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ============== CLEAR ALL DATA ==============
  Future<void> _clearAllData() async {
    if (_isProcessing) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Clear All Data'),
        content: const Text(
          'This will delete ALL your data:\n'
              '• Transactions\n'
              '• Budgets\n'
              '• Savings Goals\n'
              '• User Account\n\n'
              'This action cannot be undone!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear Everything'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);

    try {
      final helper = DatabaseHelper();
      await helper.clearAllData();

      final settings = Provider.of<SettingsProvider>(context, listen: false);
      await settings.clearAllData();

      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.logout();

      _showSnackBar('All data cleared. You have been logged out.');

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      _showSnackBar('Error clearing data: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ============== BUILD ==============
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        children: [
          // Profile
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          // Security
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Security'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SecurityScreen()),
            ),
          ),
          const Divider(),

          // Theme
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme'),
            trailing: DropdownButton<ThemeMode>(
              value: settings.themeMode,
              onChanged: (mode) => settings.setThemeMode(mode!),
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text('Light'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text('Dark'),
                ),
              ],
            ),
          ),
          // Currency
          ListTile(
            leading: const Icon(Icons.attach_money),
            title: const Text('Currency'),
            trailing: DropdownButton<Currency>(
              value: settings.currency,
              onChanged: (c) => settings.setCurrency(c!),
              items: Currency.values.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(c.toString().split('.').last),
                );
              }).toList(),
            ),
          ),
          const Divider(),

          // Backup
          ListTile(
            leading: const Icon(Icons.backup, color: Colors.blue),
            title: const Text('Backup Data'),
            subtitle: const Text('Export your data to a .db file'),
            trailing: const Icon(Icons.share),
            onTap: _backupData,
          ),
          // Restore
          ListTile(
            leading: const Icon(Icons.restore, color: Colors.orange),
            title: const Text('Restore Data'),
            subtitle: const Text('Import data from a .db backup file'),
            trailing: const Icon(Icons.folder_open),
            onTap: _restoreData,
          ),
          // Clear All Data
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Clear All Data'),
            subtitle: const Text('Permanently delete all your data'),
            trailing: const Icon(Icons.warning, color: Colors.red),
            onTap: _clearAllData,
          ),
          const Divider(),

          // Savings Goals
          ListTile(
            leading: const Icon(Icons.savings),
            title: const Text('Savings Goals'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavingsGoalScreen()),
            ),
          ),
          // Notifications
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}