import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:first_project/core/constants/route_names.dart';
import 'package:first_project/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:first_project/features/auth/presentation/screens/signup_screen.dart';
import 'package:first_project/shared/providers/app_providers.dart';
import 'package:first_project/shared/services/app_globals.dart';

void main() {
  testWidgets('sign up screen includes Google sign-up action', (
    WidgetTester tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 1.0;
    final previousSkipAuthGate = skipAuthGateNotifier.value;
    final previousLanguage = appLanguageNotifier.value;
    appLanguageNotifier.value = AppLanguage.english;
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      skipAuthGateNotifier.value = previousSkipAuthGate;
      appLanguageNotifier.value = previousLanguage;
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: buildAppProviders(),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) {
            return MaterialApp(
              initialRoute: RouteNames.signUp,
              routes: {
                RouteNames.signUp: (_) => SignupScreen(
                  googleSignUpRouteResolver: () async => RouteNames.home,
                ),
                RouteNames.signIn: (_) => const Scaffold(body: Text('sign in')),
                RouteNames.home: (_) => const Scaffold(
                  body: KeyedSubtree(key: Key('home'), child: SizedBox()),
                ),
              },
            );
          },
        ),
      ),
    );

    expect(find.text('Create Account'), findsNWidgets(2));
    expect(
      find.text('Begin your journey toward a more mindful Islamic lifestyle.'),
      findsOneWidget,
    );
    expect(find.text('Enter Your Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone No'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('SignUp with Others'), findsOneWidget);
    expect(find.byKey(const Key('signup_google_button')), findsOneWidget);
    expect(find.byKey(const Key('signup_facebook_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('signup_google_button')));
    await tester.pumpAndSettle();

    expect(skipAuthGateNotifier.value, isFalse);
    expect(find.byKey(const Key('home')), findsOneWidget);
  });

  testWidgets('create account button opens email verification screen', (
    WidgetTester tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 1.0;
    final previousSkipAuthGate = skipAuthGateNotifier.value;
    final previousLanguage = appLanguageNotifier.value;
    appLanguageNotifier.value = AppLanguage.english;
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      skipAuthGateNotifier.value = previousSkipAuthGate;
      appLanguageNotifier.value = previousLanguage;
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: buildAppProviders(),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) {
            return MaterialApp(
              initialRoute: RouteNames.signUp,
              routes: {
                RouteNames.signUp: (_) => const SignupScreen(),
                RouteNames.emailVerification: (_) =>
                    const EmailVerificationScreen(),
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(skipAuthGateNotifier.value, isFalse);
    expect(find.byType(EmailVerificationScreen), findsOneWidget);
  });
}
