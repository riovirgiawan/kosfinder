import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryException implements Exception {
  final String message;
  final dynamic originalError;

  AuthRepositoryException(this.message, [this.originalError]);

  @override
  String toString() => 'AuthRepositoryException: $message';
}

class AuthRepository {
  final SupabaseClient client;

  AuthRepository({required this.client});

  User? get currentUser => client.auth.currentUser;
  Session? get currentSession => client.auth.currentSession;
  Stream<AuthState> get onAuthStateChange => client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      throw AuthRepositoryException(e.message, e);
    } catch (e) {
      throw AuthRepositoryException('Gagal melakukan pendaftaran: $e', e);
    }
  }

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      throw AuthRepositoryException(e.message, e);
    } catch (e) {
      throw AuthRepositoryException('Gagal masuk ke akun: $e', e);
    }
  }

  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthRepositoryException(e.message, e);
    } catch (e) {
      throw AuthRepositoryException('Gagal keluar dari sesi: $e', e);
    }
  }
}
