import 'package:drinks_calculator/core/errors/failure.dart';
import 'package:drinks_calculator/core/errors/server_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServerFailure', () {
    test('deve ser uma subclasse de Failure', () {
      final failure = ServerFailure();
      expect(failure, isA<Failure>());
    });

    test('deve suportar igualdade por valor (Equatable)', () {
      final failure1 = ServerFailure();
      final failure2 = ServerFailure();
      expect(failure1, failure2);
      expect(failure1.props, isEmpty);
    });
  });
}
