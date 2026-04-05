import 'dart:async';

class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final DateTime createdAt;
  final String authMethod;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    required this.createdAt,
    required this.authMethod,
  });
}

class AuthService {
  static final AuthService _instance = AuthService._internal();

  // In-memory user storage for simple authentication without Firebase
  static final Map<String, _UserRecord> _users = {};
  UserProfile? _currentUser;
  final _authStateController = StreamController<UserProfile?>.broadcast();

  factory AuthService() => _instance;

  AuthService._internal() {
    // Initialize with a demo account for testing
    _users['demo@example.com'] = _UserRecord(
      email: 'demo@example.com',
      password: 'password123',
      uid: 'demo_user_001',
      displayName: 'Demo User',
    );
  }

  UserProfile? get currentUser => _currentUser;

  Stream<UserProfile?> get authStateChanges => _authStateController.stream;

  Future<(bool, String?)> registerWithEmail(
      String email, String password, String? displayName) async {
    await Future.delayed(Duration(milliseconds: 500)); // Simulate network delay

    if (email.isEmpty || !email.contains("@")) {
      return (false, "Enter a valid email address");
    }
    if (password.length < 6) {
      return (false, "Password must be at least 6 characters");
    }
    if (_users.containsKey(email)) {
      return (false, "Email already registered");
    }

    final uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
    _users[email] = _UserRecord(
      email: email,
      password: password,
      uid: uid,
      displayName: displayName ?? 'User',
    );

    _currentUser = UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? 'User',
      createdAt: DateTime.now(),
      authMethod: 'email',
    );

    _authStateController.add(_currentUser);
    return (true, null);
  }

  Future<(bool, String?)> loginWithEmail(String email, String password) async {
    await Future.delayed(Duration(milliseconds: 500)); // Simulate network delay

    if (email.isEmpty || password.isEmpty) {
      return (false, "Email and password are required");
    }

    final user = _users[email];
    if (user == null) {
      return (false, "User not found");
    }

    if (user.password != password) {
      return (false, "Wrong password");
    }

    _currentUser = UserProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      createdAt: user.createdAt,
      authMethod: 'email',
    );

    _authStateController.add(_currentUser);
    return (true, null);
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    return _currentUser;
  }

  Future<(bool, String?)> updateUserProfile(
      {required String uid, String? displayName, String? phoneNumber}) async {
    if (_currentUser == null) {
      return (false, "No user logged in");
    }

    if (displayName != null) {
      _currentUser = UserProfile(
        uid: _currentUser!.uid,
        email: _currentUser!.email,
        displayName: displayName,
        photoUrl: _currentUser!.photoUrl,
        phoneNumber: phoneNumber,
        createdAt: _currentUser!.createdAt,
        authMethod: _currentUser!.authMethod,
      );
      _authStateController.add(_currentUser);
    }

    return (true, null);
  }

  Future<void> logout() async {
    _currentUser = null;
    _authStateController.add(null);
  }

  Future<(bool, String?)> deleteAccount() async {
    if (_currentUser == null) {
      return (false, "No user logged in");
    }

    _users.remove(_currentUser!.email);
    _currentUser = null;
    _authStateController.add(null);

    return (true, null);
  }
}

class _UserRecord {
  final String uid;
  final String email;
  final String password;
  final String displayName;
  final DateTime createdAt;

  _UserRecord({
    required this.uid,
    required this.email,
    required this.password,
    required this.displayName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
