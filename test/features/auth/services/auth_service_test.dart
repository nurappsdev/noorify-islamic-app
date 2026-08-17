import 'package:flutter_test/flutter_test.dart';
import 'package:first_project/features/auth/data/services/auth_service.dart';

void main() {
  test('currentUser returns null when Firebase is not initialized', () {
    expect(AuthService.instance.currentUser, isNull);
  });
}
