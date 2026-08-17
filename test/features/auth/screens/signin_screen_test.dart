import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:first_project/core/constants/route_names.dart';
import 'package:first_project/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:first_project/features/auth/presentation/screens/signin_screen.dart';
import 'package:first_project/shared/providers/app_providers.dart';
import 'package:first_project/shared/services/app_globals.dart';

void main() {
  testWidgets('login button opens home without entered credentials', (
    WidgetTester tester,
  ) async {
    final previousSkipAuthGate = skipAuthGateNotifier.value;
    addTearDown(() {
      skipAuthGateNotifier.value = previousSkipAuthGate;
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: buildAppProviders(),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) {
            return MaterialApp(
              initialRoute: RouteNames.signIn,
              routes: {
                RouteNames.signIn: (_) => const SignInScreen(),
                RouteNames.home: (_) => const Scaffold(
                  body: KeyedSubtree(key: Key('home'), child: SizedBox()),
                ),
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(skipAuthGateNotifier.value, isTrue);
    expect(find.byKey(const Key('home')), findsOneWidget);
  });

  testWidgets('forgot password opens email verification screen', (
    WidgetTester tester,
  ) async {
    final previousLanguage = appLanguageNotifier.value;
    appLanguageNotifier.value = AppLanguage.english;
    addTearDown(() {
      appLanguageNotifier.value = previousLanguage;
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: buildAppProviders(),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) {
            return MaterialApp(
              initialRoute: RouteNames.signIn,
              routes: {
                RouteNames.signIn: (_) => const SignInScreen(),
                RouteNames.emailVerification: (_) =>
                    const EmailVerificationScreen(),
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Forgot Password'));
    await tester.pumpAndSettle();

    expect(find.byType(EmailVerificationScreen), findsOneWidget);
  });
}
