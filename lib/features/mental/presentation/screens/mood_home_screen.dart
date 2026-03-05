import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';
import '../../data/mood_entry.dart';
import '../../data/mental_health_repository.dart';

/// Mood home screen - main dashboard for mental health
/// Mood home screen - main dashboard for mental health
class MoodHomeScreen extends ConsumerStatefulWidget {
  const MoodHomeScreen({super.key});

  @override
  ConsumerState<MoodHomeScreen> createState() => _MoodHomeScreenState();
}

class _MoodHomeScreenState extends ConsumerState<MoodHomeScreen> {
  int _selectedDayIndex = 6; // Default to today (Sunday index in 0-6 range)

  @override
  Widget build(BuildContext context) {
    final moodEntriesAsync = ref.watch(moodEntriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mental Wellness')),
      body: moodEntriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading data: $err')),
        data: (entries) {
          final weeklyData = _processWeeklyData(entries);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Today's mood prompt
                _MoodPromptCard(onTap: () => context.go('/mental/log')),
                const SizedBox(height: 24),

                // Weekly mood overview
                Text('This Week',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _WeeklyMoodChart(
                  data: weeklyData,
                  selectedIndex: _selectedDayIndex,
                  onDaySelected: (index) {
                    setState(() {
                      _selectedDayIndex = index;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Selected Day Insight
                if (_selectedDayIndex != -1 &&
                    _selectedDayIndex < weeklyData.length)
                  _DailyInsightCard(
                    data: weeklyData[_selectedDayIndex],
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
                        icon: Icons.book,
                        title: 'Journal',
                        color: AppColors.fertility,
                        onTap: () => context.go('/mental/journal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.self_improvement,
                        title: 'Resources',
                        color: AppColors.pregnancy,
                        onTap: () => context.go('/mental/resources'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent entries
                Text('Recent Logs',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _RecentMoodList(entries: entries),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/mental/log'),
        backgroundColor: AppColors.fertility,
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Map<String, dynamic>> _processWeeklyData(List<MoodEntry> entries) {
    // Generate last 7 days including today
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Find the start of the "week" for display.
    // Let's just show the last 7 days ending today.

    // Create a map of date -> entry for quick lookup
    final entryMap = <DateTime, MoodEntry>{};
    for (var entry in entries) {
      final date = DateTime(
          entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      // If multiple entries, take the latest one (since sorted desc)
      if (!entryMap.containsKey(date)) {
        entryMap[date] = entry;
      }
    }

    // We want to show a fixed 7-day view.
    // Option 1: Last 7 days.
    // Option 2: Current week (Mon-Sun).
    // The previous mock data was Mon-Sun. Let's stick to Mon-Sun relative to today.
    // Actually, simply showing the last 7 days is often better for personal tracking.
    // But let's try to match the mock data structure: Mon-Sun.

    // Find the most recent Monday (or go back to usage of simple day names)
    // Let's implement dynamic last 7 days approach for robustness.

    List<Map<String, dynamic>> results = [];

    // Start from 6 days ago up to today
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final entry = entryMap[date];
      final dayName = _getDayName(date.weekday);

      results.add({
        'day': dayName,
        'mood': entry?.moodValue ?? 0,
        'note': entry?.note ?? (entry != null ? 'Mood logged' : 'No log yet'),
        'timestamp': date,
      });
    }

    return results;
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1]; // weekday is 1-7
  }
}

class _MoodPromptCard extends StatelessWidget {
  final VoidCallback onTap;

  const _MoodPromptCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppStyles.heroGradient(
            primaryColor: AppColors.secondary, // Saffron
            secondaryColor: AppColors.primary, // Deep Pink
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppStyles.neumorphicLight(intensity: 0.4, offset: 8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'How are you feeling today?',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MoodEmoji(emoji: '😢', label: 'Heavy'),
                _MoodEmoji(emoji: '😟', label: 'Low Energy'),
                _MoodEmoji(emoji: '😐', label: 'Meh'),
                _MoodEmoji(emoji: '😊', label: 'Chai Time ☕'),
                _MoodEmoji(emoji: '✨', label: 'Radiant'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodEmoji extends StatelessWidget {
  final String emoji;
  final String label;

  const _MoodEmoji({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

class _WeeklyMoodChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final int selectedIndex;
  final ValueChanged<int> onDaySelected;

  const _WeeklyMoodChart({
    required this.data,
    required this.selectedIndex,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 24,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(data.length, (index) {
          final item = data[index];
          final mood = item['mood'] as int;
          final isSelected = index == selectedIndex;

          return GestureDetector(
            onTap: () => onDaySelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _getMoodColor(mood).withValues(alpha: 0.2)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: _getMoodColor(mood), width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        _getMoodEmoji(mood),
                        style: TextStyle(
                          fontSize: isSelected ? 22 : 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['day'],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                  ),
                  if (isSelected)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Color _getMoodColor(int mood) {
    switch (mood) {
      case 1:
        return AppColors.moodBad;
      case 2:
        return AppColors.moodLow;
      case 3:
        return AppColors.moodNeutral;
      case 4:
        return AppColors.moodGood;
      case 5:
        return AppColors.moodGreat;
      default:
        return AppColors.divider;
    }
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😢';
      case 2:
        return '😟';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😊';
      default:
        return '·';
    }
  }
}

class _DailyInsightCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _DailyInsightCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final mood = data['mood'] as int;
    final note = data['note'] as String;

    if (mood == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyles.glassmorphism(
          color: _getMoodColor(mood), opacity: 0.1, borderRadius: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Text(
              _getMoodEmoji(mood),
              style: const TextStyle(fontSize: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${data['day']} Insight',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getMoodColor(int mood) {
    switch (mood) {
      case 1:
        return AppColors.moodBad;
      case 2:
        return AppColors.moodLow;
      case 3:
        return AppColors.moodNeutral;
      case 4:
        return AppColors.moodGood;
      case 5:
        return AppColors.moodGreat;
      default:
        return AppColors.divider;
    }
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😢';
      case 2:
        return '😟';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😊';
      default:
        return '·';
    }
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
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentMoodList extends StatelessWidget {
  final List<MoodEntry> entries;

  const _RecentMoodList({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'No mood logs yet.\nStart tracking how you feel!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ),
      );
    }

    // Show only last 5 entries
    final recentEntries = entries.take(5).toList();

    return Column(
      children: recentEntries.map((entry) {
        return _MoodLogTile(
          date: _formatDate(entry.timestamp),
          mood: entry.moodValue,
          note: entry.note ?? 'Mood logged',
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDate = DateTime(date.year, date.month, date.day);

    if (entryDate == today) {
      return 'Today';
    } else if (entryDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}

class _MoodLogTile extends StatelessWidget {
  final String date;
  final int mood;
  final String note;

  const _MoodLogTile({
    required this.date,
    required this.mood,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.elevatedCard(
        backgroundColor: Theme.of(context).cardColor,
        borderRadius: 12,
      ),
      child: Row(
        children: [
          Text(
            mood == 1
                ? '😢'
                : mood == 2
                    ? '😟'
                    : mood == 3
                        ? '😐'
                        : mood == 4
                            ? '🙂'
                            : '😊',
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  note,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
