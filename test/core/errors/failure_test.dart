import 'package:drinks_calculator/core/errors/failure.dart';
import 'package:flutter_test/flutter_test.dart';

class TestFailure extends Failure {
  final List<dynamic> _properties;

  // ignore: use_super_parameters
  const TestFailure([this._properties = const <dynamic>[]]) : super(_properties);

  @override
  List<Object?> get props => _properties;
}

void main() {
  group('Failure', () {
    test('deve ser instanciável por meio de uma subclasse e passar propriedades para o construtor', () {
      const properties = ['prop1', 123];
      final failure = TestFailure(properties);

      expect(failure.props, properties);
    });
  });
}
