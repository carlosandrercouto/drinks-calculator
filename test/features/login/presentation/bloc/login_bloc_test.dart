import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_template/core/enums/error_state_type_enum.dart';
import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/helpers/session_helper.dart';
import 'package:flutter_template/features/login/domain/entities/entities_export.dart';
import 'package:flutter_template/features/login/domain/repositories/login_repository.dart';
import 'package:flutter_template/features/login/presentation/bloc/login_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class _MockLoginRepository extends Mock implements LoginRepository {}

class _MockSessionHelper extends Mock implements SessionHelper {}

// ---------------------------------------------------------------------------
// Constantes de teste
// ---------------------------------------------------------------------------

const _tUserLoginData = UserLoginData(
  token: 'abc',
  userId: '1',
  name: 'User',
  email: 'user@test.com',
);

const _tEmail = 'test@test.com';
const _tPassword = '123';

// ---------------------------------------------------------------------------
// Testes
// ---------------------------------------------------------------------------

void main() {
  late _MockLoginRepository mockLoginRepository;
  late _MockSessionHelper mockSessionHelper;

  setUp(() {
    mockLoginRepository = _MockLoginRepository();
    mockSessionHelper = _MockSessionHelper();
  });

  tearDown(() {
    reset(mockLoginRepository);
    reset(mockSessionHelper);
  });

  group('LoginBloc', () {
    test('estado inicial deve ser LoginInitialState', () {
      final bloc = LoginBloc(
        loginRepository: mockLoginRepository,
        sessionHelper: mockSessionHelper,
      );
      expect(bloc.state, isA<LoginInitialState>());
      bloc.close();
    });

    blocTest<LoginBloc, LoginState>(
      'deve emitir [RequestingLoginState, RequestedLoginState] com sucesso',
      build: () {
        when(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).thenAnswer((_) async => const Right(_tUserLoginData));
        
        when(
          () => mockSessionHelper.initUserLoginData(
            userLoginData: _tUserLoginData,
          ),
        ).thenReturn(null);
        
        return LoginBloc(
          loginRepository: mockLoginRepository,
          sessionHelper: mockSessionHelper,
        );
      },
      act: (bloc) => bloc.add(
        const RequestLoginEvent(email: _tEmail, password: _tPassword),
      ),
      expect: () => [
        isA<RequestingLoginState>(),
        isA<RequestedLoginState>(),
      ],
      verify: (bloc) {
        verify(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).called(1);
        
        verify(
          () => mockSessionHelper.initUserLoginData(
            userLoginData: _tUserLoginData,
          ),
        ).called(1);
        
        verifyNoMoreInteractions(mockLoginRepository);
        verifyNoMoreInteractions(mockSessionHelper);

        final lastState = bloc.state as RequestedLoginState;
        expect(lastState.user, equals(_tUserLoginData));
      },
    );

    blocTest<LoginBloc, LoginState>(
      'deve emitir [RequestingLoginState, ErrorRequestLoginState] ao receber TimeoutFailure',
      build: () {
        when(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).thenAnswer((_) async => Left(TimeoutFailure()));
        
        return LoginBloc(
          loginRepository: mockLoginRepository,
          sessionHelper: mockSessionHelper,
        );
      },
      act: (bloc) => bloc.add(
        const RequestLoginEvent(email: _tEmail, password: _tPassword),
      ),
      expect: () => [
        isA<RequestingLoginState>(),
        isA<ErrorRequestLoginState>(),
      ],
      verify: (bloc) {
        verify(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).called(1);
        
        verifyNoMoreInteractions(mockLoginRepository);
        verifyNoMoreInteractions(mockSessionHelper);

        final lastState = bloc.state as ErrorRequestLoginState;
        expect(lastState.errorStateMessage, equals(ErrorStateType.timeout.message));
      },
    );

    blocTest<LoginBloc, LoginState>(
      'deve emitir [RequestingLoginState, ErrorRequestLoginState] ao receber SessionExpiredFailure',
      build: () {
        when(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).thenAnswer((_) async => Left(SessionExpiredFailure()));
        
        return LoginBloc(
          loginRepository: mockLoginRepository,
          sessionHelper: mockSessionHelper,
        );
      },
      act: (bloc) => bloc.add(
        const RequestLoginEvent(email: _tEmail, password: _tPassword),
      ),
      expect: () => [
        isA<RequestingLoginState>(),
        isA<ErrorRequestLoginState>(),
      ],
      verify: (bloc) {
        verify(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).called(1);
        
        verifyNoMoreInteractions(mockLoginRepository);
        verifyNoMoreInteractions(mockSessionHelper);

        final lastState = bloc.state as ErrorRequestLoginState;
        expect(lastState.errorStateMessage, equals(ErrorStateType.sessionExpired.message));
      },
    );

    blocTest<LoginBloc, LoginState>(
      'deve emitir [RequestingLoginState, ErrorRequestLoginState] com Left(null) genérico',
      build: () {
        when(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).thenAnswer((_) async => const Left(null));
        
        return LoginBloc(
          loginRepository: mockLoginRepository,
          sessionHelper: mockSessionHelper,
        );
      },
      act: (bloc) => bloc.add(
        const RequestLoginEvent(email: _tEmail, password: _tPassword),
      ),
      expect: () => [
        isA<RequestingLoginState>(),
        isA<ErrorRequestLoginState>(),
      ],
      verify: (bloc) {
        verify(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).called(1);
        
        verifyNoMoreInteractions(mockLoginRepository);
        verifyNoMoreInteractions(mockSessionHelper);

        final lastState = bloc.state as ErrorRequestLoginState;
        expect(lastState.errorStateMessage, equals(ErrorStateType.genericError.message));
      },
    );

    blocTest<LoginBloc, LoginState>(
      'deve emitir [RequestingLoginState, ErrorRequestLoginState] quando UserLoginData tiver um erro do tipo LoginErrorType',
      build: () {
        when(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).thenAnswer(
          (_) async => const Right(
            UserLoginData(
              token: '',
              userId: '',
              name: '',
              email: '',
              error: LoginErrorType.invalidUserOrPassword,
            ),
          ),
        );
        
        return LoginBloc(
          loginRepository: mockLoginRepository,
          sessionHelper: mockSessionHelper,
        );
      },
      act: (bloc) => bloc.add(
        const RequestLoginEvent(email: _tEmail, password: _tPassword),
      ),
      expect: () => [
        isA<RequestingLoginState>(),
        isA<ErrorRequestLoginState>(),
      ],
      verify: (bloc) {
        verify(
          () => mockLoginRepository.postRequestLogin(
            email: _tEmail,
            password: _tPassword,
          ),
        ).called(1);
        
        verifyNoMoreInteractions(mockLoginRepository);
        verifyNoMoreInteractions(mockSessionHelper);

        final lastState = bloc.state as ErrorRequestLoginState;
        expect(lastState.errorStateMessage, equals(LoginErrorType.invalidUserOrPassword.errorMessage));
      },
    );

    blocTest<LoginBloc, LoginState>(
      'deve emitir [LoginInitialState] ao receber ResetLoginEvent',
      build: () => LoginBloc(
        loginRepository: mockLoginRepository,
        sessionHelper: mockSessionHelper,
      ),
      act: (bloc) => bloc.add(const ResetLoginEvent()),
      expect: () => [isA<LoginInitialState>()],
    );
  });
}
