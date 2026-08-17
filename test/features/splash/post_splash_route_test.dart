import 'package:flutter_test/flutter_test.dart';

import 'package:first_project/core/constants/route_names.dart';
import 'package:first_project/features/splash/utils/post_splash_route.dart';

void main() {
  test('opens sign in after splash when Firebase is not initialized', () async {
    final route = await resolvePostSplashRoute();

    expect(route, RouteNames.signIn);
  });
}
