import 'package:flutter_template/core/enums/error_state_type_enum.dart';
import 'package:flutter_template/features/clients/domain/entities/clients_entity.dart';
import 'package:flutter_template/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClientsState', () {
    test('ClientsInitialState Check type', () {
      final state = ClientsInitialState();
      expect(state, allOf([isA<ClientsInitialState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('LoadingClientsListState Check type', () {
      final state = LoadingClientsListState();
      expect(state, allOf([isA<LoadingClientsListState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('LoadedClientsListState Check type', () {
      const tClientsEntity = ClientsEntity(clientsLength: 0, clientsList: []);
      final state = LoadedClientsListState(clientsEntity: tClientsEntity);
      expect(state, allOf([isA<LoadedClientsListState>()]));
      expect(state.clientsEntity, allOf([isA<ClientsEntity>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('ErrorLoadClientsListState Check type', () {
      final state = ErrorLoadClientsListState(errorStateType: ErrorStateType.genericError);
      expect(state, allOf([isA<ErrorLoadClientsListState>()]));
      expect(state.errorStateType, allOf([isA<ErrorStateType>()]));
      expect(state.props, allOf([isA<List>()]));
    });
  });
}
