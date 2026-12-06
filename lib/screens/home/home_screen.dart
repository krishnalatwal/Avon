import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/aven_primary_button.dart';

/// Home after signing in: who you are, whether your email is verified,
/// and a real sign-out.
///
/// The auth gate in main shows this only while a user is signed in, so
/// signing out returns to Registration on its own — no navigation here.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.email,
    this.displayName,
    this.emailVerified = false,
    this.auth,
  });

  final String email;
  final String? displayName;
  final bool emailVerified;
  final FirebaseAuth? auth;

  @override
  Widget build(BuildContext context) {
    final firebaseAuth = auth ?? FirebaseAuth.instance;
    final name = (displayName ?? '').trim();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 44, 24, 28),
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
              Text(
                name.isEmpty ? "You're in!" : 'Welcome, $name!',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 12),
              Text(email, style: AppTextStyles.subtitle),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      emailVerified
                          ? Icons.verified_outlined
                          : Icons.mail_outlined,
                      size: 20,
                      color: emailVerified
                          ? AppColors.strengthGood
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            emailVerified
                                ? 'Email verified'
                                : 'Email not verified',
                            style: AppTextStyles.fieldLabel,
                          ),
                          if (!emailVerified)
                            Text(
                              'Check your inbox for the verification link.',
                              style: AppTextStyles.fieldGuidance,
                            ),
                        ],
                      ),
                    ),
                    if (!emailVerified)
                      GestureDetector(
                        onTap: () async {
                          await firebaseAuth.currentUser
                              ?.sendEmailVerification();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Verification email sent.'),
                              ),
                            );
                          }
                        },
                        child: Text(
                          'Resend',
                          style: AppTextStyles.footerLink,
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              AvenPrimaryButton(
                label: 'Log out',
                onPressed: () async {
                  await firebaseAuth.signOut();
                  // The auth gate rebuilds to Registration on its own.
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
