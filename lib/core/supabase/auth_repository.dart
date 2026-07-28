import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over Supabase Auth used by the UI + router.
class AuthRepository {
  AuthRepository(this._auth);

  final GoTrueClient _auth;

  static AuthRepository get instance => AuthRepository(Supabase.instance.client.auth);

  Session? get session => _auth.currentSession;
  bool get isLoggedIn => session != null;
  Stream<AuthState> get changes => _auth.onAuthStateChange;

  Future<void> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp(String email, String password, {String? name}) => _auth.signUp(
        email: email,
        password: password,
        data: (name == null || name.isEmpty) ? null : {'name': name},
      );

  Future<void> signOut() => _auth.signOut();
}
