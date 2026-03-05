import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/mood_entry.dart';
import '../../data/mental_health_repository.dart';

/// Mood log screen - daily mood entry with emoji and notes
class MoodLogScreen extends ConsumerStatefulWidget {
  const MoodLogScreen({super.key});

  @override
  ConsumerState<MoodLogScreen> createState() => _MoodLogScreenState();
}

class _MoodLogScreenState extends ConsumerState<MoodLogScreen> {
  int? _selectedMood;
  final _noteController = TextEditingController();
  final List<String> _selectedFactors = [];

  final List<_MoodOption> _moods = [
    _MoodOption(value: 1, emoji: '😢', label: 'Bad', color: AppColors.moodBad),
    _MoodOption(value: 2, emoji: '😟', label: 'Low', color: AppColors.moodLow),
    _MoodOption(
      value: 3,
      emoji: '😐',
      label: 'Okay',
      color: AppColors.moodNeutral,
    ),
    _MoodOption(
      value: 4,
      emoji: '🙂',
      label: 'Good',
      color: AppColors.moodGood,
    ),
    _MoodOption(
      value: 5,
      emoji: '😊',
      label: 'Great',
      color: AppColors.moodGreat,
    ),
  ];

  // Culturally relevant stressors for Indian women (PRD FR-102)
  final List<_StressorCategory> _stressorCategories = [
    const _StressorCategory(
      name: 'Family',
      emoji: '👨‍👩‍👧',
      stressors: [
        'In-laws expectations',
        'Parents\' expectations',
        'Spouse issues',
        'Sibling conflicts',
        'Household duties',
      ],
    ),
    const _StressorCategory(
      name: 'Work',
      emoji: '💼',
      stressors: [
        'Office stress',
        'Work-life balance',
        'Job insecurity',
        'Long commute',
        'Career pressure',
      ],
    ),
    const _StressorCategory(
      name: 'Social',
      emoji: '🗣️',
      stressors: [
        'Marriage pressure',
        'Body comments',
        'Social comparison',
        'Loneliness',
        'Festival obligations',
      ],
    ),
    const _StressorCategory(
      name: 'Self',
      emoji: '🧘',
      stressors: [
        'Health anxiety',
        'Self-care guilt',
        'Weight concerns',
        'Sleep issues',
        'Financial stress',
      ],
    ),
    const _StressorCategory(
      name: 'Cycle',
      emoji: '🌸',
      stressors: [
        'PMS symptoms',
        'Cramps & pain',
        'Hormonal mood swings',
        'Period fatigue',
        'Cycle anxiety',
      ],
    ),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveMood() async {
    if (_selectedMood == null) return;

    final entry = MoodEntry(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      moodValue: _selectedMood!,
      factors: _selectedFactors,
      note: _noteController.text.isNotEmpty ? _noteController.text : null,
    );

    await ref.read(mentalHealthRepositoryProvider).saveMood(entry);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mood saved!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go('/mental');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/mental'),
        ),
        title: const Text('Log Mood'),
        actions: [
          TextButton(
            onPressed: _selectedMood != null ? _saveMood : null,
            child: Text(
              'Save',
              style: TextStyle(
                color: _selectedMood != null
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Today, ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Mood question
            Text(
              'How are you feeling right now?',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Mood selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _moods.map((mood) {
                final isSelected = _selectedMood == mood.value;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = mood.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? mood.color.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? mood.color : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          mood.emoji,
                          style: TextStyle(fontSize: isSelected ? 40 : 32),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mood.label,
                          style: TextStyle(
                            color: isSelected
                                ? mood.color
                                : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : null,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Culturally relevant stressors (PRD FR-102)
            Text(
              'What\'s affecting your mood?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ..._stressorCategories.map((category) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Text(category.emoji,
                        style: const TextStyle(fontSize: 20)),
                    title: Text(category.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: category.stressors.map((stressor) {
                          final isSelected =
                              _selectedFactors.contains(stressor);
                          return FilterChip(
                            label: Text(stressor,
                                style: const TextStyle(fontSize: 12)),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                if (isSelected) {
                                  _selectedFactors.remove(stressor);
                                } else {
                                  _selectedFactors.add(stressor);
                                }
                              });
                            },
                            selectedColor:
                                AppColors.fertility.withValues(alpha: 0.2),
                            checkmarkColor: AppColors.fertility,
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 32),

            // Notes
            Text(
              'Add a note (optional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'What\'s on your mind?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _selectedMood != null ? _saveMood : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedMood != null
                    ? _moods.firstWhere((m) => m.value == _selectedMood).color
                    : AppColors.textSecondary,
              ),
              child: const Text('Save Mood'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodOption {
  final int value;
  final String emoji;
  final String label;
  final Color color;

  _MoodOption({
    required this.value,
    required this.emoji,
    required this.label,
    required this.color,
  });
}

class _StressorCategory {
  final String name;
  final String emoji;
  final List<String> stressors;

  const _StressorCategory({
    required this.name,
    required this.emoji,
    required this.stressors,
  });
}
