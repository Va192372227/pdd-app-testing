import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/firebase_options.dart';
import 'package:secure_voting_system/routes/app_routes.dart';
import 'package:secure_voting_system/theme/app_theme.dart';
import 'package:secure_voting_system/screens/splash/splash_screen.dart';
import 'package:secure_voting_system/state/app_state.dart';

// Set this to true to enable Firebase. By default, it is enabled only if you
// have replaced the placeholder API key in firebase_options.dart.
final bool useFirebase = DefaultFirebaseOptions.currentPlatform.apiKey != 'YOUR_API_KEY';

// Set this to true to connect to the Local Firebase Emulator Suite instead of the production backend.
const bool useEmulator = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (useFirebase) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      if (useEmulator) {
        final host = defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
        FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
        await FirebaseAuth.instance.useAuthEmulator(host, 9099);
        debugPrint('Firebase initialized. Using Local Emulator Suite ($host) for Authentication and Firestore.');
      } else {
        debugPrint('Firebase initialized using DefaultFirebaseOptions.');
      }
    } else {
      debugPrint('Firebase not configured or disabled. Running in Local Demo Mode using MockDatabase.');
    }
  } catch (e) {
    debugPrint('Firebase initialization failed (falling back to local demo mode): $e');
  }
  runApp(const SecureVotingApp());
}

class SecureVotingApp extends StatelessWidget {
  const SecureVotingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    debugPrint('Building MaterialApp');
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: Consumer<AppState>(
        builder: (context, appState, child) {
          return MaterialApp(
            title: 'Secure Voting System',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            home: const SplashScreen(),
            routes: AppRoutes.routes,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
