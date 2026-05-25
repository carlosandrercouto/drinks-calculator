import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/data/models/login_error_data_model.dart';
import 'package:flutter_template/features/login/domain/entities/login_error_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LoginErrorDataModel model;

  final mockJson = {
    'error': 'invalidMethod',
  };

  setUpAll(() {
    model = LoginErrorDataModel.fromMap(map: mockJson);
  });

  group('LoginErrorDataModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<LoginErrorData>()]));
      expect(model.errorType, allOf([isA<LoginErrorType>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.errorType, allOf([equals(LoginErrorType.fromString('invalidMethod'))]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}
