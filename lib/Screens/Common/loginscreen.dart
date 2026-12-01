import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/forgot_password_screen.dart';
import 'package:fyp/Screens/Common/mode_loading_screen.dart';
import 'package:fyp/Screens/Common/registrationscreen.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/text_field.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/auth_service.dart';
import 'package:fyp/Screens/Rider/riderhome.dart';
import 'package:fyp/Screens/Driver/driverhome.dart';
import 'package:fyp/Screens/Common/choosemode.dart';

import 'package:fyp/services/mode_service.dart';
import 'package:fyp/services/protected_api_service.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  bool isPhone = true;
  static const orange = Color(0xFFE86A2A);

  bool isLoggingIn = false;
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  // Backend se communication ke liye
  final api = ApiService();
  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final modeService = ModeService(protectedApi: protectedApi);
  // JWT token manage karne ke liye
  final session = SessionService();
  // Email ka basic format check karne ke liye
  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  // Phone number ka basic format check karne ke liye
  bool isValidPhone(String phone) {
    // Phone number se spaces aur dashes remove karo
    final cleanPhone = phone.replaceAll(RegExp(r'[\s-]'), '');

    // Pakistani mobile number ke formats check karo
    return RegExp(r'^(03[0-9]{9}|\+923[0-9]{9}|923[0-9]{9})$')
        .hasMatch(cleanPhone);
  }

  Future<void> openHomeScreen() async {
    // Backend se saved mode retrieve karo
    final mode = await modeService.getMode();

    if (!mounted) return;

    Widget nextScreen;

    if (mode == 'Driver') {
      nextScreen = const DriverHomeScreen();
    } else if (mode == 'Rider') {
      nextScreen = const RiderHomeScreen();
    } else {
      // User ne abhi mode select nahi kiya
      nextScreen = const ChooseModeScreen();
    }

    // Login screen navigation history se remove karo
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => nextScreen),
      (route) => false,
    );
  }

  // Login functionality ke liye
  late final auth = AuthService(api: api, session: session);
  Future<void> startLogin() async {
    // Duplicate login requests prevent karo
    if (isLoggingIn) return;

    final identifier = isPhone
        ? phoneController.text.trim()
        : emailController.text.trim();

    final password = passwordController.text;

    // Empty fields validation
    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields.')));

      return;
    }

    // Phone number validation
    if (isPhone && !isValidPhone(identifier)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number.')),
      );

      return;
    }

    // Email validation
    if (!isPhone && !isValidEmail(identifier)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoggingIn = true;
    });

    String? error;

    try {
      // Backend par actual login request
      error = await auth.login(identifier, password);
    } catch (_) {
      error = 'Unable to complete login. Please try again.';
    }

    if (!mounted) return;

    // Login unsuccessful ho to error display karo
    if (error != null) {
      setState(() {
        isLoggingIn = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // Successful login ke baad password clear karo
    passwordController.clear();

    // Saved mode ModeLoadingScreen retrieve karegi
    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(builder: (_) => const ModeLoadingScreen()),

      (route) => false,
    );
  }

  @override
  void dispose() {
    // Screen band ho to fields aur HTTP client ke resources release karo.
    passwordController.dispose();
    emailController.dispose();
    phoneController.dispose();
    api.close();
    super.dispose();
  }

  Widget buildOption(String title, bool selected, bool phone) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          // Login request chal rahi ho to method change na karo
          if (isLoggingIn) return;

          // Agar same option selected hai to kuch na karo
          if (isPhone == phone) return;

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
                  color: AppColors.cream,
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
                    onPressed: () {
                      // Login request chal rahi ho to screen open na karo
                      if (isLoggingIn) return;

                      // Keyboard band karo
                      FocusScope.of(context).unfocus();

                      // Purana entered password clear karo
                      passwordController.clear();

                      // Forgot Password screen open karo
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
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
                        if (isLoggingIn) return;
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
