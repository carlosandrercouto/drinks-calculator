import 'package:flutter_template/features/clients/data/models/client_item_model.dart';
import 'package:flutter_template/features/clients/domain/entities/client_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientItemModel model;

  final mockJson = {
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
  };

  setUpAll(() {
    model = ClientItemModel.fromMap(mockJson);
  });

  group('ClientItemModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<ClientItemEntity>()]));
      expect(model.id, allOf([isA<String>()]));
      expect(model.index, allOf([isA<int>()]));
      expect(model.guid, allOf([isA<String>()]));
      expect(model.isActive, allOf([isA<bool>()]));
      expect(model.balance, allOf([isA<String>()]));
      expect(model.name, allOf([isA<String>()]));
      expect(model.picture, allOf([isA<String>()]));
      expect(model.age, allOf([isA<int>()]));
      expect(model.about, allOf([isA<String>()]));
      expect(model.registered, allOf([isA<String>()]));
      expect(model.tags, allOf([isA<List<String>>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.id, allOf([equals('1')]));
      expect(model.index, allOf([equals(0)]));
      expect(model.guid, allOf([equals('guid1')]));
      expect(model.isActive, allOf([equals(true)]));
      expect(model.balance, allOf([equals('100')]));
      expect(model.name, allOf([equals('Client 1')]));
      expect(model.picture, allOf([equals('pic.jpg')]));
      expect(model.age, allOf([equals(30)]));
      expect(model.about, allOf([equals('About')]));
      expect(model.registered, allOf([equals('2023-01-01')]));
      expect(
        model.tags,
        allOf([
          equals(['tag1']),
        ]),
      );
      expect(model.props, allOf([isA<List>()]));
    });
  });
}
