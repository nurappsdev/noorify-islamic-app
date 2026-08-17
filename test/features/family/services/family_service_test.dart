import 'package:flutter_test/flutter_test.dart';
import 'package:first_project/features/family/services/family_service.dart';

void main() {
  test('currentUid returns null when Firebase is not initialized', () {
    expect(FamilyService.instance.currentUid, isNull);
  });
}
