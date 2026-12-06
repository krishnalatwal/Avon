import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/aven_primary_button.dart';
import '../../widgets/aven_text_field.dart';

/// Sign in with email + password.
///
/// On success the auth gate in main rebuilds to Home, so this screen
/// just pops itself. "Forgot password?" sends a reset email to the
/// address typed above.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, FirebaseAuth? auth}) : _auth = auth;

  final FirebaseAuth? _auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final FirebaseAuth _auth = widget._auth ?? FirebaseAuth.instance;

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _submitError;
  String? _resetMessage;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    if (!_emailPattern.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
      _resetMessage = null;
    });
    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      // Signed in — the auth gate rebuilds to Home underneath, so
      // leaving this screen is all that's left to do.
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _submitError = _loginErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _onForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !_emailPattern.hasMatch(email)) {
      setState(
        () => _submitError =
            'Enter your email above first, then tap Forgot password.',
      );
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        _resetMessage = 'Reset link sent to $email. Check your inbox.';
        _submitError = null;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _submitError = _loginErrorMessage(e));
    }
  }

  String _loginErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password. Try again.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text('a', style: AppTextStyles.monogram),
                    ),
                    const SizedBox(width: 9),
                    Text('Avon', style: AppTextStyles.wordmark),
                  ],
                ),
                const SizedBox(height: 40),
                Text('Welcome back', style: AppTextStyles.title),
                const SizedBox(height: 12),
                Text(
                  'Log in to your account to continue.',
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: 32),
                Text('Email address', style: AppTextStyles.fieldLabel),
                const SizedBox(height: 8),
                AvenTextField(
                  controller: _emailController,
                  hintText: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 20),
                Text('Password', style: AppTextStyles.fieldLabel),
                const SizedBox(height: 8),
                AvenTextField(
                  controller: _passwordController,
                  hintText: 'Your password',
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  validator: _validatePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _onForgotPassword,
                    child: Text(
                      'Forgot password?',
                      style: AppTextStyles.footerLink,
                    ),
                  ),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 12),
                  Text(_submitError!, style: AppTextStyles.errorText),
                ],
                if (_resetMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _resetMessage!,
                    style: AppTextStyles.fieldGuidance.copyWith(
                      color: AppColors.strengthGood,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                AvenPrimaryButton(
                  label: 'Log in',
                  onPressed: _onLogin,
                  isLoading: _isSubmitting,
                ),
                const SizedBox(height: 24),
                Center(
                  child: Wrap(
                    spacing: 5,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: AppTextStyles.footer,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Create one',
                          style: AppTextStyles.footerLink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
