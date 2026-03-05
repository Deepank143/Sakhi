import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/providers/user_provider.dart';
import '../../data/pregnancy_tips.dart';
import '../../../../core/theme/cultural_icons.dart';

/// Pregnancy home screen - week-by-week dashboard
import '../../../../core/widgets/celebration_effects.dart';

/// Pregnancy home screen - week-by-week dashboard
class PregnancyHomeScreen extends ConsumerStatefulWidget {
  const PregnancyHomeScreen({super.key});

  @override
  ConsumerState<PregnancyHomeScreen> createState() =>
      _PregnancyHomeScreenState();
}

class _PregnancyHomeScreenState extends ConsumerState<PregnancyHomeScreen> {
  late DateTime _dueDate;
  late int _currentWeek;
  int _viewingWeek = 1;

  @override
  void initState() {
    super.initState();
    // Due date will be updated from provider in didChangeDependencies
    _dueDate =
        DateTime.now().add(const Duration(days: 182)); // Default ~26 weeks
    _updateWeekFromDueDate();

    // Check for milestones and trigger celebration
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if ([12, 28, 40].contains(_currentWeek)) {
        CelebrationEffects.showRangoli(context);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get due date from user profile if pregnancy goal is selected
    final userProfile = ref.read(userProfileProvider);
    if (userProfile.selectedGoals.contains('pregnancy')) {
      // Use lastPeriodDate to calculate due date (280 days from LMP)
      if (userProfile.lastPeriodDate != null) {
        _dueDate = userProfile.lastPeriodDate!.add(const Duration(days: 280));
        _updateWeekFromDueDate();
      }
    }
  }

  void _updateWeekFromDueDate() {
    final daysRemaining = _dueDate.difference(DateTime.now()).inDays;
    _currentWeek = ((280 - daysRemaining) / 7).ceil().clamp(1, 40);
    _viewingWeek = _currentWeek;
  }

  @override
  Widget build(BuildContext context) {
    // Determine if we are viewing the current actual week
    final isCurrentWeek = _viewingWeek == _currentWeek;

    // Get data for the viewing week
    final weekTip = PregnancyTips.getWeekTip(_viewingWeek);
    final daysRemaining = _dueDate.difference(DateTime.now()).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pregnancy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: 'Appointments',
            onPressed: () => context.go('/pregnancy/appointments'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Week Progress & Slider Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppStyles.heroGradient(
                  primaryColor: AppColors.pregnancy,
                  secondaryColor: AppColors.pregnancy.withValues(alpha: 0.7),
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppStyles.neumorphicLight(intensity: 0.3, offset: 6),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter:
                          MandalaPainter(color: Colors.white, opacity: 0.1),
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Week $_viewingWeek',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (!isCurrentWeek)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _viewingWeek = _currentWeek),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Return to Today',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isCurrentWeek
                            ? '$daysRemaining days until due date'
                            : 'Previewing Week $_viewingWeek',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9)),
                      ),
                      const SizedBox(height: 24),
                      // Interactive Slider
                      Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Colors.white,
                              inactiveTrackColor:
                                  Colors.white.withValues(alpha: 0.3),
                              thumbColor: Colors.white,
                              overlayColor: Colors.white.withValues(alpha: 0.1),
                              valueIndicatorColor: Colors.white,
                              valueIndicatorTextStyle:
                                  const TextStyle(color: AppColors.pregnancy),
                            ),
                            child: Slider(
                              value: _viewingWeek.toDouble(),
                              min: 1,
                              max: 40,
                              divisions: 39,
                              label: 'Week $_viewingWeek',
                              onChanged: (value) {
                                setState(() {
                                  _viewingWeek = value.round();
                                });
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('1',
                                    style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.7))),
                                Text('40',
                                    style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.7))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Baby size card (Dynamic)
            _BabySizeCard(
              week: _viewingWeek,
              size: weekTip.babySize,
              length: weekTip.babyLength,
              weight: weekTip.babyWeight,
            ),
            const SizedBox(height: 24),

            // This week's tips (Dynamic)
            Text(isCurrentWeek ? 'This Week' : 'Week $_viewingWeek Highlights',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.1,
                    child: CulturalIcons.kolam(
                        size: double.infinity, color: AppColors.pregnancy),
                  ),
                ),
                _WeekTipCard(tip: weekTip),
              ],
            ),
            const SizedBox(height: 24),

            // Quick actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.tips_and_updates,
                    title: 'Daily Tips',
                    color: AppColors.pregnancy,
                    onTap: () => context.go('/pregnancy/tips'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.event_note,
                    title: 'Appointments',
                    color: AppColors.fertility,
                    onTap: () => context.go('/pregnancy/appointments'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Upcoming milestones
            Text('Milestones', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _MilestoneList(
                currentWeek:
                    _currentWeek), // Milestones always show actual progress
          ],
        ),
      ),
    );
  }
}

class _BabySizeCard extends StatelessWidget {
  final int week;
  final String size;
  final String length;
  final String weight;

  const _BabySizeCard({
    required this.week,
    required this.size,
    required this.length,
    required this.weight,
  });

  // Map baby size names to appropriate emojis
  String _getSizeEmoji(String size) {
    // Indian Fruit/Veggie Context
    final sizeEmojis = {
      'Poppy seed': '🌰', // Rai/Mustard
      'Raspberry': '🫐', // Jamun
      'Lime': '🍋', // Nimbu
      'Avocado':
          '🥔', // Chikoo (using Potato as visual approx for brown round) or use Apple
      // Let's use specific replacements in logic below if needed, but for now map names
      'Apple': '🍎', // Seb
      'Banana': '🍌', // Kela
      'Corn on the cob': '🌽', // Bhutta
      'Eggplant': '🍆', // Baingan
      'Squash': '🎃', // Kaddu
      'Papaya':
          '🥭', // Papita (Mango emoji closest visual match for ripe papaya color)
      'Honeydew melon': '🍈', // Kharbooja
      'Watermelon': '🍉', // Tarbooz
      'Coconut': '🥥', // Nariyal
      'Cauliflower': '🥦', // Gobi
    };
    return sizeEmojis[size] ?? '👶';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 16,
      ),
      child: Column(
        children: [
          Text(_getSizeEmoji(size), style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Your baby is the size of a',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            size,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.pregnancy,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SizeInfo(label: 'Length', value: length),
              _SizeInfo(label: 'Weight', value: weight),
            ],
          ),
        ],
      ),
    );
  }
}

class _SizeInfo extends StatelessWidget {
  final String label;
  final String value;

  const _SizeInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

class _WeekTipCard extends StatelessWidget {
  final WeekTip tip;

  const _WeekTipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.glassmorphism(
        color: AppColors.pregnancy,
        opacity: 0.1,
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tips_and_updates, color: AppColors.pregnancy),
              const SizedBox(width: 8),
              Text(
                'Week ${tip.week} Highlights',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(tip.development, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          Text(
            '💡 Tip: ${tip.tip}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneList extends StatelessWidget {
  final int currentWeek;

  const _MilestoneList({required this.currentWeek});

  @override
  Widget build(BuildContext context) {
    final milestones = [
      _Milestone(week: 12, title: 'End of First Trimester', icon: '🎉'),
      _Milestone(week: 20, title: 'Anatomy Scan', icon: '🔬'),
      _Milestone(week: 24, title: 'Viability Week', icon: '💪'),
      _Milestone(week: 28, title: 'Third Trimester Begins', icon: '🦚'),
      _Milestone(week: 37, title: 'Full Term', icon: '✨'),
      _Milestone(week: 40, title: 'Due Date', icon: '👶'),
    ];

    return Column(
      children: milestones
          .map(
            (m) => _MilestoneTile(
              milestone: m,
              isCompleted: currentWeek >= m.week,
              isCurrent: currentWeek >= m.week - 1 && currentWeek < m.week,
            ),
          )
          .toList(),
    );
  }
}

class _Milestone {
  final int week;
  final String title;
  final String icon;

  _Milestone({required this.week, required this.title, required this.icon});
}

class _MilestoneTile extends StatelessWidget {
  final _Milestone milestone;
  final bool isCompleted;
  final bool isCurrent;

  const _MilestoneTile({
    required this.milestone,
    required this.isCompleted,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.pregnancy.withValues(alpha: 0.1)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.pregnancy : AppColors.divider,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          if (milestone.icon == '🦚')
            CulturalIcons.peacock(size: 32, color: AppColors.primary)
          else
            Text(milestone.icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  'Week ${milestone.week}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isCompleted)
            const Icon(Icons.check_circle, color: AppColors.pregnancy)
          else if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.pregnancy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Soon',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
