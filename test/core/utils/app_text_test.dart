import 'package:flutter_test/flutter_test.dart';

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
    expect(bangla.noorify, isNot(english.noorify));
    expect(bangla.splashTitle, isNot(english.splashTitle));
  });
}
