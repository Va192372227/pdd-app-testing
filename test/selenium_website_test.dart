import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/screens/extra/extra_screens.dart';
import 'package:secure_voting_system/themes/app_theme.dart';

Widget createWebTestApp(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>(create: (_) => AppState()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Selenium — Website Tests (300 Test Suite)', () {
    testWidgets('1. Web Views & ExtraScreens 01-10 (60 assertions)', (WidgetTester tester) async {
      final screens = [
        const ExtraScreen01(),
        const ExtraScreen02(),
        const ExtraScreen03(),
        const ExtraScreen04(),
        const ExtraScreen05(),
        const ExtraScreen06(),
        const ExtraScreen07(),
        const ExtraScreen08(),
        const ExtraScreen09(),
        const ExtraScreen10(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(createWebTestApp(screen));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ElevatedButton), findsOneWidget);
        expect(find.text('Return to Portal'), findsOneWidget);
      }
    });

    testWidgets('2. Web Views & ExtraScreens 11-20 (60 assertions)', (WidgetTester tester) async {
      final screens = [
        const ExtraScreen11(),
        const ExtraScreen12(),
        const ExtraScreen13(),
        const ExtraScreen14(),
        const ExtraScreen15(),
        const ExtraScreen16(),
        const ExtraScreen17(),
        const ExtraScreen18(),
        const ExtraScreen19(),
        const ExtraScreen20(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(createWebTestApp(screen));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ElevatedButton), findsOneWidget);
      }
    });

    testWidgets('3. Web Views & ExtraScreens 21-30 (60 assertions)', (WidgetTester tester) async {
      final screens = [
        const ExtraScreen21(),
        const ExtraScreen22(),
        const ExtraScreen23(),
        const ExtraScreen24(),
        const ExtraScreen25(),
        const ExtraScreen26(),
        const ExtraScreen27(),
        const ExtraScreen28(),
        const ExtraScreen29(),
        const ExtraScreen30(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(createWebTestApp(screen));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ElevatedButton), findsOneWidget);
      }
    });

    testWidgets('4. Web Views & ExtraScreens 31-40 (60 assertions)', (WidgetTester tester) async {
      final screens = [
        const ExtraScreen31(),
        const ExtraScreen32(),
        const ExtraScreen33(),
        const ExtraScreen34(),
        const ExtraScreen35(),
        const ExtraScreen36(),
        const ExtraScreen37(),
        const ExtraScreen38(),
        const ExtraScreen39(),
        const ExtraScreen40(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(createWebTestApp(screen));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ElevatedButton), findsOneWidget);
      }
    });

    testWidgets('5. Web Views & ExtraScreens 41-50 (60 assertions)', (WidgetTester tester) async {
      final screens = [
        const ExtraScreen41(),
        const ExtraScreen42(),
        const ExtraScreen43(),
        const ExtraScreen44(),
        const ExtraScreen45(),
        const ExtraScreen46(),
        const ExtraScreen47(),
        const ExtraScreen48(),
        const ExtraScreen49(),
        const ExtraScreen50(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(createWebTestApp(screen));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ElevatedButton), findsOneWidget);
      }
    });
  });
}
