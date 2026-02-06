import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/auth_header.dart';
import '../widgets/custom_text_field.dart';
import '../controllers/auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  String _name = '';
  String _email = '';
  String _password = '';
  bool _isPasswordVisible = false;

  bool get _isNameValid => _name.isNotEmpty;
  bool get _isEmailValid => _email.contains('@') && _email.contains('.');
  bool get _isPasswordValid => _password.length >= 8;
  bool get _isFormValid => _isNameValid && _isEmailValid && _isPasswordValid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(title: 'Sign Up'),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    label: 'Full Name',
                    hint: 'Name',
                    onChanged: (value) {
                      setState(() {
                        _name = value;
                      });
                    },
                    errorText: (_name.isNotEmpty && !_isNameValid)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    label: 'Email',
                    hint: 'name@example.com',
                    onChanged: (value) {
                      setState(() {
                        _email = value;
                      });
                    },
                    errorText: (_email.isNotEmpty && !_isEmailValid)
                        ? 'Invalid email address'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    label: 'Password',
                    hint: 'min. 8 characters',
                    obscureText: !_isPasswordVisible,
                    onChanged: (value) {
                      setState(() {
                        _password = value;
                      });
                    },
                    errorText: (_password.isNotEmpty && !_isPasswordValid)
                        ? 'Minimum 8 characters required'
                        : null,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  Obx(
                    () => FilledButton(
                      onPressed:
                          _isFormValid &&
                              !AuthController.instance.isLoading.value
                          ? () {
                              AuthController.instance.register(
                                _email.trim(),
                                _password.trim(),
                                _name.trim(),
                              );
                            }
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        disabledBackgroundColor: Colors.deepPurple.shade100,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: AuthController.instance.isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('SIGN UP'),
                    ),
                  ),
                  const SizedBox(height: 48),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Have an account already? ",
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: () {
                          // Navigate back to Login
                          Get.back();
                        },
                        child: const Text(
                          'Log in',
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
