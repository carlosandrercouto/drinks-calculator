import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:mocktail/mocktail.dart';

class FirebaseCrashlyticsMock extends Mock implements FirebaseCrashlytics {
  /// Configura comportamento padrão do mock
  static void setupDefaults(FirebaseCrashlyticsMock mock) {
    when(
      () => mock.recordError(
        any(),
        any(),
        fatal: any(named: 'fatal'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async {});
    when(() => mock.setUserIdentifier(any())).thenAnswer((_) async {});
  }
}
