import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/journal_entry.dart';
import '../../data/mental_health_repository.dart';

/// Journal screen for writing thoughts
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveEntry() async {
    if (_contentController.text.isEmpty) return;

    final entry = JournalEntry(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      title: _titleController.text.isNotEmpty ? _titleController.text : null,
      content: _contentController.text,
    );

    await ref.read(mentalHealthRepositoryProvider).saveJournal(entry);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Journal entry saved!'),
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
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/mental'),
        ),
        title: const Text('Journal'),
        actions: [
          TextButton(
            onPressed: _contentController.text.isNotEmpty ? _saveEntry : null,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title
            TextField(
              controller: _titleController,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: const InputDecoration(
                hintText: 'Title (optional)',
                border: InputBorder.none,
              ),
            ),
            const Divider(),

            // Content
            TextField(
              controller: _contentController,
              maxLines: null,
              minLines: 15,
              decoration: const InputDecoration(
                hintText: 'Write your thoughts...',
                border: InputBorder.none,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Prompts
              TextButton.icon(
                onPressed: () => _showPrompts(context),
                icon: const Icon(Icons.lightbulb_outline),
                label: const Text('Prompts'),
              ),
              // Word count
              Text(
                '${_contentController.text.split(' ').where((w) => w.isNotEmpty).length} words',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrompts(BuildContext context) {
    final prompts = [
      'What am I grateful for today?',
      'What\'s been on my mind lately?',
      'How did I take care of myself today?',
      'What made me smile today?',
      'What do I need to let go of?',
      'What are my goals for tomorrow?',
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Journal Prompts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...prompts.map(
              (prompt) => ListTile(
                leading:
                    const Icon(Icons.edit_note, color: AppColors.fertility),
                title: Text(prompt),
                onTap: () {
                  _titleController.text = prompt;
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
