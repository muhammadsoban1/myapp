import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/features/shared/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import 'package:myapp/firebase_options.dart';
import 'package:myapp/core/constants/app_routes.dart';
import 'package:myapp/core/theme/app_theme.dart';
import 'package:myapp/features/shared/splash/splash_screen.dart';
import 'package:myapp/features/customer/home/home_screen.dart';
import 'package:myapp/features/customer/location/location_picker_screen.dart';
import 'package:myapp/features/shared/presentation/providers/location_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: const CravifyApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
    GoRoute(
        path: AppRoutes.locationPicker,
        builder: (_, __) => const LocationPickerScreen()),
    GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
  ],
);

class CravifyApp extends StatelessWidget {
  const CravifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cravify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
