// lib/screens/extra/extra_screens.dart
import 'package:flutter/material.dart';

// Reusable scaffold for placeholder screens
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen(this.title, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0D0F16), const Color(0xFF161924)]
                : [const Color(0xFFE8EAF6), const Color(0xFFF8F9FD)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1D2B) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.hourglass_empty_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This modular panel is fully mapped under AppRoutes and is prepared for sandbox cryptographic deployment in the next development phase.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Return to Portal'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// 50 ExtraScreen classes used by AppRoutes
class ExtraScreen01 extends StatelessWidget { const ExtraScreen01({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Dashboard Overview'); }
class ExtraScreen02 extends StatelessWidget { const ExtraScreen02({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Voter Registration'); }
class ExtraScreen03 extends StatelessWidget { const ExtraScreen03({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Candidate List'); }
class ExtraScreen04 extends StatelessWidget { const ExtraScreen04({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Election Details'); }
class ExtraScreen05 extends StatelessWidget { const ExtraScreen05({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Vote Confirmation'); }
class ExtraScreen06 extends StatelessWidget { const ExtraScreen06({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Live Results'); }
class ExtraScreen07 extends StatelessWidget { const ExtraScreen07({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Analytics'); }
class ExtraScreen08 extends StatelessWidget { const ExtraScreen08({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Audit Log'); }
class ExtraScreen09 extends StatelessWidget { const ExtraScreen09({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('User Management'); }
class ExtraScreen10 extends StatelessWidget { const ExtraScreen10({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Security Settings'); }
class ExtraScreen11 extends StatelessWidget { const ExtraScreen11({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Notifications'); }
class ExtraScreen12 extends StatelessWidget { const ExtraScreen12({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Help & Support'); }
class ExtraScreen13 extends StatelessWidget { const ExtraScreen13({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('About'); }
class ExtraScreen14 extends StatelessWidget { const ExtraScreen14({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('FAQ'); }
class ExtraScreen15 extends StatelessWidget { const ExtraScreen15({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Terms & Conditions'); }
class ExtraScreen16 extends StatelessWidget { const ExtraScreen16({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Privacy Policy'); }
class ExtraScreen17 extends StatelessWidget { const ExtraScreen17({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Contact Us'); }
class ExtraScreen18 extends StatelessWidget { const ExtraScreen18({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Change Password'); }
class ExtraScreen19 extends StatelessWidget { const ExtraScreen19({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Two-Factor Auth'); }
class ExtraScreen20 extends StatelessWidget { const ExtraScreen20({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Election Schedule'); }
class ExtraScreen21 extends StatelessWidget { const ExtraScreen21({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Past Elections'); }
class ExtraScreen22 extends StatelessWidget { const ExtraScreen22({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Upcoming Elections'); }
class ExtraScreen23 extends StatelessWidget { const ExtraScreen23({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('My Vote History'); }
class ExtraScreen24 extends StatelessWidget { const ExtraScreen24({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Receipt Verification'); }
class ExtraScreen25 extends StatelessWidget { const ExtraScreen25({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Blockchain Ledger'); }
class ExtraScreen26 extends StatelessWidget { const ExtraScreen26({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Candidate Profile'); }
class ExtraScreen27 extends StatelessWidget { const ExtraScreen27({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Party Manifesto'); }
class ExtraScreen28 extends StatelessWidget { const ExtraScreen28({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Polling Stations'); }
class ExtraScreen29 extends StatelessWidget { const ExtraScreen29({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('ID Verification'); }
class ExtraScreen30 extends StatelessWidget { const ExtraScreen30({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Biometric Setup'); }
class ExtraScreen31 extends StatelessWidget { const ExtraScreen31({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Admin Dashboard'); }
class ExtraScreen32 extends StatelessWidget { const ExtraScreen32({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Create Election'); }
class ExtraScreen33 extends StatelessWidget { const ExtraScreen33({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Edit Election'); }
class ExtraScreen34 extends StatelessWidget { const ExtraScreen34({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Add Candidate'); }
class ExtraScreen35 extends StatelessWidget { const ExtraScreen35({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Remove Candidate'); }
class ExtraScreen36 extends StatelessWidget { const ExtraScreen36({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Voter Eligibility'); }
class ExtraScreen37 extends StatelessWidget { const ExtraScreen37({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Reports'); }
class ExtraScreen38 extends StatelessWidget { const ExtraScreen38({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Export Results'); }
class ExtraScreen39 extends StatelessWidget { const ExtraScreen39({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('System Health'); }
class ExtraScreen40 extends StatelessWidget { const ExtraScreen40({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Backup & Restore'); }
class ExtraScreen41 extends StatelessWidget { const ExtraScreen41({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Role Management'); }
class ExtraScreen42 extends StatelessWidget { const ExtraScreen42({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Access Control'); }
class ExtraScreen43 extends StatelessWidget { const ExtraScreen43({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Encryption Keys'); }
class ExtraScreen44 extends StatelessWidget { const ExtraScreen44({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Session Logs'); }
class ExtraScreen45 extends StatelessWidget { const ExtraScreen45({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Error Logs'); }
class ExtraScreen46 extends StatelessWidget { const ExtraScreen46({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Announcements'); }
class ExtraScreen47 extends StatelessWidget { const ExtraScreen47({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('News Feed'); }
class ExtraScreen48 extends StatelessWidget { const ExtraScreen48({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Feedback'); }
class ExtraScreen49 extends StatelessWidget { const ExtraScreen49({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Language Settings'); }
class ExtraScreen50 extends StatelessWidget { const ExtraScreen50({Key? key}) : super(key: key); @override Widget build(BuildContext context) => const _PlaceholderScreen('Accessibility'); }
