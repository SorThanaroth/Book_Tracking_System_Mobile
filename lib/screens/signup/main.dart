import 'package:flutter/material.dart';
import '../../layouts/custom_input.dart';
import '../../layouts/custom_dropdown.dart';
import '../../services/api_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  Department _selectedDepartment = Department.others;
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        debugPrint('Starting sign up process...');

        final response = await _apiService.signUp(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          password: _passwordController.text,
          department: _selectedDepartment,
        );

        debugPrint('Sign up successfully!');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Welcome ${_firstNameController.text}! Account created successfully!",
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          await Future.delayed(const Duration(milliseconds: 1500));

          if (mounted) {
            if (_apiService.getAuthToken() != null) {
              debugPrint('🎯 Navigating to dashboard with token');
              Navigator.pushReplacementNamed(context, '/dashboard');
            } else {
              debugPrint('🎯 No token, navigating to login');
              Navigator.pushReplacementNamed(context, '/login');

              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please login with your new account'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                }
              });
            }
          }
        }
      } catch (e) {
        debugPrint('❌ Sign up error: $e');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(e.toString().replaceAll('Exception: ', '')),
                  ),
                ],
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _handleSignUp,
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Join our library community',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 32),

              CustomInput(
                label: "First Name",
                hint: "Enter your first name",
                icon: const Icon(Icons.person_outline, color: Colors.grey),
                controller: _firstNameController,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your first name';
                  }
                  if (value.length < 2) {
                    return 'First name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomInput(
                label: "Last Name",
                hint: "Enter your last name",
                icon: const Icon(Icons.person_outline, color: Colors.grey),
                controller: _lastNameController,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your last name';
                  }
                  if (value.length < 2) {
                    return 'Last name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomInput(
                label: "Email",
                hint: "your.email@example.com",
                icon: const Icon(Icons.email_outlined, color: Colors.grey),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  final emailRegex = RegExp(
                    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                  );
                  if (!emailRegex.hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone Number
              CustomInput(
                label: "Phone Number",
                hint: "+1234567890",
                icon: const Icon(Icons.phone_outlined, size: 20, color: Colors.grey),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (value.length < 8) {
                    return 'Phone number must be at least 8 digits';
                  }
                  if (value.length > 20) {
                    return 'Phone number too long (max 20 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomDropdown(
                label: "Department",
                value: _selectedDepartment.name.toUpperCase(),
                icon: const Icon(Icons.business_outlined, size: 20, color: Colors.grey),
                enabled: !_isLoading,
                items: Department.values.map((dept) {
                  return DropdownMenuItem<String>(
                    value: dept.name.toUpperCase(),
                    child: Text(dept.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedDepartment = Department.values.firstWhere(
                            (dept) => dept.name.toUpperCase() == value,
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              CustomInput(
                label: "Password",
                hint: "Minimum 8 characters",
                icon: const Icon(Icons.lock_outline, size: 20, color: Colors.grey),
                controller: _passwordController,
                obscure: true,
                enabled: !_isLoading,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                '• Minimum 8 characters required',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6CB7F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Already have account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Color(0xFF6CB7F5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              const Center(
                child: Text(
                  "or use social account",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _isLoading
                    ? null
                    : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Google sign-in coming soon!'),
                    ),
                  );
                },
                icon: Image.asset(
                  'assets/images/google.png',
                  width: 24,
                  height: 24,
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
      ),
    );
  }
}