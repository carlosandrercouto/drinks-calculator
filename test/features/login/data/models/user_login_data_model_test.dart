import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/data/models/user_login_data_model.dart';
import 'package:flutter_template/features/login/domain/entities/user_login_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mock_utils/firebase_auth_helper_mock.dart';

void main() {
  group('UserLoginDataModel', () {
    group('fromFirebase', () {
      late UserLoginDataModel model;
      late UserCredential fakeCredential;

      setUpAll(() {
        fakeCredential = FakeUserCredential(
          user: FakeUser(
            uid: 'uid-001',
            displayName: 'Test User',
            email: 'test@test.com',
          ),
        );
        model = UserLoginDataModel.fromFirebase(
          userCredential: fakeCredential,
          idToken: 'jwt-token-abc',
        );
      });

      test('Check type and if not null', () {
        expect(model, allOf([isA<UserLoginData>()]));
        expect(model.token, allOf([isA<String>()]));
        expect(model.userId, allOf([isA<String>()]));
        expect(model.name, allOf([isA<String>()]));
        expect(model.email, allOf([isA<String>()]));
        expect(model.error, allOf([isNull]));
        expect(model.props, allOf([isA<List>()]));
      });

      test('Check returned data', () async {
        expect(model.token, allOf([equals('jwt-token-abc')]));
        expect(model.userId, allOf([equals('uid-001')]));
        expect(model.name, allOf([equals('Test User')]));
        expect(model.email, allOf([equals('test@test.com')]));
        expect(model.error, allOf([isNull]));
        expect(model.props, allOf([isA<List>()]));
      });
    });

    group('fromFirebaseError', () {
      late UserLoginDataModel model;

      setUpAll(() {
        model = UserLoginDataModel.fromFirebaseError(
          error: 'invalid-credential',
        );
      });

      test('Check type and if not null', () {
        expect(model, allOf([isA<UserLoginData>()]));
        expect(model.error, allOf([isA<LoginErrorType>()]));
        expect(model.props, allOf([isA<List>()]));
      });

      test('Check returned data', () async {
        expect(model.error, allOf([equals(LoginErrorType.invalidUserOrPassword)]));
        expect(model.token, allOf([equals('')]));
        expect(model.userId, allOf([equals('')]));
        expect(model.props, allOf([isA<List>()]));
      });
    });
  });
}
