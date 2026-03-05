import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:meta_seo/meta_seo.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../widgets/lotus_animation.dart';
import '../../features/onboarding/presentation/screens/language_screen.dart';
import '../../features/onboarding/presentation/screens/profile_setup_screen.dart';
import '../../features/onboarding/presentation/screens/cycle_info_screen.dart';
import '../../features/onboarding/presentation/screens/consent_screen.dart';
import '../../features/onboarding/presentation/screens/goals_screen.dart';
import '../../features/onboarding/presentation/screens/notifications_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/reproductive/presentation/screens/cycle_home_screen.dart';
import '../../features/reproductive/presentation/screens/calendar_screen.dart';
import '../../features/reproductive/presentation/screens/symptom_log_screen.dart';
import '../../features/mental/presentation/screens/mood_home_screen.dart';
import '../../features/mental/presentation/screens/mood_log_screen.dart';
import '../../features/mental/presentation/screens/journal_screen.dart';
import '../../features/mental/presentation/screens/resources_screen.dart';
import '../../features/pregnancy/presentation/screens/pregnancy_home_screen.dart';
import '../../features/pregnancy/presentation/screens/tips_screen.dart';
import '../../features/medical/presentation/screens/medical_screen.dart';
import '../../features/pregnancy/presentation/screens/appointments_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/support_screen.dart';
import '../../features/community/presentation/screens/community_home_screen.dart';
import '../../features/community/presentation/screens/topic_feed_screen.dart';
import '../../features/community/presentation/screens/create_post_screen.dart';
import '../../features/community/presentation/screens/post_detail_screen.dart';
import '../../features/community/data/community_models.dart';
import '../../shared/providers/user_provider.dart';
import 'page_transitions.dart';

/// Listenable that notifies when onboarding status changes
class OnboardingStateNotifier extends ChangeNotifier {
  bool _isOnboarded = false;

  bool get isOnboarded => _isOnboarded;

  void update(bool value) {
    if (_isOnboarded != value) {
      _isOnboarded = value;
      notifyListeners();
    }
  }
}

final onboardingNotifierProvider = Provider<OnboardingStateNotifier>((ref) {
  final notifier = OnboardingStateNotifier();

  // Listen to user profile changes and update the notifier
  ref.listen<bool>(isOnboardedProvider, (_, isOnboarded) {
    notifier.update(isOnboarded);
  });

  // Set initial value
  notifier.update(ref.read(isOnboardedProvider));

  return notifier;
});

/// Firebase Analytics provider — single shared instance
final analyticsProvider = Provider<FirebaseAnalytics>((ref) {
  return FirebaseAnalytics.instance;
});

final routerProvider = Provider<GoRouter>((ref) {
  final onboardingNotifier = ref.watch(onboardingNotifierProvider);
  final analytics = ref.watch(analyticsProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: onboardingNotifier,
    observers: [
      FirebaseAnalyticsObserver(analytics: analytics),
    ],
    redirect: (context, state) {
      final isOnboarded = onboardingNotifier.isOnboarded;
      final isOnboardingRoute = state.uri.path.startsWith('/onboarding');
      final isSplash = state.uri.path == '/';

      // If not onboarded and not on onboarding route, redirect to onboarding
      if (!isOnboarded && !isOnboardingRoute && !isSplash) {
        return '/onboarding/language';
      }

      // If onboarded and still on an onboarding route, redirect to home
      if (isOnboarded && isOnboardingRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Splash/initial route
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

      // Onboarding routes
      GoRoute(
        path: '/onboarding/language',
        name: 'language',
        pageBuilder: (context, state) => AppPageTransitions.fade(
          child: const LanguageScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/onboarding/profile',
        name: 'profile-setup',
        pageBuilder: (context, state) => AppPageTransitions.slideRight(
          child: const ProfileSetupScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/onboarding/cycle',
        name: 'cycle-info',
        pageBuilder: (context, state) => AppPageTransitions.slideRight(
          child: const CycleInfoScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/onboarding/consent',
        name: 'consent',
        pageBuilder: (context, state) => AppPageTransitions.slideRight(
          child: const ConsentScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/onboarding/goals',
        name: 'goals',
        pageBuilder: (context, state) => AppPageTransitions.slideRight(
          child: const GoalsScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/onboarding/notifications',
        name: 'notifications-setup',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Main app routes with shell for bottom nav
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          // Community
          GoRoute(
            path: '/community',
            name: 'community',
            builder: (context, state) {
              _updateSeo('Community - Sakhi',
                  'Join the conversation in our safe, supportive women\'s community.');
              return const CommunityHomeScreen();
            },
          ),
          GoRoute(
            path: '/community/topic/:id',
            name: 'topic-feed',
            builder: (context, state) {
              final topic = state.extra as ForumTopic?;
              if (topic == null) {
                // Deep-linked without payload — redirect to community home
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => context.go('/community'),
                );
                return const CommunityHomeScreen();
              }
              _updateSeo('${topic.title} - Sakhi Community', topic.description);
              return TopicFeedScreen(topic: topic);
            },
          ),
          GoRoute(
            path: '/community/create/:id',
            name: 'create-post',
            builder: (context, state) {
              final topic = state.extra as ForumTopic?;
              if (topic == null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => context.go('/community'),
                );
                return const CommunityHomeScreen();
              }
              return CreatePostScreen(topic: topic);
            },
          ),
          GoRoute(
            path: '/community/post/:id',
            name: 'post-detail',
            builder: (context, state) {
              final post = state.extra as ForumPost?;
              if (post == null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => context.go('/community'),
                );
                return const CommunityHomeScreen();
              }
              _updateSeo(
                  '${post.title} - Sakhi Community',
                  post.body.length > 150
                      ? '${post.body.substring(0, 150)}...'
                      : post.body);
              return PostDetailScreen(post: post);
            },
          ),

          // Reproductive Health
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) {
              _updateSeo('Home - Sakhi',
                  'Track your cycle, symptoms, and wellness with Sakhi.');
              return const CycleHomeScreen();
            },
          ),
          GoRoute(
            path: '/reproductive/calendar',
            name: 'calendar',
            builder: (context, state) => const CalendarScreen(),
          ),
          GoRoute(
            path: '/reproductive/symptoms',
            name: 'symptoms',
            builder: (context, state) => const SymptomLogScreen(),
          ),

          // Mental Health
          GoRoute(
            path: '/mental',
            name: 'mental',
            builder: (context, state) {
              _updateSeo('Mental Wellness - Sakhi',
                  'Mood tracking, journaling, and mental health resources.');
              return const MoodHomeScreen();
            },
          ),
          GoRoute(
            path: '/mental/log',
            name: 'mood-log',
            builder: (context, state) => const MoodLogScreen(),
          ),
          GoRoute(
            path: '/mental/journal',
            name: 'journal',
            builder: (context, state) => const JournalScreen(),
          ),
          GoRoute(
            path: '/mental/resources',
            name: 'resources',
            builder: (context, state) => const ResourcesScreen(),
          ),

          // Pregnancy
          GoRoute(
            path: '/pregnancy',
            name: 'pregnancy',
            builder: (context, state) {
              _updateSeo('Pregnancy Care - Sakhi',
                  'Weekly tips, appointment tracking, and pregnancy guidance.');
              return const PregnancyHomeScreen();
            },
          ),
          GoRoute(
            path: '/pregnancy/tips',
            name: 'tips',
            builder: (context, state) => const TipsScreen(),
          ),
          GoRoute(
            path: '/pregnancy/appointments',
            name: 'appointments',
            builder: (context, state) => const AppointmentsScreen(),
          ),
          // Medical Stub
          GoRoute(
            path: '/medical',
            name: 'medical',
            builder: (context, state) {
              _updateSeo('Medical & Telehealth - Sakhi');
              return const MedicalScreen();
            },
          ),

          // Profile
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) {
              _updateSeo('My Profile - Sakhi');
              return const ProfileScreen();
            },
          ),
          GoRoute(
            path: '/profile/edit',
            name: 'edit-profile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: '/profile/support',
            name: 'support',
            builder: (context, state) => const SupportScreen(),
          ),
        ],
      ),
    ],
  );
});

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    final container = ProviderScope.containerOf(context);
    final onboardingNotifier = container.read(onboardingNotifierProvider);

    // Run minimum display time and data readiness in parallel.
    // Navigation happens only when BOTH are done.
    await Future.wait([
      // Minimum animation display time (prevents flash of splash)
      Future.delayed(const Duration(milliseconds: 2000)),
      // Real readiness: wait for the provider to settle its first value
      Future.microtask(() => container.read(isOnboardedProvider)),
    ]);

    if (!mounted) return;

    if (onboardingNotifier.isOnboarded) {
      context.go('/home');
    } else {
      context.go('/onboarding/language');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LotusLoadingAnimation(size: 120),
            const SizedBox(height: 24),
            Text(
              'Sakhi',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Health Companion',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

void _updateSeo(String title, [String? description]) {
  if (kIsWeb) {
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: title,
        primaryColor: 0xFFE91E63, // Primary pink
      ),
    );

    MetaSEO().author(author: 'Sakhi Team');
    MetaSEO().description(
        description: description ??
            'Sakhi is your companion for menstrual tracking, PCOS management, pregnancy care, and mental wellness.');
    MetaSEO().ogTitle(ogTitle: title);
    MetaSEO().ogDescription(
        ogDescription: description ?? 'Sakhi - Women\'s Health Companion');
  }
}
