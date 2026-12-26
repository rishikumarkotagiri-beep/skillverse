import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/syllabus_models.dart';

class AuthResult {
  final bool ok;
  final String? error;
  final UserAccount? user;

  const AuthResult({required this.ok, this.error, this.user});
}

/// Multi-account persistent authentication stored cleanly on-device.
/// Uses salted SHA-256 password hashing and isolates every user's progress,
/// solved LeetCode problems, submissions, bookmarks, XP, and chat history.
class AuthService {
  static const _accountsKey = 'sv3_accounts_index';
  static const _activeEmailKey = 'sv3_active_user_email';
  static const _dataPrefix = 'sv3_userdata_';

  static String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  static String _generateSalt() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static Future<Map<String, UserAccount>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(k, UserAccount.fromJson(v as Map<String, dynamic>)),
    );
  }

  static Future<void> _saveAccounts(Map<String, UserAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  static Future<UserAccount?> getActiveUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_activeEmailKey);
      if (email == null || email.isEmpty) return null;
      final accounts = await _loadAccounts();
      return accounts[email];
    } catch (_) {
      return null;
    }
  }

  static Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    required String selectedClass,
    required String goal,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) {
      return const AuthResult(ok: false, error: 'Please enter your full name.');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return const AuthResult(ok: false, error: 'Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult(ok: false, error: 'Password must be at least 6 characters.');
    }

    final accounts = await _loadAccounts();
    if (accounts.containsKey(cleanEmail)) {
      return const AuthResult(
        ok: false,
        error: 'An account with this email already exists. Sign in instead.',
      );
    }

    final salt = _generateSalt();
    final account = UserAccount(
      email: cleanEmail,
      name: cleanName,
      selectedClass: selectedClass,
      goal: goal.trim().isEmpty ? 'Master Syllabus & Coding' : goal.trim(),
      passwordHash: _hashPassword(password, salt),
      salt: salt,
      isGuest: false,
      createdAt: DateTime.now(),
    );

    accounts[cleanEmail] = account;
    await _saveAccounts(accounts);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeEmailKey, cleanEmail);

    return AuthResult(ok: true, user: account);
  }

  static Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return const AuthResult(ok: false, error: 'Enter both email and password.');
    }

    final accounts = await _loadAccounts();
    final acc = accounts[cleanEmail];
    if (acc == null) {
      return const AuthResult(
        ok: false,
        error: 'No account found for this email. Tap Create Account to register.',
      );
    }

    final expected = _hashPassword(password, acc.salt);
    if (expected != acc.passwordHash) {
      return const AuthResult(ok: false, error: 'Incorrect password. Please try again.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeEmailKey, cleanEmail);
    return AuthResult(ok: true, user: acc);
  }

  static Future<UserAccount> continueAsGuest({String selectedClass = 'Class 10'}) async {
    const guestEmail = 'guest@skillverse.local';
    final accounts = await _loadAccounts();
    final guest = accounts[guestEmail] ??
        UserAccount(
          email: guestEmail,
          name: 'Guest Learner',
          selectedClass: selectedClass,
          goal: 'Explore Syllabus & LeetCode',
          passwordHash: '',
          salt: '',
          isGuest: true,
          createdAt: DateTime.now(),
        );
    accounts[guestEmail] = guest;
    await _saveAccounts(accounts);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeEmailKey, guestEmail);
    return guest;
  }

  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeEmailKey);
  }

  static Future<void> updateAccountMeta(UserAccount updated) async {
    final accounts = await _loadAccounts();
    accounts[updated.email] = updated;
    await _saveAccounts(accounts);
  }

  static Future<List<UserAccount>> listSavedAccounts() async {
    final accounts = await _loadAccounts();
    return accounts.values.where((a) => !a.isGuest).toList();
  }

  static Future<String?> loadUserData(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('$_dataPrefix$email');
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveUserData(String email, String jsonBlob) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_dataPrefix$email', jsonBlob);
    } catch (_) {
      // Ignore in test environments
    }
  }
}
