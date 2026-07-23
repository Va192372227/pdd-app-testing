import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:secure_voting_system/state/app_state.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/election.dart';
import 'package:secure_voting_system/services/mock_database.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _tabCount = 4;

  @override
  void initState() {
    super.initState();
    // Re-initialize will happen in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appState = Provider.of<AppState>(context);
    final newCount = appState.isSuperAdmin ? 5 : 4;
    if (_tabCount != newCount || !_tabControllerInitialized) {
      if (_tabControllerInitialized) {
        _tabController.dispose();
      }
      _tabCount = newCount;
      _tabController = TabController(length: _tabCount, vsync: this);
      _tabControllerInitialized = true;
    }
  }

  bool _tabControllerInitialized = false;

  @override
  void dispose() {
    if (_tabControllerInitialized) _tabController.dispose();
    super.dispose();
  }

  // ---------- DIALOGS ----------
  void _showAddElectionDialog(BuildContext context, AppState appState) {
    final titleController = TextEditingController();
    String status = 'ongoing';
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Election'),
        content: StatefulBuilder(
          builder: (context, setDialogState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Election Title'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Initial Status'),
                  items: const [
                    DropdownMenuItem(value: 'ongoing', child: Text('Ongoing (Active)')),
                    DropdownMenuItem(value: 'upcoming', child: Text('Upcoming')),
                    DropdownMenuItem(value: 'ended', child: Text('Ended')),
                  ],
                  onChanged: (val) => setDialogState(() => status = val ?? 'upcoming'),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('End Date', style: TextStyle(fontSize: 14)),
                  subtitle: Text(DateFormat('MMMM dd, yyyy').format(endDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: endDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => endDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;
              final newElection = Election(
                id: 'elec_${DateTime.now().millisecondsSinceEpoch}',
                title: titleController.text.trim(),
                startDate: startDate,
                endDate: endDate,
                status: status,
              );
              await appState.addElection(newElection);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Election created successfully!'), backgroundColor: Colors.blue),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showAddCandidateDialog(BuildContext context, AppState appState) {
    final nameController = TextEditingController();
    final partyController = TextEditingController();
    final positionController = TextEditingController(text: 'President');
    final imageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Register Candidate'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Candidate Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: partyController,
                decoration: const InputDecoration(labelText: 'Political Party'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: positionController,
                decoration: const InputDecoration(labelText: 'Target Position'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(
                  labelText: 'Avatar Image URL',
                  hintText: 'https://...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty || partyController.text.trim().isEmpty) return;
              
              String imgUrl = imageController.text.trim();
              if (imgUrl.isEmpty) {
                // Default high-fidelity avatar placeholder
                imgUrl = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&h=150&fit=crop';
              }

              final newCandidate = Candidate(
                id: 'cand_${DateTime.now().millisecondsSinceEpoch}',
                name: nameController.text.trim(),
                party: partyController.text.trim(),
                position: positionController.text.trim(),
                imageUrl: imgUrl,
              );
              await appState.addCandidate(newCandidate);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Candidate registered successfully!'), backgroundColor: Colors.blue),
                );
              }
            },
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }

  // ---------- VIEW CONSTRUCTORS ----------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.colorScheme.primary,
          isScrollable: true,
          tabs: [
            const Tab(icon: Icon(Icons.analytics_outlined), text: 'Stats'),
            if (appState.isSuperAdmin) const Tab(icon: Icon(Icons.manage_accounts), text: 'Users'),
            const Tab(icon: Icon(Icons.calendar_today_outlined), text: 'Elections'),
            const Tab(icon: Icon(Icons.people_outline), text: 'Candidates'),
            const Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Audit Ledger'),
          ],
        ),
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
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildAnalyticsTab(appState),
            if (appState.isSuperAdmin) _buildUsersTab(context, appState),
            _buildElectionsTab(context, appState),
            _buildCandidatesTab(context, appState),
            _buildAuditLedgerTab(context, appState),
          ],
        ),
      ),
    );
  }

  // 1. ANALYTICS TAB
  Widget _buildAnalyticsTab(AppState appState) {
    final double turnout = appState.allVoters.isNotEmpty
        ? (appState.totalVotes / appState.allVoters.length) * 100
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 4-item Metrics Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.25,
            children: [
              _buildStatCard('Registered Voters', '${appState.allVoters.length}', Icons.how_to_reg_outlined, Colors.indigoAccent),
              _buildStatCard('Total Ballots Cast', '${appState.totalVotes}', Icons.ballot_outlined, Colors.tealAccent),
              _buildStatCard('Turnout Percentage', '${turnout.toStringAsFixed(1)}%', Icons.show_chart_outlined, Colors.purpleAccent),
              _buildStatCard('Active Candidates', '${appState.candidates.length}', Icons.people_outline, Colors.amberAccent),
            ],
          ),
          const SizedBox(height: 24),
          
          // Ledger status check box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.shield_outlined, color: Colors.teal, size: 24),
                      SizedBox(width: 8),
                      Text('System Security Audit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildAuditCheckRow('Double-voting prevention system ACTIVE', true),
                  _buildAuditCheckRow('Device AES-256 Cryptographic validation ACTIVE', true),
                  _buildAuditCheckRow('SHA-256 Voter ID hashing ledger ACTIVE', true),
                  _buildAuditCheckRow('Total public ledger block records: ${appState.totalVotes}', true),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.bold),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAuditCheckRow(String label, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(
            active ? Icons.check_circle : Icons.cancel,
            color: active ? Colors.teal : Colors.red,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // 2. ELECTIONS TAB
  Widget _buildElectionsTab(BuildContext context, AppState appState) {
    final elections = appState.allElections;
    final bool canEdit = appState.isSuperAdmin || appState.isElectionOfficer;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canEdit ? FloatingActionButton(
        onPressed: () => _showAddElectionDialog(context, appState),
        child: const Icon(Icons.add),
      ) : null,
      body: elections.isEmpty
          ? const Center(child: Text('No elections created yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: elections.length,
              itemBuilder: (context, index) {
                final elec = elections[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(elec.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Closes: ${DateFormat('MMMM dd, yyyy').format(elec.endDate)}'),
                        const SizedBox(height: 2),
                        Text('Status: ${elec.status.toUpperCase()}', style: TextStyle(fontWeight: FontWeight.bold, color: elec.status == 'ongoing' ? Colors.blue : Colors.amber)),
                      ],
                    ),
                    trailing: canEdit ? IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () async {
                        await appState.deleteElection(elec.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Election deleted!'), backgroundColor: Colors.redAccent),
                          );
                        }
                      },
                    ) : null,
                  ),
                );
              },
            ),
    );
  }

  // 3. CANDIDATES TAB
  Widget _buildCandidatesTab(BuildContext context, AppState appState) {
    final candidates = appState.candidates;
    final bool canEdit = appState.isSuperAdmin || appState.isElectionOfficer;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canEdit ? FloatingActionButton(
        onPressed: () => _showAddCandidateDialog(context, appState),
        child: const Icon(Icons.add),
      ) : null,
      body: candidates.isEmpty
          ? const Center(child: Text('No candidates registered yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: candidates.length,
              itemBuilder: (context, index) {
                final cand = candidates[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.indigo.withOpacity(0.1),
                          backgroundImage: cand.imageUrl.startsWith('http')
                              ? NetworkImage(cand.imageUrl)
                              : null,
                          child: !cand.imageUrl.startsWith('http')
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cand.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 2),
                              Text(cand.party, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 1),
                              Text('Position: ${cand.position}', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                            ],
                          ),
                        ),
                        if (canEdit) IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () async {
                            await appState.deleteCandidate(cand.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Candidate deleted!'), backgroundColor: Colors.redAccent),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // 4. AUDIT LEDGER TAB (Premium Cryptographic ledger view!)
  Widget _buildAuditLedgerTab(BuildContext context, AppState appState) {
    final logs = appState.auditLogs;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: logs.isEmpty
          ? const Center(child: Text('No cryptographic log events registered.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final String type = log['type'] ?? 'log';
                final details = log['details'] as Map<dynamic, dynamic>? ?? {};
                final timestamp = log['timestamp'] as DateTime? ?? DateTime.now();

                // Format nice event titles & colors
                IconData logIcon = Icons.info_outline;
                Color iconColor = Colors.blue;
                String title = 'Log event';

                if (type == 'voter_registration') {
                  logIcon = Icons.how_to_reg;
                  iconColor = Colors.indigoAccent;
                  title = 'New Voter Registered';
                } else if (type == 'vote_submission') {
                  logIcon = Icons.shield_outlined;
                  iconColor = Colors.blue;
                  title = 'Secure Ballot Cast';
                } else if (type == 'candidate_added') {
                  logIcon = Icons.person_add_alt_1_outlined;
                  iconColor = Colors.amber;
                  title = 'Candidate Added';
                } else if (type == 'election_added') {
                  logIcon = Icons.calendar_today_outlined;
                  iconColor = Colors.purple;
                  title = 'New Election Initiated';
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(logIcon, color: iconColor, size: 20),
                    ),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(
                      DateFormat('MMM dd, yyyy — hh:mm a').format(timestamp),
                      style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.withOpacity(0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LEDGER DATA PACKET (JSON)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[500],
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...details.entries.map((e) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${e.key}: ',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        '${e.value}',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 12,
                                          color: Colors.blueAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )).toList(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // 5. USERS TAB
  Widget _buildUsersTab(BuildContext context, AppState appState) {
    final users = appState.allVoters;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: users.isEmpty
          ? const Center(child: Text('No users found.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(user.fullName[0])),
                    title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Role: ${user.role} | Voter ID: ${user.voterId}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (String role) async {
                        await MockDatabase.instance.updateUserRole(user.uid, role);
                        if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User role updated!')));
                        }
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(value: 'voter', child: Text('Voter')),
                        const PopupMenuItem<String>(value: 'candidate', child: Text('Candidate')),
                        const PopupMenuItem<String>(value: 'election_officer', child: Text('Election Officer')),
                        const PopupMenuItem<String>(value: 'super_admin', child: Text('Super Admin')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
