import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/selectregistration.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/text_field.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  bool isPhone = true;
  bool isPasswordHidden = true;
  static const orange = Color(0xFFE86A2A);

  bool isLoggingIn = false;
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  Future<void> startLogin() async {
    if (isLoggingIn) return;
    final identifier = (isPhone ? phoneController.text : emailController.text)
        .trim();
    if (identifier.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'loginscreen.dart:33',
          content: Text('Enter your email or phone and password.'),
        ),
      );
      return;
    }
    setState(() => isLoggingIn = true);
    try {
      await HumrahApi.instance.login(identifier, passwordController.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'loginscreen.dart:51',
          content: Text(
            error is ApiException
                ? error.message
                : 'Unable to connect. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoggingIn = false);
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Widget buildOption(String title, bool selected, bool phone) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPhone = phone;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? orange : Colors.white,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF4E8),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(10.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 20),
                      Icon(
                        Icons.handshake_outlined,
                        color: Color(0xFFE86A2A),
                        size: 100,
                      ),
                      SizedBox(height: 20),
                      const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Hum',
                              style: TextStyle(color: Colors.black),
                            ),
                            TextSpan(
                              text: 'Rah',
                              style: TextStyle(color: Color(0xFFE86A2A)),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Different people. One shared journey.',
                        style: TextStyle(fontSize: 10, letterSpacing: 2),
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Welcome back',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 44,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Color(0xFFE2DFDA)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      buildOption('Phone number', isPhone, true),
                      buildOption('Email', !isPhone, false),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                SizedBox(height: 8),
                isPhone
                    ? AppTextField(
                        label: 'Phone Number',
                        hint: 'Enter your phone number',
                        controller: phoneController,
                        prefixIcon: Icon(Icons.phone),
                      )
                    : AppTextField(
                        label: 'Email Address',
                        hint: 'Enter your email address',
                        controller: emailController,
                        prefixIcon: Icon(Icons.email),
                      ),

                SizedBox(height: 24),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  controller: passwordController,
                  isPassword: true,
                  prefixIcon: Icon(Icons.password_outlined),
                ),

                SizedBox(height: 24),

                AppButton(
                  title: 'Login',
                  width: double.infinity,
                  height: 48,
                  borderRadius: 8,
                  backgroundColor: AppColors.orange,
                  loadingColor: Colors.black,
                  showShadow: true,
                  isLoading: isLoggingIn,
                  loadingText: 'Logging in...',
                  onPressed: startLogin,
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        color: AppColors.orange,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RegistrationAccountScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Create One!',
                        style: TextStyle(color: AppColors.orange),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
