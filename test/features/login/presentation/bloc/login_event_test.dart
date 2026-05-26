import 'package:flutter_template/features/login/presentation/bloc/login_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginEvent', () {
    test('RequestLoginEvent Check type', () {
      const event = RequestLoginEvent(email: 'test', password: '123');
      expect(event, allOf([isA<RequestLoginEvent>()]));
      expect(event.email, allOf([isA<String>()]));
      expect(event.password, allOf([isA<String>()]));
    });

    test('ResetLoginEvent Check type', () {
      const event = ResetLoginEvent();
      expect(event, allOf([isA<ResetLoginEvent>()]));
    });
  });
}
