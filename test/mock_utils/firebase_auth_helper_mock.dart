import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_template/core/helpers/firebase_auth_helper.dart';
import 'package:mocktail/mocktail.dart';

class FakeUser extends Fake implements User {
  final String _uid;
  final String? _displayName;
  final String? _email;
  final String? _token;

  FakeUser({
    String uid = 'fake-uid-123',
    String? displayName = 'Fake User',
    String? email = 'fake@test.com',
    String? token = 'fake-token',
  })  : _uid = uid,
        _displayName = displayName,
        _email = email,
        _token = token;

  @override
  String get uid => _uid;

  @override
  String? get displayName => _displayName;

  @override
  String? get email => _email;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => _token;
}

class FakeUserCredential extends Fake implements UserCredential {
  final User? _user;

  FakeUserCredential({User? user}) : _user = user ?? FakeUser();

  @override
  User? get user => _user;
}

class FirebaseAuthHelperMock extends Mock implements FirebaseAuthHelper {
  FirebaseAuthHelperMock() {
    _registerFallbacks();
  }

  static bool _fallbacksRegistered = false;

  static void _registerFallbacks() {
    if (!_fallbacksRegistered) {
      registerFallbackValue(FakeUserCredential());
      _fallbacksRegistered = true;
    }
  }

  /// Stub para signInWithEmailAndPassword retornando uma credencial de sucesso
  void setupSignInSuccess(UserCredential credential) {
    _registerFallbacks();
    when(
      () => signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);
  }

  /// Stub para signInWithEmailAndPassword lançando um erro/exceção
  void setupSignInError(Object error) {
    _registerFallbacks();
    when(
      () => signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(error);
  }

  /// Stub para getIdToken
  void setupGetIdToken(String? token) {
    _registerFallbacks();
    when(
      () => getIdToken(
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer((_) async => token);
  }
}
