import 'package:flutter_template/features/clients/data/models/client_item_model.dart';
import 'package:flutter_template/features/clients/data/models/clients_model.dart';
import 'package:flutter_template/features/clients/domain/entities/clients_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientsModel model;

  final mockListJson = [
    {
      '_id': '1',
      'index': 0,
      'guid': 'guid1',
      'isActive': true,
      'balance': '100',
      'name': 'Client 1',
      'picture': 'pic.jpg',
      'age': 30,
      'about': 'About',
      'registered': '2023-01-01',
      'tags': ['tag1'],
    },
  ];

  setUpAll(() {
    model = ClientsModel.fromMapList(mockListJson);
  });

  group('ClientsModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<ClientsEntity>()]));
      expect(model.clientsLength, allOf([isA<int>()]));
      expect(model.clientsList, allOf([isA<List<ClientItemModel>>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.clientsLength, allOf([equals(1)]));
      expect(model.clientsList.first.id, allOf([equals('1')]));
      expect(model.clientsList.first.name, allOf([equals('Client 1')]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}
