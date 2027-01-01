import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'database_service.dart';
import 'security_service.dart';

/// Offline account manager providing registration, sign-in, multi-user
/// switching, password recovery, and role separation (`student`/`instructor`).
class AuthService {
  AuthService(
    this._database, {
    SecurityService? securityService,
    SharedPreferences? preferences,
  }) : _security = securityService ?? const SecurityService(),
       _prefs = preferences;

  final DatabaseService _database;
  final SecurityService _security;
  SharedPreferences? _prefs;

  static const _keyActiveAccountId = 'active_auth_account_id';
  static const _keyAppLockPinHash = 'app_lock_pin_hash';
  static const _keyAppLockPinSalt = 'app_lock_pin_salt';

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<AuthAccount>> listAccounts() => _database.getAuthAccounts();

  Future<AuthAccount?> getActiveAccount() async {
    final prefs = await _preferences;
    final id = prefs.getInt(_keyActiveAccountId);
    if (id == null) return null;
    final all = await _database.getAuthAccounts();
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Registers a new local account and returns the account plus a one-time recovery code.
  Future<({AuthAccount account, String recoveryCode})> register({
    required String username,
    required String displayName,
    required String department,
    String? studentId,
    required String password,
    required AccountRole role,
  }) async {
    final uErr = AuthAccount.validateUsername(username);
    if (uErr != null) throw ArgumentError(uErr);
    final pErr = AuthAccount.validatePassword(password);
    if (pErr != null) throw ArgumentError(pErr);
    final nErr = User.validateName(displayName);
    if (nErr != null) throw ArgumentError(nErr);

    final existing = await _database.getAuthAccountByUsername(username);
    if (existing != null) {
      throw StateError('An account with that username already exists.');
    }

    final salt = _security.generateSalt();
    final recoveryCode = _security.generateRecoveryCode();
    final now = DateTime.now();

    final created = await _database.createAuthAccount(
      AuthAccount(
        username: username.trim().toLowerCase(),
        displayName: displayName.trim(),
        department: department.trim().isEmpty
            ? User.defaultDepartment
            : department.trim(),
        studentId: User.normalizeStudentId(studentId),
        role: role,
        passwordHash: _security.hashSecret(password, salt),
        passwordSalt: salt,
        recoveryHash: _security.hashSecret(recoveryCode, salt),
        createdAt: now,
        lastLoginAt: now,
      ),
    );

    final prefs = await _preferences;
    if (created.id != null) {
      await prefs.setInt(_keyActiveAccountId, created.id!);
    }

    return (account: created, recoveryCode: recoveryCode);
  }

  /// Verifies credentials and activates the matching local account.
  Future<AuthAccount> signIn({
    required String username,
    required String password,
  }) async {
    final account = await _database.getAuthAccountByUsername(username);
    if (account == null) {
      throw StateError('No local account found for "$username".');
    }
    final valid = _security.verifySecret(
      password,
      account.passwordSalt,
      account.passwordHash,
    );
    if (!valid) {
      throw StateError('Incorrect password.');
    }
    final updated = account.copyWith(lastLoginAt: DateTime.now());
    await _database.updateAuthAccount(updated);
    final prefs = await _preferences;
    if (updated.id != null) {
      await prefs.setInt(_keyActiveAccountId, updated.id!);
    }
    return updated;
  }

  Future<void> signOut() async {
    final prefs = await _preferences;
    await prefs.remove(_keyActiveAccountId);
  }

  /// Resets password offline using the user's saved recovery code.
  Future<void> resetPasswordWithRecoveryCode({
    required String username,
    required String recoveryCode,
    required String newPassword,
  }) async {
    final pErr = AuthAccount.validatePassword(newPassword);
    if (pErr != null) throw ArgumentError(pErr);

    final account = await _database.getAuthAccountByUsername(username);
    if (account == null) {
      throw StateError('Account not found.');
    }
    final normalizedCode = recoveryCode.trim().toUpperCase();
    final validCode = _security.verifySecret(
      normalizedCode,
      account.passwordSalt,
      account.recoveryHash,
    );
    if (!validCode) {
      throw StateError('Invalid recovery code.');
    }
    final newSalt = _security.generateSalt();
    await _database.updateAuthAccount(
      account.copyWith(
        passwordSalt: newSalt,
        passwordHash: _security.hashSecret(newPassword, newSalt),
        recoveryHash: _security.hashSecret(normalizedCode, newSalt),
      ),
    );
  }

  Future<void> deleteAccount(int id) async {
    await _database.deleteAuthAccount(id);
    final active = await getActiveAccount();
    if (active?.id == id) {
      await signOut();
    }
  }

  // --- Optional Local App Lock PIN ---

  Future<bool> hasAppLockPin() async {
    final prefs = await _preferences;
    return prefs.getString(_keyAppLockPinHash)?.isNotEmpty == true;
  }

  Future<void> setAppLockPin(String? pin) async {
    final prefs = await _preferences;
    if (pin == null || pin.trim().isEmpty) {
      await prefs.remove(_keyAppLockPinHash);
      await prefs.remove(_keyAppLockPinSalt);
      return;
    }
    final salt = _security.generateSalt();
    await prefs.setString(_keyAppLockPinSalt, salt);
    await prefs.setString(
      _keyAppLockPinHash,
      _security.hashSecret(pin.trim(), salt),
    );
  }

  Future<bool> verifyAppLockPin(String pin) async {
    final prefs = await _preferences;
    final hash = prefs.getString(_keyAppLockPinHash);
    final salt = prefs.getString(_keyAppLockPinSalt);
    if (hash == null || salt == null) return true;
    return _security.verifySecret(pin.trim(), salt, hash);
  }
}
