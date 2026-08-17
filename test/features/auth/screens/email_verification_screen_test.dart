import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:first_project/core/constants/route_names.dart';
import 'package:first_project/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:first_project/shared/providers/app_providers.dart';
import 'package:first_project/shared/services/app_globals.dart';

void main() {
  testWidgets('email verification screen matches auth design content', (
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
              initialRoute: RouteNames.emailVerification,
              routes: {
                RouteNames.emailVerification: (_) =>
                    const EmailVerificationScreen(),
              },
            );
          },
        ),
      ),
    );

    expect(find.text('Email Verification'), findsOneWidget);
    expect(find.text('Noorify demo logo'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });
}
