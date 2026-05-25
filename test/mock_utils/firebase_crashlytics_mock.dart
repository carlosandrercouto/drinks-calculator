import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:mocktail/mocktail.dart';

class FirebaseCrashlyticsMock extends Mock implements FirebaseCrashlytics {
  /// Configura comportamento padrão do mock
  void setupDefaults(FirebaseCrashlyticsMock mock) {
    when(() => mock.recordError(any(), any())).thenAnswer((_) => Future.value());

    when(() => mock.setUserIdentifier(any())).thenAnswer((_) async {});
  }
}
