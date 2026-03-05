/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Sakhi';
  static const String appVersion = '1.0.0';

  // Cycle Defaults
  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;
  static const int fertileWindowDays =
      6; // 5 days before ovulation + ovulation day
  static const int ovulationBeforePeriod = 14; // Days before next period

  // PCOS/Irregular Cycle Thresholds
  static const int irregularCycleThreshold = 45; // Days to trigger doctor alert
  static const int cycleVarianceThreshold =
      7; // Days variation for irregular classification

  // Mood Scale
  static const int moodScaleMin = 1;
  static const int moodScaleMax = 5;

  // Pregnancy
  static const int pregnancyWeeks = 40;

  // Storage Keys
  static const String userProfileKey = 'user_profile';
  static const String cycleDataKey = 'cycle_data';
  static const String moodDataKey = 'mood_data';
  static const String pregnancyDataKey = 'pregnancy_data';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String selectedLocaleKey = 'selected_locale';
  static const String themeKey = 'theme_mode';

  // Supported Locales
  static const List<String> supportedLocaleCodes = [
    'en', // English
    'hi', // Hindi
    'mr', // Marathi
    'gu', // Gujarati
    'ta', // Tamil
    'te', // Telugu
  ];

  // Helpline Numbers (India)
  static const Map<String, String> helplineNumbers = {
    'women_helpline': '181',
    'mental_health': '9152987821', // iCall
    'emergency': '112',
    'child_helpline': '1098',
  };
}
