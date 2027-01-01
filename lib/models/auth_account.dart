/// Roles supported for local account access control.
enum AccountRole {
  student('student', 'Student'),
  instructor('instructor', 'Instructor');

  const AccountRole(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static AccountRole fromDb(String? value) {
    return AccountRole.values.firstWhere(
      (r) => r.dbValue == value,
      orElse: () => AccountRole.student,
    );
  }
}

/// Local account record supporting multi-user switching, role separation,
/// and salted password/recovery verification without internet access.
class AuthAccount {
  const AuthAccount({
    this.id,
    required this.username,
    required this.displayName,
    this.department = 'Undeclared',
    this.studentId,
    this.role = AccountRole.student,
    required this.passwordHash,
    required this.passwordSalt,
    required this.recoveryHash,
    required this.createdAt,
    this.lastLoginAt,
  });

  final int? id;
  final String username;
  final String displayName;
  final String department;
  final String? studentId;
  final AccountRole role;
  final String passwordHash;
  final String passwordSalt;
  final String recoveryHash;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  bool get isInstructor => role == AccountRole.instructor;

  static String? validateUsername(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return 'Username required';
    if (trimmed.length < 3) return 'Username must be at least 3 characters.';
    if (trimmed.length > 32) return 'Username must be 32 characters or fewer.';
    if (!RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(trimmed)) {
      return 'Use only letters, numbers, underscores, dots, or hyphens.';
    }
    return null;
  }

  static String? validatePassword(String? raw) {
    final val = raw ?? '';
    if (val.length < 4) return 'Password must be at least 4 characters.';
    return null;
  }

  factory AuthAccount.fromMap(Map<String, dynamic> map) {
    return AuthAccount(
      id: (map['id'] as num?)?.toInt(),
      username: (map['username'] as String?)?.trim() ?? '',
      displayName: (map['display_name'] as String?)?.trim() ?? 'Student',
      department: (map['department_name'] as String?)?.trim() ?? 'Undeclared',
      studentId: (map['student_id'] as String?)?.trim().isNotEmpty == true
          ? (map['student_id'] as String).trim()
          : null,
      role: AccountRole.fromDb(map['role'] as String?),
      passwordHash: (map['password_hash'] as String?) ?? '',
      passwordSalt: (map['password_salt'] as String?) ?? '',
      recoveryHash: (map['recovery_hash'] as String?) ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      lastLoginAt: DateTime.tryParse(map['last_login_at'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'username': username.trim().toLowerCase(),
      'display_name': displayName.trim(),
      'department_name': department.trim(),
      'student_id': studentId?.trim().isEmpty == true ? null : studentId?.trim(),
      'role': role.dbValue,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'recovery_hash': recoveryHash,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }

  AuthAccount copyWith({
    int? id,
    String? displayName,
    String? department,
    String? studentId,
    AccountRole? role,
    String? passwordHash,
    String? passwordSalt,
    String? recoveryHash,
    DateTime? lastLoginAt,
  }) {
    return AuthAccount(
      id: id ?? this.id,
      username: username,
      displayName: displayName ?? this.displayName,
      department: department ?? this.department,
      studentId: studentId ?? this.studentId,
      role: role ?? this.role,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      recoveryHash: recoveryHash ?? this.recoveryHash,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
