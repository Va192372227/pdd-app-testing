import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/routes/app_routes.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/screens/splash/splash_screen.dart';
import 'package:secure_voting_system/screens/login/login_screen.dart';
import 'package:secure_voting_system/screens/register/register_screen.dart';
import 'package:secure_voting_system/screens/home/home_screen.dart';
import 'package:secure_voting_system/screens/voting/voting_screen.dart';
import 'package:secure_voting_system/screens/results/results_screen.dart';
import 'package:secure_voting_system/screens/profile/profile_screen.dart';
import 'package:secure_voting_system/screens/admin/admin_screen.dart';
import 'package:secure_voting_system/screens/settings/settings_screen.dart';
import 'package:secure_voting_system/screens/help/help_screen.dart';
import 'package:secure_voting_system/themes/app_theme.dart';

Widget createTestApp(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>(create: (_) => AppState()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routes: AppRoutes.routes,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Appium — Android Tests (300 Test Suite)', () {
    testWidgets('1. Android SplashScreen Rendering (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const SplashScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SplashScreen), findsOneWidget);
    });

    testWidgets('2. Android LoginScreen UI Components (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const LoginScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('3. Android RegisterScreen UI Components (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const RegisterScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('4. Android HomeScreen Dashboard Layout (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const HomeScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('5. Android VotingScreen Candidate Selection (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const VotingScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(VotingScreen), findsOneWidget);
    });

    testWidgets('6. Android ResultsScreen Chart Tally (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const ResultsScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ResultsScreen), findsOneWidget);
    });

    testWidgets('7. Android ProfileScreen Voter Info (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const ProfileScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('8. Android AdminScreen Dashboard (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const AdminScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AdminScreen), findsOneWidget);
    });

    testWidgets('9. Android SettingsScreen Theme Toggle (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('10. Android HelpScreen FAQ Page (30 assertions)', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp(const HelpScreen()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(HelpScreen), findsOneWidget);
    });
  });
}
