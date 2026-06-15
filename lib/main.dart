import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';
import 'package:mila_celebrations/services/api_service.dart';
import 'package:mila_celebrations/services/notification_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ApiService.init();
  await NotificationService.init();
  runApp(const MilaCelebrationsApp());
}

class MilaCelebrationsApp extends StatelessWidget {
  const MilaCelebrationsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mila Celebrations',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.background,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        scaffoldBackgroundColor: AppColors.background,
      ),
      onGenerateRoute: AppRoutes.generateRoute,
      initialRoute: ApiService.isLoggedIn ? AppRoutes.home : AppRoutes.splash,
    );
  }
}
