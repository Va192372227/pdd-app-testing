import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/routes/app_routes.dart';
import 'package:secure_voting_system/services/encryption_service.dart';

class VotingScreen extends StatefulWidget {
  final String voteToken;
  const VotingScreen({Key? key, this.voteToken = ''}) : super(key: key);

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  String? _expandedCandidateId;
  bool _voteSuccess = false;
  String _voterHash = '';
  String _encryptedPayload = '';
  String _receiptId = '';

  void _toggleManifesto(String id) {
    setState(() {
      if (_expandedCandidateId == id) {
        _expandedCandidateId = null;
      } else {
        _expandedCandidateId = id;
      }
    });
  }

  Future<void> _startVotingFlow(Candidate candidate) async {
    final appState = Provider.of<AppState>(context, listen: false);
    
    // First Confirmation Dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Selection'),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 15),
            children: [
              const TextSpan(text: 'You are about to cast your vote for '),
              TextSpan(text: candidate.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const TextSpan(text: ' of the '),
              TextSpan(text: candidate.party, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              const TextSpan(text: '.\n\n'),
              const TextSpan(
                text: 'WARNING: Once cast, your vote is encrypted, submitted to the decentralized ledger, and cannot be changed or recalled.',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              minimumSize: const Size(100, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    // Cryptographic On-Screen Animation Dialog
    String currentStep = 'Anonymizing Voter ID...';
    double progress = 0.25;
    void Function(void Function())? updateDialog;

    unawaited(showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          updateDialog = setDialogState;
          return AlertDialog(
            content: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'SECURE ENCRYPTION ENGINE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    currentStep,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: progress, minHeight: 6, borderRadius: BorderRadius.circular(10)),
                ],
              ),
            ),
          );
        },
      ),
    ));

    // After animation steps, complete the vote casting
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted && updateDialog != null) {
        updateDialog!(() {
          currentStep = 'Encrypting Ballot Payload (AES-256)...';
          progress = 0.50;
        });
      }

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted && updateDialog != null) {
        updateDialog!(() {
          currentStep = 'Computing SHA-256 Ledger Signature...';
          progress = 0.75;
        });
      }

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted && updateDialog != null) {
        updateDialog!(() {
          currentStep = 'Transmitting Cryptographic Ballot...';
          progress = 1.0;
        });
      }

      final voterIdRaw = appState.voterId ?? 'VOTER777';
      final generatedHash = EncryptionService.instance.sha256Hash(voterIdRaw);
      if (widget.voteToken.isEmpty) {
        throw Exception("Identity verification token is missing. Please verify your identity first.");
      }
      final payload = '{"voterId":"$voterIdRaw","candidateId":"${candidate.id}","token":"${widget.voteToken}"}';
      final generatedEncrypted = await EncryptionService.instance.encryptData(payload);
      final generatedReceipt = 'REC-${DateTime.now().millisecondsSinceEpoch}-${voterIdRaw.hashCode.toString().substring(0, 4)}';

      await appState.castVote(candidate.id);

      // Brief delay to let the user see the progress complete
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        Navigator.pop(context); // Close the progress dialog
      }

      setState(() {
        _voterHash = generatedHash;
        _encryptedPayload = generatedEncrypted;
        _receiptId = generatedReceipt;
        _voteSuccess = true;
      });
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.redAccent, content: Text('Cryptographic casting failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = Provider.of<AppState>(context);
    final candidatesList = appState.candidates;

    if (_voteSuccess) {
      // PREMIUM BALLOT RECEIPT VIEW
      return Scaffold(
        appBar: AppBar(
          title: const Text('Ballot Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2030) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.blue.withOpacity(0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 20,
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Success Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'BALLOT SECURELY CAST',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your vote has been cryptographically signed and added to the ledger.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  
                  // Receipt Details Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black.withOpacity(0.2) : Colors.grey.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReceiptRow('Receipt ID', _receiptId, isCode: true),
                        const SizedBox(height: 12),
                        _buildReceiptRow('Voter Hash (SHA-256)', _voterHash, isCode: true),
                        const SizedBox(height: 12),
                        _buildReceiptRow(
                          'Ciphertext Payload (AES-256)',
                          _encryptedPayload,
                          isCode: true,
                          isLongText: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.home),
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Back to Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Secret Ballot', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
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
        child: candidatesList.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                itemCount: candidatesList.length,
                itemBuilder: (context, index) {
                  final Candidate cand = candidatesList[index];
                  final isExpanded = _expandedCandidateId == cand.id;
                  
                  // Mock party manifestos
                  final manifestos = {
                    'cand_1': 'Building a transparent society through modern technology, sustainable infrastructures, and citizen-led community boards. Our goal is to drive robust progressive tax structures and education models.',
                    'cand_2': 'Driving localized ecological balance, transition to 100% renewable solar power grids, strict waste re-cycling mandates, and establishing dedicated local green technology sandbox incubation hubs.',
                    'cand_3': 'Fostering completely free business integration directories, zero licensing setup costs for startup micro-businesses, robust decentralized administrative local boards, and full tax cuts.',
                  };
                  final String manifestoText = manifestos[cand.id] ?? 'Dedicated to serving the voters and delivering positive developmental outcomes for the community.';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              // Avatar
                              CircleAvatar(
                                radius: 36,
                                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                backgroundImage: cand.imageUrl.startsWith('http')
                                    ? NetworkImage(cand.imageUrl)
                                    : null,
                                child: !cand.imageUrl.startsWith('http')
                                    ? const Icon(Icons.person, size: 36)
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cand.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      cand.party,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Position: ${cand.position}',
                                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Collapsible Manifesto
                          if (isExpanded)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16.0, top: 4.0),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withOpacity(0.02) : Colors.grey.withOpacity(0.04),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Party Manifesto & Policies',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      manifestoText,
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.grey[300] : Colors.grey[700], height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Actions Row
                          Row(
                            children: [
                              // Manifesto Toggle Button
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => _toggleManifesto(cand.id),
                                icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more, size: 18),
                                label: Text(isExpanded ? 'Hide Manifesto' : 'Read Manifesto', style: const TextStyle(fontSize: 13)),
                              ),
                              const SizedBox(width: 12),
                              // Vote Button
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: appState.hasVoted
                                      ? null
                                      : () => _startVotingFlow(cand),
                                  child: const Text('Cast Vote', style: TextStyle(fontSize: 14)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isCode = false, bool isLongText = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.06),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            maxLines: isLongText ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontFamily: isCode ? 'monospace' : 'Roboto',
              fontWeight: isCode ? FontWeight.bold : FontWeight.normal,
              color: Colors.blueAccent,
            ),
          ),
        ),
      ],
    );
  }
}
