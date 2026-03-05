import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/symptom_log.dart';
import '../../data/reproductive_repository.dart';

/// Symptom log screen
class SymptomLogScreen extends ConsumerStatefulWidget {
  const SymptomLogScreen({super.key});

  @override
  ConsumerState<SymptomLogScreen> createState() => _SymptomLogScreenState();
}

class _SymptomLogScreenState extends ConsumerState<SymptomLogScreen> {
  final Set<String> _selectedSymptoms = {};
  String _notes = '';

  final List<_SymptomCategory> _categories = [
    _SymptomCategory(
      name: 'Pain',
      symptoms: ['Cramps', 'Headache', 'Back pain', 'Breast tenderness'],
      icon: Icons.healing,
    ),
    _SymptomCategory(
      name: 'Flow',
      symptoms: ['Light', 'Medium', 'Heavy', 'Spotting'],
      icon: Icons.water_drop,
    ),
    _SymptomCategory(
      name: 'Mood',
      symptoms: ['Happy', 'Sad', 'Anxious', 'Irritable', 'Calm'],
      icon: Icons.emoji_emotions,
    ),
    _SymptomCategory(
      name: 'Energy',
      symptoms: ['Energetic', 'Normal', 'Tired', 'Exhausted'],
      icon: Icons.battery_charging_full,
    ),
    _SymptomCategory(
      name: 'Other',
      symptoms: ['Bloating', 'Acne', 'Cravings', 'Insomnia', 'Nausea'],
      icon: Icons.more_horiz,
    ),
  ];

  void _toggleSymptom(String symptom) {
    setState(() {
      if (_selectedSymptoms.contains(symptom)) {
        _selectedSymptoms.remove(symptom);
      } else {
        _selectedSymptoms.add(symptom);
      }
    });
  }

  void _saveSymptoms() async {
    final log = SymptomLog(
      id: const Uuid().v4(),
      date: DateTime.now(),
      symptoms: _selectedSymptoms.toList(),
      notes: _notes.isNotEmpty ? _notes : null,
    );

    await ref.read(reproductiveRepositoryProvider).saveSymptomLog(log);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Symptoms logged!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Log Symptoms'),
        actions: [
          TextButton(
            onPressed: _selectedSymptoms.isNotEmpty ? _saveSymptoms : null,
            child: Text(
              'Save',
              style: TextStyle(
                color: _selectedSymptoms.isNotEmpty
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    'Today, ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Symptom categories
            ..._categories.map(
              (category) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        category.icon,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: category.symptoms.map((symptom) {
                      final isSelected = _selectedSymptoms.contains(symptom);
                      return FilterChip(
                        label: Text(symptom),
                        selected: isSelected,
                        onSelected: (_) => _toggleSymptom(symptom),
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        checkmarkColor: AppColors.primary,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Notes
            Text('Notes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Add any additional notes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => _notes = value,
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _selectedSymptoms.isNotEmpty ? _saveSymptoms : null,
              child: const Text('Save Symptoms'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SymptomCategory {
  final String name;
  final List<String> symptoms;
  final IconData icon;

  _SymptomCategory({
    required this.name,
    required this.symptoms,
    required this.icon,
  });
}
