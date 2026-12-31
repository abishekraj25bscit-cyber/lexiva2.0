import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/theme_controller.dart';
import 'routes/app_routes.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/upload_screen.dart';
import 'theme/app_theme.dart';

class LexivaApp extends StatefulWidget {
  const LexivaApp({super.key});

  @override
  State<LexivaApp> createState() => _LexivaAppState();
}

class _LexivaAppState extends State<LexivaApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();
    _themeController.load();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeController.themeMode,
            initialRoute: AppRoutes.splash,
            routes: {
              AppRoutes.splash: (context) => const SplashScreen(),
              AppRoutes.onboarding: (context) => const OnboardingScreen(),
              AppRoutes.login: (context) => const LoginScreen(),
              AppRoutes.register: (context) => const RegisterScreen(),
              AppRoutes.home: (context) => const MainShell(),
              AppRoutes.search: (context) => const SearchScreen(),
              AppRoutes.settings: (context) => const SettingsScreen(),
              AppRoutes.upload: (context) => const UploadScreen(),
            },
          );
        },
      ),
    );
  }
}
