import 'package:flutter/material.dart';
import '../../layouts/custom_input.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CustomInput(
              label: "Username",
              hint: "Enter your username",
              icon: Image.asset(
                'assets/images/username.png',
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(height: 16),

            CustomInput(
              label: "Email or Phone number",
              hint: "Enter your email or number",
              icon: Image.asset(
                'assets/images/email.png',
                width: 20,
                height: 20,
              ),
            ),
            const SizedBox(height: 16),

            CustomInput(
              label: "Password",
              hint: "Enter password",
              icon: Image.asset(
                'assets/images/pwd.png',
                width: 20,
                height: 20,
              ),
              obscure: true,
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Successfully created account"),
                        duration: Duration(seconds: 2),
                      ),
                  );
                  Future.delayed(const Duration(seconds: 2), () {
                    Navigator.pushReplacementNamed(context, '/login');
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6CB7F5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Create Account"),
              ),
            ),

            const SizedBox(height: 20),
            const Text("or use social account"),
            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: () {},
              icon: Image.asset(
                'assets/images/google.png',
                height: 20,
              ),
              label: const Text("Continue with Google"),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
