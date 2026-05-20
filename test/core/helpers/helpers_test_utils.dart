import 'package:equatable/equatable.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Classe mock personalizada do FirebaseApp para ser usada em testes unitários.
///
/// Evita erros de inicialização do Firebase e fornece as chaves de configuração
/// necessárias para o funcionamento do Firebase Crashlytics em testes.
class CustomMockFirebaseApp implements TestFirebaseCoreHostApi {
  @override
  Future<CoreInitializeResponse> initializeApp(
    String appName,
    CoreFirebaseOptions initializeAppRequest,
  ) async {
    return CoreInitializeResponse(
      name: appName,
      options: CoreFirebaseOptions(
        apiKey: '123',
        projectId: '123',
        appId: '123',
        messagingSenderId: '123',
      ),
      pluginConstants: const {
        'plugins.flutter.io/firebase_crashlytics': {
          'isCrashlyticsCollectionEnabled': true,
        },
      },
    );
  }

  @override
  Future<List<CoreInitializeResponse>> initializeCore() async {
    return [
      CoreInitializeResponse(
        name: defaultFirebaseAppName,
        options: CoreFirebaseOptions(
          apiKey: '123',
          projectId: '123',
          appId: '123',
          messagingSenderId: '123',
        ),
        pluginConstants: const {
          'plugins.flutter.io/firebase_crashlytics': {
            'isCrashlyticsCollectionEnabled': true,
          },
        },
      ),
    ];
  }

  @override
  Future<CoreFirebaseOptions> optionsFromResource() async {
    return CoreFirebaseOptions(
      apiKey: '123',
      projectId: '123',
      appId: '123',
      messagingSenderId: '123',
    );
  }
}

/// Utilitários de testes para configuração e inicialização de mocks de infraestrutura.
abstract class HelpersTestUtils {
  /// Configura os mocks do Firebase Core e do Firebase Crashlytics.
  ///
  /// Garante que chamadas ao Crashlytics não lancem exceções de "No Firebase App"
  /// ou falhas de canal de plataforma durante a execução de testes unitários.
  static Future<void> setupFirebaseMocks() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestFirebaseCoreHostApi.setUp(CustomMockFirebaseApp());

    const MethodChannel crashlyticsChannel = MethodChannel(
      'plugins.flutter.io/firebase_crashlytics',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      crashlyticsChannel,
      (MethodCall methodCall) async {
        return null;
      },
    );

    await Firebase.initializeApp();
  }

  /// Valida a igualdade de valor e comportamento de objetos Equatable.
  ///
  /// Testa a igualdade de instâncias idênticas, instâncias equivalentes e
  /// garante a desigualdade com objetos de outras classes ou propriedades diferentes,
  /// além de verificar a consistência dos hashCodes e props.
  static void testObjectEquality<T extends Equatable>({
    required T baseObject,
    required T equalObject,
    required T differentObject,
  }) {
    expect(baseObject, equals(baseObject));
    expect(baseObject, equals(equalObject));
    expect(baseObject, isNot(equals(differentObject)));
    expect(baseObject, isNot(equals(null)));
    expect(baseObject, isNot(equals(Object())));
    expect(baseObject.hashCode, equals(equalObject.hashCode));
    expect(baseObject.hashCode, isNot(equals(differentObject.hashCode)));
    expect(baseObject.props, isNotEmpty);
  }
}
