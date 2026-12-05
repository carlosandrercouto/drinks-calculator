import 'package:drinks_calculator/core/enums/api_request_type_enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiRequestType', () {
    test('deve conter exatamente os valores esperados no enum', () {
      expect(
        ApiRequestType.values,
        allOf([
          hasLength(3),
          contains(ApiRequestType.GET),
          contains(ApiRequestType.POST),
          contains(ApiRequestType.PUT),
        ]),
      );
    });
  });
}
