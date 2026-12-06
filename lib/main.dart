import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home/home_screen.dart';
import 'screens/registration/registration_screen.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AvonApp());
}

class AvonApp extends StatelessWidget {
  const AvonApp({super.key, this.firebaseAuth});

  final FirebaseAuth? firebaseAuth;

  @override
  Widget build(BuildContext context) {
    final auth = firebaseAuth ?? FirebaseAuth.instance;
    return MaterialApp(
      title: 'Avon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      // Auth gate: signed-in users go straight to Home; everyone else
      // gets the registration flow. Signing in or out anywhere in the
      // app rebuilds this automatically — no manual navigation needed.
      home: StreamBuilder<User?>(
        stream: auth.authStateChanges(),
        initialData: auth.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user != null) {
            return HomeScreen(
              email: user.email ?? '',
              displayName: user.displayName,
              emailVerified: user.emailVerified,
              auth: auth,
            );
          }
          return RegistrationScreen(auth: firebaseAuth);
        },
      ),
    );
  }
}
