import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secondapp/provider/registration_provider.dart';
import "package:secondapp/dialog_helper.dart";

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();

  Future<void> _handleRegister() async {
    final registrationProvider = Provider.of<RegistrationProvider>(
      context,
      listen: false,
    );

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      await showAppDialog(
        context: context,
        title: "Registration Failed",
        message: "All fields are required.",
      );
      return;
    }

    await registrationProvider.register(
      name: name,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );

    if (registrationProvider.success) {
      await showAppDialog(
        context: context,
        title: "Success",
        message: "Registered successfully",
      );
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      nameController.clear();

      Navigator.pop(context);
    } else if (registrationProvider.error != null) {
      await showAppDialog(
        context: context,
        title: "Registration Failed",
        message: "Passwords do not match. Please try again.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final registrationProvider = Provider.of<RegistrationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        backgroundColor: Colors.deepOrangeAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Center(
              child: Image.asset(
                'assets/images/Media.jpg',
                height: 150,
                width: 150,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Confirm Password"),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: registrationProvider.isLoading
                    ? null
                    : _handleRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                ),
                child: registrationProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Sign up",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
