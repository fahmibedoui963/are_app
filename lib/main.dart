import 'package:are_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/role_selection_screen.dart';
import 'package:firebase_core/firebase_core.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase FIRST
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await AuthService().createAdminAccount('admin@are.tn', 'ARE2025');

  runApp(const AREApp());
}

class AREApp extends StatelessWidget {
  const AREApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ARE — Robotics Competition',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,

      home: const RoleSelectionScreen(), 
    );
  }
}
