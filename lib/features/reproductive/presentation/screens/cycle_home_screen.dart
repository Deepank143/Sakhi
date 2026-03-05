import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';
import '../../domain/cycle_calculator.dart';
import '../../data/indian_festivals.dart';
import '../widgets/cycle_dial_widget.dart';
import '../widgets/prediction_confidence_card.dart';

/// Cycle home screen - main dashboard for reproductive health
class CycleHomeScreen extends ConsumerWidget {
  const CycleHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);

    if (profile.lastPeriodDate == null) {
      return _NoCycleDataView();
    }

    final calculator = CycleCalculator(
      lastPeriodDate: profile.lastPeriodDate!,
      cycleLength: profile.cycleLength,
      periodLength: profile.periodLength,
      hasIrregularCycle: profile.hasIrregularCycle,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cycle Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cycle visualization dial
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardColor,
                  boxShadow: AppStyles.neumorphicLight(
                    intensity: 0.6,
                    offset: 12,
                  ),
                ),
                child: Semantics(
                  label:
                      'Cycle Status Dial. Day ${calculator.currentCycleDay} of ${calculator.cycleLength}. Phase: ${calculator.currentPhase.name}',
                  hint: 'Double tap for more details',
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: CycleDialWidget(
                      calculator: calculator,
                      size: MediaQuery.of(context).size.width * 0.70,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // PCOS warning if applicable
            if (profile.hasIrregularCycle && calculator.daysLate > 0) ...[
              _LateWarningCard(daysLate: calculator.daysLate),
              const SizedBox(height: 16),
            ],

            // Doctor alert if cycle too long
            if (calculator.shouldConsultDoctor) ...[
              _DoctorAlertCard(),
              const SizedBox(height: 16),
            ],

            // Quick actions
            _QuickActionsRow(),
            const SizedBox(height: 24),

            // AI Prediction Card (PRD Enhancement)
            const PredictionConfidenceCard(),
            const SizedBox(height: 24),

            // Upcoming dates
            Text('Upcoming', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),

            _UpcomingDateCard(
              icon: Icons.favorite,
              title: 'Fertile Window',
              date: calculator.getFertileWindowStart(),
              endDate: calculator.getFertileWindowEnd(), // Display full range
              daysAway: calculator
                  .getFertileWindowStart()
                  .difference(DateTime.now())
                  .inDays,
              color: AppColors.fertility,
            ),
            const SizedBox(height: 8),
            _UpcomingDateCard(
              icon: Icons.egg,
              title: 'Ovulation Day',
              date: calculator.getOvulationDate(),
              daysAway: calculator
                  .getOvulationDate()
                  .difference(DateTime.now())
                  .inDays,
              color: AppColors.ovulation,
            ),
            const SizedBox(height: 24),

            // Upcoming Festivals (PRD FR-002)
            _UpcomingFestivalsSection(calculator: calculator),
          ],
        ),
      ),
    );
  }
}

class _NoCycleDataView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sakhi')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_today,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No cycle data yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Log your first period to get started',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go('/reproductive/calendar'),
              icon: const Icon(Icons.add),
              label: const Text('Log Period'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LateWarningCard extends StatelessWidget {
  final int daysLate;

  const _LateWarningCard({required this.daysLate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: 16,
      ).copyWith(
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$daysLate days late from expected',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: AppColors.warning),
                ),
                Text(
                  'This is normal with PCOS. Track your symptoms.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorAlertCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: AppColors.error.withValues(alpha: 0.1),
        borderRadius: 16,
      ).copyWith(
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.medical_services, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consider consulting a doctor',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: AppColors.error),
                ),
                Text(
                  'Your cycle is over 45 days. Please consult a healthcare provider.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.water_drop,
            label: 'Log Period',
            color: AppColors.period,
            onTap: () => context.go('/reproductive/calendar'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.note_add,
            label: 'Log Symptoms',
            color: AppColors.fertility,
            onTap: () => context.go('/reproductive/symptoms'),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingDateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final DateTime date;
  final DateTime? endDate; // Added optional end date
  final int daysAway;
  final Color color;

  const _UpcomingDateCard({
    required this.icon,
    required this.title,
    required this.date,
    this.endDate,
    required this.daysAway,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Format date string: "12 Oct" or "12-16 Oct"
    String dateString;
    if (endDate != null) {
      if (date.month == endDate!.month) {
        dateString = '${date.day} - ${endDate!.day} ${_getMonth(date.month)}';
      } else {
        dateString =
            '${date.day} ${_getMonth(date.month)} - ${endDate!.day} ${_getMonth(endDate!.month)}';
      }
    } else {
      dateString = '${date.day} ${_getMonth(date.month)} ${date.year}';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 16,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  dateString,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: _buildDaysAwayText(),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysAwayText() {
    // If it's a range (Active Window)
    if (endDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final startOnly = DateTime(date.year, date.month, date.day);
      final endOnly = DateTime(endDate!.year, endDate!.month, endDate!.day);

      // Check if we are currently IN the window
      if (!today.isBefore(startOnly) && !today.isAfter(endOnly)) {
        final daysLeft = endOnly.difference(today).inDays;
        return Text(
          daysLeft == 0 ? 'Ends today' : 'Ends in $daysLeft days',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        );
      }
    }

    // Default future logic
    return Text(
      daysAway == 0
          ? 'Today'
          : daysAway == 1
              ? 'Tomorrow'
              : 'in $daysAway days',
      style: TextStyle(color: color, fontWeight: FontWeight.w500),
    );
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}

/// Upcoming festivals section with cycle-aware tips
class _UpcomingFestivalsSection extends StatelessWidget {
  final CycleCalculator calculator;

  const _UpcomingFestivalsSection({required this.calculator});

  @override
  Widget build(BuildContext context) {
    final upcomingFestivals = FestivalService.getUpcomingFestivals(days: 45);

    if (upcomingFestivals.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('🎉', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text('Upcoming Festivals',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        ...upcomingFestivals.take(3).map((festival) {
          final daysAway = festival.date.difference(DateTime.now()).inDays;
          final cyclePhase = calculator.getCurrentPhaseForDate(festival.date);
          final tip = FestivalService.getCycleTip(festival, cyclePhase);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _FestivalCard(
              festival: festival,
              daysAway: daysAway,
              cyclePhase: cyclePhase,
              tip: tip,
            ),
          );
        }),
      ],
    );
  }
}

/// Individual festival card with cycle awareness
class _FestivalCard extends StatelessWidget {
  final IndianFestival festival;
  final int daysAway;
  final String cyclePhase;
  final String tip;

  const _FestivalCard({
    required this.festival,
    required this.daysAway,
    required this.cyclePhase,
    required this.tip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(festival.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      festival.name,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      festival.nameHindi,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  daysAway == 0
                      ? 'Today!'
                      : daysAway == 1
                          ? 'Tomorrow'
                          : 'in $daysAway days',
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getPhaseColor(cyclePhase).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getPhaseIcon(cyclePhase),
                  color: _getPhaseColor(cyclePhase),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getPhaseColor(cyclePhase),
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getPhaseColor(String phase) {
    switch (phase.toLowerCase()) {
      case 'period':
        return AppColors.period;
      case 'fertile':
      case 'ovulation':
        return AppColors.fertility;
      case 'luteal':
        return AppColors.secondary;
      default:
        return AppColors.accent;
    }
  }

  IconData _getPhaseIcon(String phase) {
    switch (phase.toLowerCase()) {
      case 'period':
        return Icons.water_drop;
      case 'fertile':
      case 'ovulation':
        return Icons.favorite;
      case 'luteal':
        return Icons.bedtime;
      default:
        return Icons.tips_and_updates;
    }
  }
}
