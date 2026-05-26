import 'package:flutter_template/features/login/domain/entities/entities_export.dart';
import 'package:flutter_template/features/login/presentation/bloc/login_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginState', () {
    test('LoginInitialState Check type', () {
      final state = LoginInitialState();
      expect(state, allOf([isA<LoginInitialState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('RequestingLoginState Check type', () {
      final state = RequestingLoginState();
      expect(state, allOf([isA<RequestingLoginState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('RequestedLoginState Check type', () {
      const tUser = UserLoginData(token: '1', userId: '1', name: 'N', email: 'E');
      const state = RequestedLoginState(user: tUser);
      
      expect(state, allOf([isA<RequestedLoginState>()]));
      expect(state.user, allOf([isA<UserLoginData>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('ErrorRequestLoginState Check type', () {
      const state = ErrorRequestLoginState(errorStateMessage: 'error');
      expect(state, allOf([isA<ErrorRequestLoginState>()]));
      expect(state.errorStateMessage, allOf([isA<String>()]));
      expect(state.props, allOf([isA<List>()]));
    });
  });
}
