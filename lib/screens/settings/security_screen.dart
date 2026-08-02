import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final TextEditingController _currentPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  bool _obscureCurrentPin = true;
  bool _obscureNewPin = true;
  bool _obscureConfirmPin = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security'),
        actions: [
          if (_isLoading)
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PIN Lock Toggle
            Card(
              child: SwitchListTile(
                title: const Text(
                  'Enable PIN Lock',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Require a 4-digit PIN to unlock the app',
                ),
                value: settings.pinLockEnabled,
                onChanged: (value) {
                  if (value) {
                    _showSetPinDialog(context, settings);
                  } else {
                    _disablePin(context, settings);
                  }
                },
                secondary: Icon(
                  settings.pinLockEnabled ? Icons.lock : Icons.lock_open,
                  color: settings.pinLockEnabled ? Colors.green : Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Change PIN Section (only visible when PIN is enabled)
            if (settings.pinLockEnabled) ...[
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Change PIN',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Current PIN
                      TextField(
                        controller: _currentPinController,
                        obscureText: _obscureCurrentPin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          labelText: 'Current PIN',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCurrentPin
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() =>
                              _obscureCurrentPin = !_obscureCurrentPin);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // New PIN
                      TextField(
                        controller: _newPinController,
                        obscureText: _obscureNewPin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          labelText: 'New PIN',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureNewPin
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() =>
                              _obscureNewPin = !_obscureNewPin);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Confirm New PIN
                      TextField(
                        controller: _confirmPinController,
                        obscureText: _obscureConfirmPin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          labelText: 'Confirm New PIN',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPin
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() =>
                              _obscureConfirmPin = !_obscureConfirmPin);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _changePin(context, settings),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: const Text('Change PIN'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Info Card
            Card(
              color: Colors.blueGrey[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blueGrey[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        settings.pinLockEnabled
                            ? 'Your PIN is currently enabled. You can change it above.'
                            : 'Enable PIN lock to secure your app with a 4-digit code.',
                        style: TextStyle(
                          color: Colors.blueGrey[700],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============== SET PIN DIALOG ==============
  void _showSetPinDialog(BuildContext context, SettingsProvider settings) {
    final TextEditingController pinController = TextEditingController();
    final TextEditingController confirmController = TextEditingController();
    bool obscurePin = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Set PIN'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pinController,
                  obscureText: obscurePin,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'Enter 4-digit PIN',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(obscurePin ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscurePin = !obscurePin),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  obscureText: obscureConfirm,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'Confirm PIN',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final pin = pinController.text;
                  final confirm = confirmController.text;

                  if (pin.length != 4) {
                    _showSnackBar('PIN must be exactly 4 digits');
                    return;
                  }
                  if (pin != confirm) {
                    _showSnackBar('PINs do not match');
                    return;
                  }

                  settings.setPinLock(true, pin: pin);
                  Navigator.pop(ctx);
                  _showSnackBar('PIN set successfully!');
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============== CHANGE PIN ==============
  Future<void> _changePin(BuildContext context, SettingsProvider settings) async {
    final currentPin = _currentPinController.text;
    final newPin = _newPinController.text;
    final confirmPin = _confirmPinController.text;

    // Validate current PIN
    if (currentPin.length != 4) {
      _showSnackBar('Please enter your current 4-digit PIN');
      return;
    }

    if (settings.pinCode != currentPin) {
      _showSnackBar('Current PIN is incorrect', isError: true);
      _currentPinController.clear();
      return;
    }

    // Validate new PIN
    if (newPin.length != 4) {
      _showSnackBar('New PIN must be exactly 4 digits');
      return;
    }

    if (newPin != confirmPin) {
      _showSnackBar('New PINs do not match', isError: true);
      _confirmPinController.clear();
      return;
    }

    if (newPin == currentPin) {
      _showSnackBar('New PIN must be different from current PIN', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await settings.setPinLock(true, pin: newPin);
      _currentPinController.clear();
      _newPinController.clear();
      _confirmPinController.clear();
      _showSnackBar('PIN changed successfully!');
    } catch (e) {
      _showSnackBar('Error changing PIN: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ============== DISABLE PIN ==============
  Future<void> _disablePin(BuildContext context, SettingsProvider settings) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disable PIN Lock?'),
        content: const Text('Your PIN will be removed. You can re-enable it anytime.'),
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
            child: const Text('Disable'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await settings.setPinLock(false);
      _showSnackBar('PIN lock disabled');
    }
  }

  // ============== HELPER ==============
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}