import 'package:flutter_template/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClientsEvent', () {
    test('LoadClientsListEvent Check type', () {
      const event = LoadClientsListEvent();
      expect(event, allOf([isA<LoadClientsListEvent>()]));
      expect(event.props, allOf([isA<List>()]));
    });
  });
}
