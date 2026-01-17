import 'package:flutter/material.dart';
import '../presentation/edit_post_screen/edit_post_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/settings_screen/settings_screen.dart';
import '../presentation/facebook_connection_screen/facebook_connection_screen.dart';
import '../presentation/home_screen/home_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String editPost = '/edit-post-screen';
  static const String splash = '/splash-screen';
  static const String settings = '/settings-screen';
  static const String facebookConnection = '/facebook-connection-screen';
  static const String home = '/home-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    editPost: (context) => const EditPostScreen(),
    splash: (context) => const SplashScreen(),
    settings: (context) => const SettingsScreen(),
    facebookConnection: (context) => const FacebookConnectionScreen(),
    home: (context) => const HomeScreen(),
    // TODO: Add your other routes here
  };
}
