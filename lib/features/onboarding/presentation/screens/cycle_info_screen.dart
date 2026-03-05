import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_constants.dart';

/// Cycle info screen - collect period and cycle data including PCOS/irregular
class CycleInfoScreen extends ConsumerStatefulWidget {
  const CycleInfoScreen({super.key});

  @override
  ConsumerState<CycleInfoScreen> createState() => _CycleInfoScreenState();
}

class _CycleInfoScreenState extends ConsumerState<CycleInfoScreen> {
  DateTime _lastPeriodDate = DateTime.now().subtract(const Duration(days: 14));
  int _cycleLength = AppConstants.defaultCycleLength;
  int _periodLength = AppConstants.defaultPeriodLength;
  bool _hasIrregularCycle = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    if (profile.lastPeriodDate != null) {
      _lastPeriodDate = profile.lastPeriodDate!;
    }
    _cycleLength = profile.cycleLength;
    _periodLength = profile.periodLength;
    _hasIrregularCycle = profile.hasIrregularCycle;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodDate,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
      helpText: 'When did your last period start?',
    );
    if (picked != null) {
      setState(() => _lastPeriodDate = picked);
    }
  }

  void _onContinue() {
    ref.read(userProfileProvider.notifier).updateCycleInfo(
          lastPeriodDate: _lastPeriodDate,
          cycleLength: _cycleLength,
          periodLength: _periodLength,
          hasIrregularCycle: _hasIrregularCycle,
        );
    context.go('/onboarding/consent');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/profile'),
        ),
        title: const Text('Cycle Information'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              const LinearProgressIndicator(
                value: 0.4,
                backgroundColor: AppColors.divider,
                valueColor: AlwaysStoppedAnimation(AppColors.primary),
              ),
              const SizedBox(height: 32),

              Text(
                'Your Menstrual Cycle',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Help us predict your cycle and fertile window',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Last period date
              Text(
                'When did your last period start?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppStyles.elevatedCard(
                    backgroundColor: Theme.of(context).cardColor,
                    borderRadius: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.calendar_today,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_lastPeriodDate.day}/${_lastPeriodDate.month}/${_lastPeriodDate.year}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.edit, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Cycle length
              Text(
                'Average cycle length',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'From start of one period to start of next',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppStyles.elevatedCard(
                  backgroundColor: Theme.of(context).cardColor,
                  borderRadius: 24,
                ),
                child: Column(
                  children: [
                    Text(
                      '$_cycleLength days',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor:
                            AppColors.primary.withValues(alpha: 0.2),
                        thumbColor: AppColors.primary,
                        overlayColor: AppColors.primary.withValues(alpha: 0.1),
                        trackHeight: 6,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 12),
                      ),
                      child: Slider(
                        value: _cycleLength.toDouble(),
                        min: 21,
                        max: 45,
                        divisions: 24,
                        label: '$_cycleLength',
                        onChanged: (value) {
                          setState(() {
                            _cycleLength = value.round();
                          });
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('21 days',
                            style: Theme.of(context).textTheme.bodySmall),
                        Text('45 days',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Period length
              Text(
                'Average period length',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppStyles.elevatedCard(
                  backgroundColor: Theme.of(context).cardColor,
                  borderRadius: 24,
                ),
                child: Column(
                  children: [
                    Text(
                      '$_periodLength days',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppColors.period,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.period,
                        inactiveTrackColor:
                            AppColors.period.withValues(alpha: 0.2),
                        thumbColor: AppColors.period,
                        overlayColor: AppColors.period.withValues(alpha: 0.1),
                        trackHeight: 6,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 12),
                      ),
                      child: Slider(
                        value: _periodLength.toDouble(),
                        min: 2,
                        max: 10,
                        divisions: 8,
                        label: '$_periodLength',
                        onChanged: (value) {
                          setState(() {
                            _periodLength = value.round();
                          });
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('2 days',
                            style: Theme.of(context).textTheme.bodySmall),
                        Text('10 days',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Irregular cycle toggle (PCOS/PCOD)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _hasIrregularCycle
                      ? AppColors.warning.withValues(alpha: 0.1)
                      : Theme.of(context).cardColor,
                  border: Border.all(
                    color: _hasIrregularCycle
                        ? AppColors.warning
                        : AppColors.divider,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'I have irregular cycles (PCOS/PCOD)',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'We\'ll track your cycle variance and alert you about delays',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _hasIrregularCycle,
                          onChanged: (value) {
                            setState(() => _hasIrregularCycle = value);
                          },
                          activeThumbColor: AppColors.warning,
                        ),
                      ],
                    ),
                    if (_hasIrregularCycle) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'We\'ll show you how late your period is from expected dates and alert if cycle exceeds 45 days.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 48),

              ElevatedButton(
                onPressed: _onContinue,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
