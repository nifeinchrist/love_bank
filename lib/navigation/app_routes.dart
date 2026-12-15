import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/wallet_screen.dart';
import '../screens/transfer_screen.dart';
import '../screens/savings_screen.dart';
import '../screens/profile_screen.dart';

class AppRoutes {
  static const String login = '/';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String wallet = '/wallet';
  static const String transfer = '/transfer';
  static const String savings = '/savings';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    home: (context) => const HomeScreen(),
    wallet: (context) => const WalletScreen(),
    transfer: (context) => const TransferScreen(),
    savings: (context) => const SavingsScreen(),
    profile: (context) => const ProfileScreen(),
  };
}
