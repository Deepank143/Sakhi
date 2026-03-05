import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';

/// Goals screen - select domains of interest
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final Set<String> _selectedGoals = {};

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _selectedGoals.addAll(profile.selectedGoals);
  }

  void _toggleGoal(String goal) {
    setState(() {
      if (_selectedGoals.contains(goal)) {
        _selectedGoals.remove(goal);
      } else {
        _selectedGoals.add(goal);
      }
    });
  }

  void _onContinue() {
    ref
        .read(userProfileProvider.notifier)
        .setSelectedGoals(_selectedGoals.toList());
    context.go('/onboarding/notifications');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/consent'),
        ),
        title: const Text('Your Goals'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              const LinearProgressIndicator(
                value: 0.8,
                backgroundColor: AppColors.divider,
                valueColor: AlwaysStoppedAnimation(AppColors.primary),
              ),
              const SizedBox(height: 32),

              Text(
                'What would you like to track?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Select all that apply',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Goal cards
              _GoalCard(
                title: 'Reproductive Health',
                subtitle: 'Period tracking, fertility, symptoms',
                icon: Icons.favorite,
                color: AppColors.period,
                isSelected: _selectedGoals.contains('reproductive'),
                onTap: () => _toggleGoal('reproductive'),
              ),
              const SizedBox(height: 16),

              _GoalCard(
                title: 'Mental Wellness',
                subtitle: 'Mood tracking, journaling, resources',
                icon: Icons.psychology,
                color: AppColors.fertility,
                isSelected: _selectedGoals.contains('mental'),
                onTap: () => _toggleGoal('mental'),
              ),
              const SizedBox(height: 16),

              _GoalCard(
                title: 'Pregnancy Support',
                subtitle: 'Week-by-week guidance, tips',
                icon: Icons.child_care,
                color: AppColors.pregnancy,
                isSelected: _selectedGoals.contains('pregnancy'),
                onTap: () => _toggleGoal('pregnancy'),
              ),

              const Spacer(),

              ElevatedButton(
                onPressed: _selectedGoals.isNotEmpty ? _onContinue : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: isSelected
            ? AppStyles.neumorphicPressed(
                backgroundColor: color.withValues(alpha: 0.1),
                borderRadius: 20,
              ).copyWith(
                border:
                    Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
              )
            : BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppStyles.neumorphicLight(
                  intensity: 0.7,
                  offset: 5,
                ),
                border: Border.all(color: AppColors.divider),
              ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : AppColors.divider,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : const SizedBox(width: 16, height: 16),
            ),
          ],
        ),
      ),
    );
  }
}
