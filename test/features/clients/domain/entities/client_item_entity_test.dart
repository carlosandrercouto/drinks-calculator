import 'package:flutter_template/features/clients/domain/entities/client_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientItemEntity entitie;

  setUpAll(() {
    entitie = const ClientItemEntity(
      id: '1',
      index: 0,
      guid: 'guid1',
      isActive: true,
      balance: '100',
      name: 'Client 1',
      picture: 'pic1.png',
      age: 30,
      about: 'About',
      registered: 'date',
      tags: ['tag1'],
    );
  });

  group('ClientItemEntity', () {
    test('Check type', () {
      expect(entitie, allOf([isA<ClientItemEntity>()]));
      expect(entitie.id, allOf([isA<String>()]));
      expect(entitie.index, allOf([isA<int>()]));
      expect(entitie.guid, allOf([isA<String>()]));
      expect(entitie.isActive, allOf([isA<bool>()]));
      expect(entitie.balance, allOf([isA<String>()]));
      expect(entitie.name, allOf([isA<String>()]));
      expect(entitie.picture, allOf([isA<String>()]));
      expect(entitie.age, allOf([isA<int>()]));
      expect(entitie.about, allOf([isA<String>()]));
      expect(entitie.registered, allOf([isA<String>()]));
      expect(entitie.tags, allOf([isA<List<String>>()]));
      expect(entitie.props, allOf([isA<List>()]));
    });
  });
}
