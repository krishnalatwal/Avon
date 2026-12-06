import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/aven_primary_button.dart';
import '../../widgets/aven_text_field.dart';

/// Enter the 6-digit code texted to the phone number.
///
/// Opened from the registration screen's Phone flow after the code is
/// sent. On a correct code the user is signed in and the auth gate in
/// main rebuilds to Home, so this screen just pops itself.
class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    required this.fullName,
    FirebaseAuth? auth,
  }) : _auth = auth;

  final String verificationId;
  final String phoneNumber;
  final String fullName;
  final FirebaseAuth? _auth;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _codeController = TextEditingController();
  late final FirebaseAuth _auth = widget._auth ?? FirebaseAuth.instance;

  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _submitError = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: code,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      if (widget.fullName.isNotEmpty) {
        await userCredential.user?.updateDisplayName(widget.fullName);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(
        () => _submitError = e.code == 'invalid-verification-code'
            ? 'That code is wrong. Check the text and try again.'
            : 'Something went wrong. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Check your phone', style: AppTextStyles.title),
              const SizedBox(height: 12),
              Text(
                'We texted a 6-digit code to ${widget.phoneNumber}.',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 32),
              Text('Verification code', style: AppTextStyles.fieldLabel),
              const SizedBox(height: 8),
              AvenTextField(
                controller: _codeController,
                hintText: '123456',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 12),
                Text(_submitError!, style: AppTextStyles.errorText),
              ],
              const SizedBox(height: 24),
              AvenPrimaryButton(
                label: 'Verify',
                onPressed: _onVerify,
                isLoading: _isSubmitting,
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Text(
                    "Didn't get a code? Go back and send it again",
                    style: AppTextStyles.footerLink,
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
