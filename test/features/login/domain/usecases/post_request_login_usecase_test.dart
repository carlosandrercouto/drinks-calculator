import 'package:dartz/dartz.dart';
import 'package:flutter_template/features/login/domain/entities/user_login_data.dart';
import 'package:flutter_template/features/login/domain/repositories/login_repository.dart';
import 'package:flutter_template/features/login/domain/usecases/post_request_login_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class LoginRepositoryMock extends Mock implements LoginRepository {}

void main() {
  late PostRequestLoginUseCase useCase;
  late LoginRepositoryMock repositoryMock;

  setUpAll(() {
    repositoryMock = LoginRepositoryMock();
    useCase = PostRequestLoginUseCase(repository: repositoryMock);
  });

  group('PostRequestLoginUseCase', () {
    test('Deve retornar sucesso', () async {
      // Arrange
      const entityMock = UserLoginData(
        token: 'valid-token',
        userId: 'uid-001',
        name: 'Test User',
        email: 'test@test.com',
      );

      when(
        () => repositoryMock.postRequestLogin(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Right(entityMock));

      // Act
      final result = await useCase(
        PostRequestLoginParams(
          email: 'test@test.com',
          password: 'password123',
        ),
      );

      // Assert
      verify(
        () => repositoryMock.postRequestLogin(
          email: 'test@test.com',
          password: 'password123',
        ),
      ).called(1);

      result.fold(
        (leftFailure) => fail('Deveria ser Right'),
        (rightResult) {
          expect(rightResult, equals(entityMock));
        },
      );
    });

    test('Deve retornar erro', () async {
      // Arrange
      when(
        () => repositoryMock.postRequestLogin(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(null));

      // Act
      final result = await useCase(
        PostRequestLoginParams(
          email: 'test@test.com',
          password: 'password123',
        ),
      );

      // Assert
      verify(
        () => repositoryMock.postRequestLogin(
          email: 'test@test.com',
          password: 'password123',
        ),
      ).called(1);

      result.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });
  });
}
