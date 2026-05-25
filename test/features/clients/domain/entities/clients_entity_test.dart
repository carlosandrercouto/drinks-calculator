import 'package:flutter_template/features/clients/domain/entities/client_item_entity.dart';
import 'package:flutter_template/features/clients/domain/entities/clients_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientsEntity entitie;

  setUpAll(() {
    entitie = const ClientsEntity(
      clientsLength: 1,
      clientsList: [],
    );
  });

  group('ClientsEntity', () {
    test('Check type', () {
      expect(entitie, allOf([isA<ClientsEntity>()]));
      expect(entitie.clientsLength, allOf([isA<int>()]));
      expect(entitie.clientsList, allOf([isA<List<ClientItemEntity>>()]));
      expect(entitie.props, allOf([isA<List<dynamic>>()]));
    });
  });
}
