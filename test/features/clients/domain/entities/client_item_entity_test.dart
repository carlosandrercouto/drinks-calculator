import 'package:flutter_template/features/clients/domain/entities/client_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('ClientItemEntity', () {
    test('deve suportar comparação de valor via Equatable', () {
      const entity1 = ClientItemEntity(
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

      const entity2 = ClientItemEntity(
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

      const differentEntity = ClientItemEntity(
        id: '2',
        index: 1,
        guid: 'guid2',
        isActive: false,
        balance: '200',
        name: 'Client 2',
        picture: 'pic2.png',
        age: 25,
        about: 'About 2',
        registered: 'date 2',
        tags: ['tag2'],
      );

      HelpersTestUtils.testObjectEquality(
        baseObject: entity1,
        equalObject: entity2,
        differentObject: differentEntity,
      );
    });
  });
}
