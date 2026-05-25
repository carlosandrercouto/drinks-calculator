import 'package:dartz/dartz.dart';
import 'package:flutter_template/features/clients/domain/entities/clients_entity.dart';
import 'package:flutter_template/features/clients/domain/repositories/clients_repository.dart';
import 'package:flutter_template/features/clients/domain/usecases/get_clients_list_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class ClientsRepositoryMock extends Mock implements ClientsRepository {}

void main() {
  late GetClientsListUseCase useCase;
  late ClientsRepositoryMock repositoryMock;

  setUpAll(() {
    repositoryMock = ClientsRepositoryMock();
    useCase = GetClientsListUseCase(repositoryMock);
  });

  group('GetClientsListUseCase', () {
    test('Deve retornar sucesso', () async {
      final clientsEntityMock = ClientsEntity(
        clientsLength: 2,
        clientsList: [],
      );

      when(
        () => repositoryMock.getClientsList(),
      ).thenAnswer((_) => Future.value(Right(clientsEntityMock)));

      var result = await useCase();

      result.fold(
        (leftFailure) => fail('Deveria ser Right'),
        (rightResult) {
          expect(rightResult, equals(clientsEntityMock));
        },
      );
    });

    test('Deve retornar erro', () async {
      when(
        () => repositoryMock.getClientsList(),
      ).thenAnswer((_) => Future.value(Left(null)));

      var response = await useCase();

      response.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });
  });
}
