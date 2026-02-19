import 'package:flutter_riverpod/flutter_riverpod.dart';

// Represents the supported languages
enum AppLanguage {
  english('en', 'English'),
  hindi('hi', 'हिन्दी'),
  tamil('ta', 'தமிழ்');

  final String code;
  final String displayName;
  const AppLanguage(this.code, this.displayName);
}

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    return AppLanguage.english;
  }

  void setLanguage(AppLanguage language) {
    state = language;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(() {
  return LanguageNotifier();
});
