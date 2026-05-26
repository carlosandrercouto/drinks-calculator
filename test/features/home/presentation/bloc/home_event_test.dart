import 'package:flutter_template/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeEvent', () {
    test('LoadHomeTransactionsEvent Check type', () {
      const event = LoadHomeTransactionsEvent();
      expect(event, allOf([isA<LoadHomeTransactionsEvent>()]));
      expect(event.props, allOf([isA<List>()]));
    });
  });
}
