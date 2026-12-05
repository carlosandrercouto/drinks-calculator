import 'package:drinks_calculator/core/errors/failure.dart';
import 'package:drinks_calculator/core/errors/timeout_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TimeoutFailure', () {
    test('deve ser uma subclasse de Failure', () {
      final failure = TimeoutFailure();
      expect(failure, isA<Failure>());
    });

    test('deve suportar igualdade por valor (Equatable)', () {
      final failure1 = TimeoutFailure();
      final failure2 = TimeoutFailure();
      expect(failure1, failure2);
      expect(failure1.props, isEmpty);
    });
  });
}
