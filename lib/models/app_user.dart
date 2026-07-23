class AppUser {
  final String uid;
  final String voterId;
  final String fullName;
  final String email;
  final String mobile;
  final String role; // 'super_admin', 'election_officer', 'candidate', 'voter', 'admin'
  final bool hasVoted;

  AppUser({
    required this.uid,
    required this.voterId,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    required this.hasVoted,
  });

  bool get isSuperAdmin => role == 'super_admin' || role == 'admin';
  bool get isElectionOfficer => role == 'election_officer' || isSuperAdmin;
  bool get isCandidate => role == 'candidate';
  bool get isVoter => role == 'voter' || isCandidate;

  bool get canManageUsers => isSuperAdmin;
  bool get canManageElections => isElectionOfficer;
  bool get canVote => isVoter && !hasVoted;

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      voterId: data['voterId'] ?? '',
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      mobile: data['mobile'] ?? '',
      role: data['role'] ?? 'voter',
      hasVoted: data['hasVoted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'voterId': voterId,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'role': role,
      'hasVoted': hasVoted,
    };
  }

  AppUser copyWith({
    String? uid,
    String? voterId,
    String? fullName,
    String? email,
    String? mobile,
    String? role,
    bool? hasVoted,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      voterId: voterId ?? this.voterId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      role: role ?? this.role,
      hasVoted: hasVoted ?? this.hasVoted,
    );
  }
}
