import 'package:flutter/material.dart';
import 'package:secure_voting_system/screens/splash/splash_screen.dart';
import 'package:secure_voting_system/screens/login/login_screen.dart';
import 'package:secure_voting_system/screens/register/register_screen.dart';
import 'package:secure_voting_system/screens/home/home_screen.dart';
import 'package:secure_voting_system/screens/voting/voting_screen.dart';
import 'package:secure_voting_system/screens/results/results_screen.dart';
import 'package:secure_voting_system/screens/profile/profile_screen.dart';
import 'package:secure_voting_system/screens/admin/admin_screen.dart';
import 'package:secure_voting_system/screens/extra/extra_screens.dart';
import 'package:secure_voting_system/screens/settings/settings_screen.dart';
import 'package:secure_voting_system/screens/help/help_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String voting = '/voting';
  static const String results = '/results';
  static const String profile = '/profile';
  static const String admin = '/admin';
  static const String settings = '/settings';
  static const String help = '/help';

  // Extra screen routes
  static const String extra01 = '/extra01';
  static const String extra02 = '/extra02';
  static const String extra03 = '/extra03';
  static const String extra04 = '/extra04';
  static const String extra05 = '/extra05';
  static const String extra06 = '/extra06';
  static const String extra07 = '/extra07';
  static const String extra08 = '/extra08';
  static const String extra09 = '/extra09';
  static const String extra10 = '/extra10';
  static const String extra11 = '/extra11';
  static const String extra12 = '/extra12';
  static const String extra13 = '/extra13';
  static const String extra14 = '/extra14';
  static const String extra15 = '/extra15';
  static const String extra16 = '/extra16';
  static const String extra17 = '/extra17';
  static const String extra18 = '/extra18';
  static const String extra19 = '/extra19';
  static const String extra20 = '/extra20';
  static const String extra21 = '/extra21';
  static const String extra22 = '/extra22';
  static const String extra23 = '/extra23';
  static const String extra24 = '/extra24';
  static const String extra25 = '/extra25';
  static const String extra26 = '/extra26';
  static const String extra27 = '/extra27';
  static const String extra28 = '/extra28';
  static const String extra29 = '/extra29';
  static const String extra30 = '/extra30';
  static const String extra31 = '/extra31';
  static const String extra32 = '/extra32';
  static const String extra33 = '/extra33';
  static const String extra34 = '/extra34';
  static const String extra35 = '/extra35';
  static const String extra36 = '/extra36';
  static const String extra37 = '/extra37';
  static const String extra38 = '/extra38';
  static const String extra39 = '/extra39';
  static const String extra40 = '/extra40';
  static const String extra41 = '/extra41';
  static const String extra42 = '/extra42';
  static const String extra43 = '/extra43';
  static const String extra44 = '/extra44';
  static const String extra45 = '/extra45';
  static const String extra46 = '/extra46';
  static const String extra47 = '/extra47';
  static const String extra48 = '/extra48';
  static const String extra49 = '/extra49';
  static const String extra50 = '/extra50';

  static final Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    home: (context) => const HomeScreen(),
    voting: (context) => const VotingScreen(),
    results: (context) => const ResultsScreen(),
    profile: (context) => const ProfileScreen(),
    admin: (context) => const AdminScreen(),
    settings: (context) => const SettingsScreen(),
    help: (context) => const HelpScreen(),
    // Extra screen mappings
    extra01: (context) => const ExtraScreen01(),
    extra02: (context) => const ExtraScreen02(),
    extra03: (context) => const ExtraScreen03(),
    extra04: (context) => const ExtraScreen04(),
    extra05: (context) => const ExtraScreen05(),
    extra06: (context) => const ExtraScreen06(),
    extra07: (context) => const ExtraScreen07(),
    extra08: (context) => const ExtraScreen08(),
    extra09: (context) => const ExtraScreen09(),
    extra10: (context) => const ExtraScreen10(),
    extra11: (context) => const ExtraScreen11(),
    extra12: (context) => const ExtraScreen12(),
    extra13: (context) => const ExtraScreen13(),
    extra14: (context) => const ExtraScreen14(),
    extra15: (context) => const ExtraScreen15(),
    extra16: (context) => const ExtraScreen16(),
    extra17: (context) => const ExtraScreen17(),
    extra18: (context) => const ExtraScreen18(),
    extra19: (context) => const ExtraScreen19(),
    extra20: (context) => const ExtraScreen20(),
    extra21: (context) => const ExtraScreen21(),
    extra22: (context) => const ExtraScreen22(),
    extra23: (context) => const ExtraScreen23(),
    extra24: (context) => const ExtraScreen24(),
    extra25: (context) => const ExtraScreen25(),
    extra26: (context) => const ExtraScreen26(),
    extra27: (context) => const ExtraScreen27(),
    extra28: (context) => const ExtraScreen28(),
    extra29: (context) => const ExtraScreen29(),
    extra30: (context) => const ExtraScreen30(),
    extra31: (context) => const ExtraScreen31(),
    extra32: (context) => const ExtraScreen32(),
    extra33: (context) => const ExtraScreen33(),
    extra34: (context) => const ExtraScreen34(),
    extra35: (context) => const ExtraScreen35(),
    extra36: (context) => const ExtraScreen36(),
    extra37: (context) => const ExtraScreen37(),
    extra38: (context) => const ExtraScreen38(),
    extra39: (context) => const ExtraScreen39(),
    extra40: (context) => const ExtraScreen40(),
    extra41: (context) => const ExtraScreen41(),
    extra42: (context) => const ExtraScreen42(),
    extra43: (context) => const ExtraScreen43(),
    extra44: (context) => const ExtraScreen44(),
    extra45: (context) => const ExtraScreen45(),
    extra46: (context) => const ExtraScreen46(),
    extra47: (context) => const ExtraScreen47(),
    extra48: (context) => const ExtraScreen48(),
    extra49: (context) => const ExtraScreen49(),
    extra50: (context) => const ExtraScreen50(),
  };
}
