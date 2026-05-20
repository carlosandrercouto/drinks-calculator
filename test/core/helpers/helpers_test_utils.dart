import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          crashlyticsChannel,
          (MethodCall methodCall) async {
            return null;
          },
        );

    await Firebase.initializeApp();
  }
}
