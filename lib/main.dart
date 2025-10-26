import 'package:SusTrack/services/nets_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'services/firebase_service.dart';
import 'services/theme_service.dart';
import 'screens/action_logs_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/create_action_screen.dart';
import 'screens/email_verfication_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/phone_sign_in_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/update_action_screen.dart';
import 'screens/map_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final themeService = ThemeService();
  await themeService.loadTheme();

  GetIt.instance.registerLazySingleton(() => FirebaseService());
  GetIt.instance.registerLazySingleton(() => themeService);
  GetIt.instance.registerLazySingleton(() => NETSService());


  runApp(SusTrackApp());
}

class SusTrackApp extends StatelessWidget {
  final FirebaseService fbService = GetIt.instance<FirebaseService>();
  final ThemeService themeService = GetIt.instance<ThemeService>();
  final NETSService netsService = GetIt.instance<NETSService>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: fbService.getAuthUser(),
      builder: (context, authSnapshot) {
        return StreamBuilder<String>(
          stream: themeService.getThemeStream(),
          initialData: themeService.currentThemeName,
          builder: (contextTheme, themeSnapshot) {
            final themeName = themeSnapshot.data ?? 'green';
            final themeData = themeService.themeMap[themeName]!;

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: themeData,
              home: authSnapshot.hasData ? HomeScreen() : LoginScreen(),
              routes: {
                '/login': (context) => LoginScreen(),
                '/sign-up': (context) => SignUpScreen(),
                '/forgot-password': (context) => ForgotPasswordScreen(),
                '/home': (context) => HomeScreen(),
                '/create-action': (context) => CreateActionScreen(),
                '/action-logs': (context) => ActionLogsScreen(),
                '/update-action': (context) => UpdateActionScreen(),
                '/phone-sign-in': (context) => PhoneSignInScreen(),
                '/verify-email': (context) => VerifyEmailScreen(),
                '/change-password': (context) => ChangePasswordScreen(),
                '/notification': (context) => NotificationScreen(),
                '/map': (context) => MapScreen(),
                '/settings': (context) => SettingsScreen(),
              },
            );
          },
        );
      },
    );
  }
}
