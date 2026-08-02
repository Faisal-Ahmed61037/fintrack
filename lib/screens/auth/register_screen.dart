import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../dashboard/dashboard_screen.dart'; // add import

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key}); // add key parameter for lint

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String selectedUserType = 'General';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: CustomAppBar(title: 'Register'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            DropdownButtonFormField<String>(
              initialValue: selectedUserType,
              items: const ['Student', 'General']
                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (value) => setState(() => selectedUserType = value!),
              decoration: const InputDecoration(labelText: 'User Type'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                User user = User(
                  name: nameController.text,
                  email: emailController.text,
                  password: passwordController.text,
                  userType: selectedUserType,
                );
                await auth.register(user);
                if (!context.mounted) return; // ✅ safe check after await
                // Navigate to dashboard and clear back stack
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                      (route) => false,
                );
              },
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}