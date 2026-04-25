import 'dart:async';

class OfflineUser {
  final String uid;
  final String? email;
  final String? displayName;

  OfflineUser({required this.uid, this.email, this.displayName});
}

class AuthService {
  // Mock current user
  OfflineUser? _currentUser;
  OfflineUser? get currentUser => _currentUser;

  // Stream for auth changes
  final _authStateController = StreamController<OfflineUser?>.broadcast();
  Stream<OfflineUser?> get authStateChanges => _authStateController.stream;

  AuthService() {
    // Start as a guest user by default
    _currentUser = OfflineUser(uid: 'guest_user_123', email: 'guest@tagihanku.com', displayName: 'Guest User');
    _authStateController.add(_currentUser);
  }

  Future<void> signInWithEmail(String email, String password) async {
    _currentUser = OfflineUser(uid: 'user_mock_123', email: email, displayName: 'User Offline');
    _authStateController.add(_currentUser);
  }

  Future<void> registerWithEmail(String email, String password) async {
    _currentUser = OfflineUser(uid: 'user_mock_123', email: email, displayName: 'User Offline');
    _authStateController.add(_currentUser);
  }

  Future<void> signInWithGoogle() async {
    _currentUser = OfflineUser(uid: 'google_mock_123', email: 'google@example.com', displayName: 'Google User');
    _authStateController.add(_currentUser);
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.add(null);
  }

  Future<void> resetPassword(String email) async {
    // Do nothing in offline mode
  }
}
