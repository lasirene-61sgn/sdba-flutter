import 'package:flutter/material.dart';
import 'package:flutter_app/screens/auth/login/notifier/login_notifier.dart';
import 'package:flutter_app/services/api/notification_service/notifiction_service.dart';
import 'package:flutter_app/services/local_storage/shared_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'dart:io' show Platform;
import '../../../../config/theme.dart';
import '../../otp_verification_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _mobileController = TextEditingController();
  final _passWordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();
  String? dToken;
  bool _obscurePassword = true;
  bool _validateFields = false;
  bool _agreedToEula = false;

  // Scenario tracker: 'continue', 'otp', or 'none'
  String _activeScenario = 'none';

  @override
  void dispose() {
    _mobileController.dispose();
    _passWordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  // SCENARIO 1: Full Validation (Mobile + Password)
  Future<void> _handleContinue() async {
    setState(() {
      _activeScenario = 'continue';
      _validateFields = true;
    });

    if (!_formKey.currentState!.validate()) return;
    if (Platform.isIOS && !_agreedToEula) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must agree to the Terms of Service and EULA to continue.')),
      );
      return;
    }

    await ref.read(loginProvider.notifier).login({
      "mobile": _mobileController.text.trim(),
      "password": _passWordController.text,
      "fcm_token":dToken ?? ''
    },mobile: _mobileController.text.trim());
  }

  // SCENARIO 2: Mobile Validation Only
  Future<void> _handleFirstTimeUser() async {
    setState(() {
      _activeScenario = 'otp';
      _validateFields = true;
    });

    if (!_formKey.currentState!.validate()) return;
    if (Platform.isIOS && !_agreedToEula) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must agree to the Terms of Service and EULA to register.')),
      );
      return;
    }

    final mobile = _mobileController.text.trim();
    await ref.read(loginProvider.notifier).registerOtpRequest("api/customer/send-otp", {"mobile": mobile},mobile: mobile,isFirstTime: true);

  }

  Future<void> _handleForgetUser() async {
    setState(() {
      _activeScenario = 'otp';
      _validateFields = true;
    });

    if (!_formKey.currentState!.validate()) return;

    final mobile = _mobileController.text.trim();
    await ref.read(loginProvider.notifier).forgotFlowRequest("api/customer/forgot-password-otp",
        {"mobile": mobile},mobile: mobile,isPasswordReset: true);
  }
 @override
  void initState() {
    super.initState();
   dToken =  SharedPreferencesHelper().getString("DToken");
   print("$dToken is the sharedToken");
  }
  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            // Switches to live validation after first button click
            autovalidateMode: _validateFields
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      height: 160,
                      width: 160,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFF8C00), // DarkOrange from logo
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/icon/app_icon.jpeg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('Welcome to', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: AppTheme.textGrey)),
                  const SizedBox(height: 8),
                  const Text('Shree Dakshin Bharat Adtalisi Patti Porwal Jain Sangh\nश्री दक्षिण भारत अडतलिसी पट्टी पोरवाल जैन संघ', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                  const SizedBox(height: 35),
              
                  // Mobile Input
                  const Text('Enter your mobile number', style: TextStyle(fontSize: 16, color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    maxLength: 10,
                    decoration: _buildInputDecoration('Mobile Number', Icons.phone),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter mobile number';
                      if (value.length != 10) return 'Mobile number must be 10 digits';
                      if (!RegExp(r'^[0-9]+$').hasMatch(value)) return 'Please enter valid numbers only';
                      return null;
                    },
                  ),
              
                  const SizedBox(height: 16),
              
                  // Password Input
                  const Text('Enter your Password', style: TextStyle(fontSize: 16, color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passWordController,
                    focusNode: _passwordFocusNode,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) {
                      if (!loginState.isLoading) {
                        _handleContinue();
                      }
                    },
                    decoration: _buildInputDecoration('Password', Icons.password).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppTheme.textGrey),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (value) {
                      // LIVE REACTIVE VALIDATION: Only checks if scenario is 'continue'
                      if (_activeScenario == 'continue') {
                        if (value == null || value.isEmpty) return 'Please enter password';
                        if (value.length < 6) return 'Password must be 6 digits above';
                      }
                      return null;
                    },
                  ),
              
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: loginState.isLoading ? null : _handleForgetUser,
                      child: const Text('Forgot Password?', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                    ),
                  ),
              
                  if (Platform.isIOS) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreedToEula,
                          onChanged: (value) {
                            setState(() {
                              _agreedToEula = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              'I agree to the Terms of Service and EULA. I understand there is no tolerance for objectionable content or abusive users.',
                              style: TextStyle(fontSize: 12, color: AppTheme.textDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 15),
              
                  // Continue Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loginState.isLoading ? null : _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: loginState.isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                          : const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
              
                  const SizedBox(height: 16),
              
                  // First Time User Button
                  TextButton.icon(
                    onPressed: loginState.isLoading ? null : _handleFirstTimeUser,
                    icon: const Icon(Icons.person_add),
                    label: const Text('First Time User? Register with OTP'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primaryBlue),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper to keep code clean
  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppTheme.primaryBlue),
      counterText: '',
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
      ),
    );
  }
}