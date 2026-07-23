import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/main.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/screens/voting/voting_screen.dart';
import 'package:secure_voting_system/screens/results/results_screen.dart';
import 'package:secure_voting_system/screens/admin/admin_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Compile Master Report & Deploy - Full Integration Suite', () {
    testWidgets('1. Master Application Startup Smoke Test', (WidgetTester tester) async {
      await tester.pumpWidget(const SecureVotingApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('2. End-to-End Voter Flow Simulation', (WidgetTester tester) async {
      final appState = AppState();

      // Login voter
      await appState.login('VOTER777', 'password123');
      await Future.delayed(const Duration(milliseconds: 100));
      
      expect(appState.isAuthenticated, isTrue);
      expect(appState.voterId, equals('VOTER777'));
      expect(appState.hasVoted, isFalse);

      // Render Voting Screen
      await tester.pumpWidget(
        MultiProvider(
          providers: [ChangeNotifierProvider<AppState>.value(value: appState)],
          child: const MaterialApp(home: VotingScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(VotingScreen), findsOneWidget);

      // Cast vote for candidate cand_1
      await appState.castVote('cand_1');
      await Future.delayed(const Duration(milliseconds: 100));
      expect(appState.hasVoted, isTrue);

      // Render Results Screen
      await tester.pumpWidget(
        MultiProvider(
          providers: [ChangeNotifierProvider<AppState>.value(value: appState)],
          child: const MaterialApp(home: ResultsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResultsScreen), findsOneWidget);

      // Logout
      await appState.logout();
      await Future.delayed(const Duration(milliseconds: 100));
      expect(appState.isAuthenticated, isFalse);
    });

    testWidgets('3. End-to-End Admin Management Simulation', (WidgetTester tester) async {
      final appState = AppState();

      // Login admin
      await appState.login('ADMIN100', 'password123');
      await Future.delayed(const Duration(milliseconds: 100));

      expect(appState.isAuthenticated, isTrue);
      expect(appState.isAdmin, isTrue);

      // Render Admin Screen
      await tester.pumpWidget(
        MultiProvider(
          providers: [ChangeNotifierProvider<AppState>.value(value: appState)],
          child: const MaterialApp(home: AdminScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdminScreen), findsOneWidget);

      // Logout admin
      await appState.logout();
      await Future.delayed(const Duration(milliseconds: 100));
      expect(appState.isAuthenticated, isFalse);
    });
  });
}
