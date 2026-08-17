import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:first_project/shared/providers/language_provider.dart';
import 'package:first_project/shared/services/app_globals.dart';

class AppText {
  const AppText({
    required this.noorify,
    required this.splashTitle,
    required this.splashQuote,
  });

  final String noorify;
  final String splashTitle;
  final String splashQuote;

  static const _fallbackEnglish = AppText(
    noorify: 'Noorify demo logo',
    splashTitle: 'Find Peace Through Faith',
    splashQuote:
        'Build meaningful daily habits with Quran recitation, duas, and timely prayer reminders.',
  );

  static const _fallbackBangla = AppText(
    noorify: 'নূরিফাই ডেমো লোগো',
    splashTitle: 'বিশ্বাসে খুঁজে নিন শান্তি',
    splashQuote:
        'কুরআন তিলাওয়াত, দোয়া এবং সময়মতো নামাজের স্মরণ দিয়ে অর্থবহ দৈনন্দিন অভ্যাস গড়ে তুলুন।',
  );

  static final Map<AppLanguage, AppText> _cache = <AppLanguage, AppText>{
    AppLanguage.english: _fallbackEnglish,
    AppLanguage.bangla: _fallbackBangla,
  };

  static Future<void> load() async {
    _cache[AppLanguage.english] = await _loadFile(
      'assets/language/en.json',
      _fallbackEnglish,
    );
    _cache[AppLanguage.bangla] = await _loadFile(
      'assets/language/bn.json',
      _fallbackBangla,
    );
  }

  static AppText of(BuildContext context) {
    final language = context.watch<LanguageProvider>().current;
    return forLanguage(language);
  }

  static AppText forLanguage(AppLanguage language) {
    return _cache[language] ??
        (language == AppLanguage.bangla ? _fallbackBangla : _fallbackEnglish);
  }

  static Future<AppText> _loadFile(String path, AppText fallback) async {
    try {
      final raw = await rootBundle.loadString(path);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return fallback;
      return AppText(
        noorify: _read(decoded, 'noorify', fallback.noorify),
        splashTitle: _read(decoded, 'splashTitle', fallback.splashTitle),
        splashQuote: _read(decoded, 'splashQuote', fallback.splashQuote),
      );
    } catch (_) {
      return fallback;
    }
  }

  static String _read(Map<String, dynamic> json, String key, String fallback) {
    final value = json[key];
    if (value is! String) return fallback;
    final text = value.trim();
    return text.isEmpty ? fallback : text;
  }
}
