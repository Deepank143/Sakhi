import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';

/// Notifications preferences screen - final onboarding step
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _periodReminders = true;
  bool _fertilityAlerts = true;
  bool _moodCheckIn = true;
  bool _pregnancyTips = true;

  void _onComplete() {
    // Save notification preferences (will persist through UserProfile)
    // In a production app, you would store these in a separate NotificationPreferences model
    // For now, we complete onboarding which triggers persistence
    ref.read(userProfileProvider.notifier).completeOnboarding();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final selectedGoals = ref.watch(userProfileProvider).selectedGoals;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/goals'),
        ),
        title: const Text('Notifications'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              const LinearProgressIndicator(
                value: 1.0,
                backgroundColor: AppColors.divider,
                color: AppColors.primary,
              ),
              const SizedBox(height: 32),

              const Icon(
                Icons.notifications_active,
                size: 64,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),

              Text(
                'Stay Informed',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose what reminders you\'d like to receive',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Notification toggles based on selected goals
              if (selectedGoals.contains('reproductive')) ...[
                _NotificationToggle(
                  title: 'Period Reminders',
                  subtitle: 'Get notified before your period starts',
                  icon: Icons.event,
                  value: _periodReminders,
                  onChanged: (value) {
                    setState(() => _periodReminders = value);
                  },
                ),
                const SizedBox(height: 12),
                _NotificationToggle(
                  title: 'Fertility Alerts',
                  subtitle: 'Know when you\'re in your fertile window',
                  icon: Icons.favorite_border,
                  value: _fertilityAlerts,
                  onChanged: (value) {
                    setState(() => _fertilityAlerts = value);
                  },
                ),
                const SizedBox(height: 12),
              ],

              if (selectedGoals.contains('mental')) ...[
                _NotificationToggle(
                  title: 'Daily Mood Check-in',
                  subtitle: 'Reminder to log how you\'re feeling',
                  icon: Icons.emoji_emotions,
                  value: _moodCheckIn,
                  onChanged: (value) {
                    setState(() => _moodCheckIn = value);
                  },
                ),
                const SizedBox(height: 12),
              ],

              if (selectedGoals.contains('pregnancy')) ...[
                _NotificationToggle(
                  title: 'Pregnancy Tips',
                  subtitle: 'Daily tips for your pregnancy journey',
                  icon: Icons.child_care,
                  value: _pregnancyTips,
                  onChanged: (value) {
                    setState(() => _pregnancyTips = value);
                  },
                ),
              ],

              const Spacer(),

              ElevatedButton(
                onPressed: _onComplete,
                child: const Text('Get Started'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  // Disable all notifications
                  setState(() {
                    _periodReminders = false;
                    _fertilityAlerts = false;
                    _moodCheckIn = false;
                    _pregnancyTips = false;
                  });
                  _onComplete();
                },
                child: const Text(
                  'Skip for now',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationToggle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationToggle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 12,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
