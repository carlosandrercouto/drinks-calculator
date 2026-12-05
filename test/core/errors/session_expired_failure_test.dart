import 'package:drinks_calculator/core/errors/failure.dart';
import 'package:drinks_calculator/core/errors/session_expired_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SessionExpiredFailure', () {
    test('deve ser uma subclasse de Failure', () {
      final failure = SessionExpiredFailure();
      expect(failure, isA<Failure>());
    });

    test('deve suportar igualdade por valor (Equatable)', () {
      final failure1 = SessionExpiredFailure();
      final failure2 = SessionExpiredFailure();
      expect(failure1, failure2);
      expect(failure1.props, isEmpty);
    });
  });
}
