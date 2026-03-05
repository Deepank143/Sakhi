import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'core/firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/services/messaging_service.dart';
import 'shared/providers/user_provider.dart';
import 'shared/providers/theme_provider.dart';

// Data models and repositories
import 'core/services/accessibility_service.dart';
import 'core/theme/high_contrast_theme.dart';
import 'features/mental/data/mood_entry.dart';
import 'features/mental/data/journal_entry.dart';
import 'features/mental/data/mental_health_repository.dart';
import 'features/reproductive/data/symptom_log.dart';
import 'features/reproductive/data/reproductive_repository.dart';
import 'features/pregnancy/data/appointment.dart';
import 'features/pregnancy/data/pregnancy_repository.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:meta_seo/meta_seo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SEO & URL Strategy
  if (kIsWeb) {
    usePathUrlStrategy();
    MetaSEO().config();
  }

  // Initialize Firebase - REQUIRED for Firestore to work
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // OPTION A: Anonymous Authentication (Immediate Fix)
  // This ensures the app always has a valid User ID for Firestore Security Rules
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    try {
      await auth.signInAnonymously();
      debugPrint('Signed in anonymously: ${auth.currentUser?.uid}');
    } catch (e) {
      debugPrint('Failed to sign in anonymously: $e');
    }
  }

  // Initialize Firebase Analytics
  final analytics = FirebaseAnalytics.instance;
  await analytics.setAnalyticsCollectionEnabled(true);
  debugPrint('Firebase Analytics initialized');

  // Initialize Firebase Messaging (permissions + FCM token + listeners)
  final messagingService = MessagingService();
  await messagingService.initialize();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(MoodEntryAdapter());
  Hive.registerAdapter(JournalEntryAdapter());
  Hive.registerAdapter(SymptomLogAdapter());
  Hive.registerAdapter(AppointmentAdapter());
  Hive.registerAdapter(AppointmentTypeAdapter());

  // Open all boxes
  final box = await Hive.openBox('sakhi_storage');
  final moodBox = await Hive.openBox<MoodEntry>(moodBoxName);
  final journalBox = await Hive.openBox<JournalEntry>(journalBoxName);
  final symptomBox = await Hive.openBox<SymptomLog>(symptomBoxName);
  final appointmentBox = await Hive.openBox<Appointment>(appointmentBoxName);

  runApp(
    ProviderScope(
      overrides: [
        hiveBoxProvider.overrideWithValue(box),
        themeModeProvider.overrideWith((ref) => ThemeModeNotifier(box)),
        // Add accessibility service provider override if needed or just let it init likely fine
        moodBoxProvider.overrideWithValue(moodBox),
        journalBoxProvider.overrideWithValue(journalBox),
        symptomBoxProvider.overrideWithValue(symptomBox),
        appointmentBoxProvider.overrideWithValue(appointmentBox),
      ],
      child: const SakhiApp(),
    ),
  );
}

class SakhiApp extends ConsumerWidget {
  const SakhiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final accessibility = ref.watch(accessibilityServiceProvider);

    // Determine theme based on accessibility settings
    final lightTheme = AppTheme.lightTheme;
    final darkTheme = AppTheme.darkTheme;
    final highContrast = HighContrastTheme.theme;

    // Apply font scaling
    final textScale = accessibility.fontScaleFactor;

    return MaterialApp.router(
      title: 'Sakhi',
      debugShowCheckedModeBanner: false,
      // If high contrast is enabled, use it for both light/dark modes (or map accordingly)
      theme: accessibility.highContrast ? highContrast : lightTheme,
      darkTheme: accessibility.highContrast ? highContrast : darkTheme,
      themeMode: themeMode,
      locale: Locale(locale),
      supportedLocales: const [
        Locale('en'), // English
        Locale('hi'), // Hindi
        Locale('mr'), // Marathi
        Locale('gu'), // Gujarati
        Locale('ta'), // Tamil
        Locale('te'), // Telugu
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        // Apply font scale globally
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        );
      },
    );
  }
}
