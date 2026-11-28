import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/repositories/auth_repository.dart';
import 'package:kosfinder/presentation/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  SupabaseClient get client => throw UnimplementedError();

  User? mockUser;
  Session? mockSession;
  final StreamController<AuthState> _authStateController =
      StreamController<AuthState>.broadcast();

  Exception? errorToThrow;
  int signUpCallCount = 0;
  int signInCallCount = 0;
  int signOutCallCount = 0;

  @override
  User? get currentUser => mockUser;

  @override
  Session? get currentSession => mockSession;

  @override
  Stream<AuthState> get onAuthStateChange => _authStateController.stream;

  void emitAuthState(AuthChangeEvent event, Session? session) {
    mockSession = session;
    mockUser = session?.user;
    _authStateController.add(AuthState(event, session));
  }

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    signUpCallCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final user = User(
      id: 'mock-user-1',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    mockUser = user;
    final session = Session(
      accessToken: 'mock-token',
      tokenType: 'bearer',
      user: user,
    );
    mockSession = session;
    return AuthResponse(session: session, user: user);
  }

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCallCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final user = User(
      id: 'mock-user-1',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    mockUser = user;
    final session = Session(
      accessToken: 'mock-token',
      tokenType: 'bearer',
      user: user,
    );
    mockSession = session;
    return AuthResponse(session: session, user: user);
  }

  @override
  Future<void> signOut() async {
    signOutCallCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    mockUser = null;
    mockSession = null;
  }

  void dispose() {
    _authStateController.close();
  }
}

void main() {
  group('AuthProvider Unit Tests', () {
    late FakeAuthRepository fakeRepository;
    late AuthProvider authProvider;

    setUp(() {
      fakeRepository = FakeAuthRepository();
      authProvider = AuthProvider(repository: fakeRepository);
    });

    tearDown(() {
      authProvider.dispose();
      fakeRepository.dispose();
    });

    test('Initial state unauthenticated saat tidak ada user login', () {
      expect(authProvider.status, AuthStatus.unauthenticated);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.isUnauthenticated, isTrue);
      expect(authProvider.user, isNull);
      expect(authProvider.currentUserId, isNull);
      expect(authProvider.errorMessage, isNull);
    });

    test('Initial state authenticated saat session/user tersimpan', () {
      final existingUser = User(
        id: 'persisted-user-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: 'pemilik@example.com',
      );
      final repoWithUser = FakeAuthRepository()..mockUser = existingUser;
      final provider = AuthProvider(repository: repoWithUser);

      expect(provider.status, AuthStatus.authenticated);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUserId, 'persisted-user-id');
      expect(provider.currentUserEmail, 'pemilik@example.com');

      provider.dispose();
      repoWithUser.dispose();
    });

    test('signUp berhasil mengubah status menjadi authenticated', () async {
      final success = await authProvider.signUp(
        email: 'pemilik_baru@example.com',
        password: 'Password123!',
      );

      expect(success, isTrue);
      expect(authProvider.status, AuthStatus.authenticated);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.user?.email, 'pemilik_baru@example.com');
      expect(authProvider.errorMessage, isNull);
    });

    test('signIn berhasil dengan kredensial valid', () async {
      final success = await authProvider.signIn(
        email: 'pemilik@example.com',
        password: 'Password123!',
      );

      expect(success, isTrue);
      expect(authProvider.status, AuthStatus.authenticated);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.currentUserId, 'mock-user-1');
      expect(authProvider.errorMessage, isNull);
    });

    test('signIn gagal menangani kredensial salah dan menyimpan error', () async {
      fakeRepository.errorToThrow = AuthRepositoryException('Kredensial tidak valid');

      final success = await authProvider.signIn(
        email: 'wrong@example.com',
        password: 'WrongPassword',
      );

      expect(success, isFalse);
      expect(authProvider.status, AuthStatus.unauthenticated);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.errorMessage, 'Kredensial tidak valid');
    });

    test('signOut berhasil mengubah status menjadi unauthenticated', () async {
      // Login terlebih dahulu
      await authProvider.signIn(
        email: 'pemilik@example.com',
        password: 'Password123!',
      );
      expect(authProvider.isAuthenticated, isTrue);

      // Sign out
      await authProvider.signOut();

      expect(authProvider.status, AuthStatus.unauthenticated);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.user, isNull);
      expect(authProvider.errorMessage, isNull);
    });

    test('Perubahan stream auth state Supabase memperbarui AuthProvider', () async {
      final userFromStream = User(
        id: 'stream-user-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: 'stream@example.com',
      );
      final sessionFromStream = Session(
        accessToken: 'token-abc',
        tokenType: 'bearer',
        user: userFromStream,
      );

      // Emit event signedIn
      fakeRepository.emitAuthState(AuthChangeEvent.signedIn, sessionFromStream);
      await Future.delayed(Duration.zero);

      expect(authProvider.status, AuthStatus.authenticated);
      expect(authProvider.user?.id, 'stream-user-id');
      expect(authProvider.user?.email, 'stream@example.com');

      // Emit event signedOut
      fakeRepository.emitAuthState(AuthChangeEvent.signedOut, null);
      await Future.delayed(Duration.zero);

      expect(authProvider.status, AuthStatus.unauthenticated);
      expect(authProvider.user, isNull);
    });
  });
}
