import 'package:flutter_test/flutter_test.dart';
import 'package:first_project/shared/services/user_points_service.dart';

void main() {
  test('watchPoints emits zero when Firebase is not initialized', () async {
    await expectLater(UserPointsService.instance.watchPoints(), emits(0));
  });
}
