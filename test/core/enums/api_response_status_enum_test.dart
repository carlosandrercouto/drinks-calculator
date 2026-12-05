import 'package:drinks_calculator/core/enums/api_response_status_enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiResponseStatus', () {
    test('deve conter exatamente os valores esperados no enum', () {
      expect(
        ApiResponseStatus.values,
        allOf([
          hasLength(6),
          contains(ApiResponseStatus.success),
          contains(ApiResponseStatus.errorGeneric),
          contains(ApiResponseStatus.errorTimeout),
          contains(ApiResponseStatus.errorJsonDecode),
          contains(ApiResponseStatus.errorStatusCode),
          contains(ApiResponseStatus.errorSessionExpired),
        ]),
      );
    });
  });
}
