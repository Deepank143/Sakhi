import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/celebration_effects.dart';
import '../../domain/cycle_calculator.dart';
import '../../data/indian_festivals.dart';

/// Calendar screen for logging periods
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);

    CycleCalculator? calculator;
    if (profile.lastPeriodDate != null) {
      calculator = CycleCalculator(
        lastPeriodDate: profile.lastPeriodDate!,
        cycleLength: profile.cycleLength,
        periodLength: profile.periodLength,
        hasIrregularCycle: profile.hasIrregularCycle,
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Cycle Calendar'),
      ),
      body: Column(
        children: [
          // Legend
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _LegendItem(color: AppColors.period, label: 'Period'),
                _LegendItem(color: AppColors.fertility, label: 'Fertile'),
                _LegendItem(color: AppColors.ovulation, label: 'Ovulation'),
                _LegendItem(
                    color: AppColors.secondary, label: 'Festival', emoji: '🎉'),
              ],
            ),
          ),

          // Calendar
          TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 365)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            rangeStartDay: _rangeStart,
            rangeEndDay: _rangeEnd,
            rangeSelectionMode: RangeSelectionMode.toggledOn,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
                _rangeStart = null;
                _rangeEnd = null;
              });
            },
            onRangeSelected: (start, end, focusedDay) {
              setState(() {
                _selectedDay = null;
                _focusedDay = focusedDay;
                _rangeStart = start;
                _rangeEnd = end;
              });
            },
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                return _buildDayCell(context, day, calculator);
              },
              todayBuilder: (context, day, focusedDay) {
                return _buildDayCell(context, day, calculator, isToday: true);
              },
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              weekendTextStyle: const TextStyle(color: AppColors.textPrimary),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              rangeStartDecoration: const BoxDecoration(
                color: AppColors.period,
                shape: BoxShape.circle,
              ),
              rangeEndDecoration: const BoxDecoration(
                color: AppColors.period,
                shape: BoxShape.circle,
              ),
              rangeHighlightColor: AppColors.period.withValues(alpha: 0.2),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonDecoration: BoxDecoration(
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const Divider(),

          // Log period button
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_rangeStart != null) ...[
                  Text(
                    'Selected: ${_formatDateRange(_rangeStart!, _rangeEnd)}',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _logPeriod(context, ref),
                    icon: const Icon(Icons.water_drop),
                    label: const Text('Log Period'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.period,
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.info),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Select a date range to log your period',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    CycleCalculator? calculator, {
    bool isToday = false,
  }) {
    Color? bgColor;
    Color textColor = AppColors.textPrimary;
    final festival = FestivalService.getFestivalOnDate(day);

    if (calculator != null) {
      if (calculator.isPeriodDay(day)) {
        bgColor = AppColors.period.withValues(alpha: 0.3);
        textColor = AppColors.period;
      } else if (isSameDay(day, calculator.getOvulationDate())) {
        bgColor = AppColors.ovulation.withValues(alpha: 0.3);
        textColor = AppColors.ovulation;
      } else if (calculator.isInFertileWindow(day)) {
        bgColor = AppColors.fertility.withValues(alpha: 0.3);
        textColor = AppColors.fertility;
      }
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: isToday ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: isToday ? FontWeight.bold : null,
            ),
          ),
          // Festival indicator
          if (festival != null)
            Positioned(
              bottom: 0,
              child: Text(
                festival.emoji,
                style: const TextStyle(fontSize: 8),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime? end) {
    final startStr = '${start.day}/${start.month}';
    if (end == null || isSameDay(start, end)) {
      return startStr;
    }
    return '$startStr - ${end.day}/${end.month}';
  }

  void _logPeriod(BuildContext context, WidgetRef ref) {
    if (_rangeStart == null) return;

    final periodLength =
        _rangeEnd != null ? _rangeEnd!.difference(_rangeStart!).inDays + 1 : 1;

    ref.read(userProfileProvider.notifier).updateCycleInfo(
          lastPeriodDate: _rangeStart,
          periodLength: periodLength,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Period logged successfully!'),
        backgroundColor: AppColors.success,
      ),
    );

    // Celebration effect on successful log
    CelebrationEffects.showConfetti(context);

    context.go('/home');
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String? emoji;

  const _LegendItem({required this.color, required this.label, this.emoji});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emoji != null)
          Text(emoji!, style: const TextStyle(fontSize: 10))
        else
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: 3),
        Text(label,
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10)),
      ],
    );
  }
}
