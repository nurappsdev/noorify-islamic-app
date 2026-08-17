import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

import 'package:first_project/core/utils/app_text.dart';
import 'package:first_project/shared/services/app_globals.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads splash text from language json assets', () async {
    await AppText.load();

    final english = AppText.forLanguage(AppLanguage.english);
    final bangla = AppText.forLanguage(AppLanguage.bangla);

    expect(english.noorify, 'Noorify demo logo');
    expect(english.splashTitle, 'Find Peace Through Faith');
    expect(
      english.splashQuote,
      'Build meaningful daily habits with Quran recitation, duas, and timely prayer reminders.',
    );
    expect(english.emailOrPhoneHint, 'Email Or Phone No');
    expect(english.passwordHint, 'Password');
    expect(english.forgotPassword, 'Forgot Password');
    expect(english.login, 'Login');
    expect(english.newToNoorify, 'New To Noorify?');
    expect(english.createAccount, 'Create Account');
    expect(
      english.signUpSubtitle,
      'Begin your journey toward a more mindful Islamic lifestyle.',
    );
    expect(english.enterYourName, 'Enter Your Name');
    expect(english.emailAddress, 'Email Address');
    expect(english.emailVerification, 'Email Verification');
    expect(english.sendOtp, 'Send OTP');
    expect(english.phoneNo, 'Phone No');
    expect(english.gender, 'Gender');
    expect(english.confirmPassword, 'Confirm Password');
    expect(english.signUpWithOthers, 'SignUp with Others');
    expect(english.iAgreeToThe, 'I Agree To The');
    expect(english.termsOfServices, 'Terms Of Services');
    expect(english.privacyPolicy, 'Privacy Policy');
    expect(english.alreadyHaveAccount, 'Already Have An Account?');
    expect(english.logIn, 'Log In');
    expect(bangla.noorify, isNot(english.noorify));
    expect(bangla.splashTitle, isNot(english.splashTitle));
    expect(bangla.signUpSubtitle, isNot(english.signUpSubtitle));
    expect(bangla.enterYourName, isNot(english.enterYourName));
  });

  test('app text utility keeps fallback language data in separate files', () {
    final appTextSource = File(
      'lib/core/utils/app_text.dart',
    ).readAsStringSync();

    expect(appTextSource, isNot(contains('Noorify demo logo')));
    expect(appTextSource, isNot(contains('নূরিফাই ডেমো লোগো')));
    expect(File('lib/core/utils/app_text_en.dart').existsSync(), isTrue);
    expect(File('lib/core/utils/app_text_bn.dart').existsSync(), isTrue);
  });
}
