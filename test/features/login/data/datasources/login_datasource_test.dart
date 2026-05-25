import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/data/datasources/login_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';
import '../../../../mock_utils/firebase_auth_helper_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

void main() {
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late FirebaseAuthHelperMock firebaseAuthHelperMock;
  late LoginDatasource datasource;

  setUpAll(() async {
    await HelpersTestUtils.setupFirebaseMocks();
  });

  setUp(() {
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    firebaseAuthHelperMock = FirebaseAuthHelperMock();

    datasource = LoginDatasource(
      authHelper: firebaseAuthHelperMock,
      firebaseCrashlytics: firebaseCrashlyticsMock,
    );

    firebaseCrashlyticsMock.setupDefaults(firebaseCrashlyticsMock);
  });

  group('LoginDatasource', () {
    test(
      'deve retornar Right(UserLoginData) quando Firebase retornar credencial válida',
      () async {
        // Arrange
        final fakeUser = FakeUser(
          uid: 'fake-uid-123',
          displayName: 'Fake User',
          email: 'fake@test.com',
          token: 'fake-token',
        );
        final fakeCredential = FakeUserCredential(user: fakeUser);

        firebaseAuthHelperMock.setupSignInSuccess(fakeCredential);
        firebaseAuthHelperMock.setupGetIdToken('fake-token');

        // Act
        final result = await datasource.postRequestLogin(
          email: 'fake@test.com',
          password: 'password123',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'fake@test.com',
            password: 'password123',
          ),
        ).called(1);

        verify(
          () => firebaseAuthHelperMock.getIdToken(forceRefresh: any(named: 'forceRefresh')),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) {
            expect(rightResult.token, 'fake-token');
            expect(rightResult.userId, 'fake-uid-123');
            expect(rightResult.name, 'Fake User');
            expect(rightResult.email, 'fake@test.com');
            expect(rightResult.error, isNull);
            expect(rightResult.isAuthenticated, isTrue);
          },
        );
      },
    );

    test(
      'deve retornar Left(null) quando idToken for nulo após o login',
      () async {
        // Arrange
        final fakeUser = FakeUser(
          uid: 'fake-uid-123',
          displayName: 'Fake User',
          email: 'fake@test.com',
          token: null,
        );
        final fakeCredential = FakeUserCredential(user: fakeUser);

        firebaseAuthHelperMock.setupSignInSuccess(fakeCredential);
        firebaseAuthHelperMock.setupGetIdToken(null);

        // Act
        final result = await datasource.postRequestLogin(
          email: 'fake@test.com',
          password: 'password123',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'fake@test.com',
            password: 'password123',
          ),
        ).called(1);

        verify(
          () => firebaseAuthHelperMock.getIdToken(forceRefresh: any(named: 'forceRefresh')),
        ).called(1);

        result.fold(
          (leftFailure) => expect(leftFailure, isNull),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar Right com erro invalid-credential ao receber FirebaseAuthException',
      () async {
        // Arrange
        final exception = FirebaseAuthException(code: 'invalid-credential');
        firebaseAuthHelperMock.setupSignInError(exception);

        // Act
        final result = await datasource.postRequestLogin(
          email: 'fake@test.com',
          password: 'wrong-password',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'fake@test.com',
            password: 'wrong-password',
          ),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) {
            expect(rightResult.error, LoginErrorType.invalidUserOrPassword);
            expect(rightResult.isAuthenticated, isFalse);
          },
        );
      },
    );

    test(
      'deve retornar Right com erro user-not-found ao receber FirebaseAuthException',
      () async {
        // Arrange
        final exception = FirebaseAuthException(code: 'user-not-found');
        firebaseAuthHelperMock.setupSignInError(exception);

        // Act
        final result = await datasource.postRequestLogin(
          email: 'notfound@test.com',
          password: '123',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'notfound@test.com',
            password: '123',
          ),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) => expect(rightResult.error, LoginErrorType.userNotFound),
        );
      },
    );

    test(
      'deve retornar Right com erro user-disabled ao receber FirebaseAuthException',
      () async {
        // Arrange
        final exception = FirebaseAuthException(code: 'user-disabled');
        firebaseAuthHelperMock.setupSignInError(exception);

        // Act
        final result = await datasource.postRequestLogin(
          email: 'disabled@test.com',
          password: '123',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'disabled@test.com',
            password: '123',
          ),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) => expect(rightResult.error, LoginErrorType.inactiveUser),
        );
      },
    );

    test(
      'deve retornar Left(null) em exceção genérica inesperada',
      () async {
        // Arrange
        final exception = Exception('Unexpected error');
        firebaseAuthHelperMock.setupSignInError(exception);

        // Act
        final result = await datasource.postRequestLogin(
          email: 'fake@test.com',
          password: '123',
        );

        // Assert
        verify(
          () => firebaseAuthHelperMock.signInWithEmailAndPassword(
            email: 'fake@test.com',
            password: '123',
          ),
        ).called(1);

        result.fold(
          (leftFailure) => expect(leftFailure, isNull),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );
  });
}
