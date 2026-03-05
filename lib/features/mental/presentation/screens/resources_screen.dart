import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/indian_helplines.dart';

/// Resources screen - stress relief and emergency resources
class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> {
  String _selectedState = 'ALL';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/mental'),
        ),
        title: const Text('Resources & Helplines'),
        actions: [
          // State selector
          PopupMenuButton<String>(
            icon: const Icon(Icons.location_on),
            tooltip: 'Select your state',
            onSelected: (state) => setState(() => _selectedState = state),
            itemBuilder: (context) => IndianStates.states.entries
                .map((e) => PopupMenuItem(
                      value: e.key,
                      child: Row(
                        children: [
                          if (_selectedState == e.key)
                            const Icon(Icons.check,
                                size: 18, color: AppColors.primary)
                          else
                            const SizedBox(width: 18),
                          const SizedBox(width: 8),
                          Expanded(child: Text(e.value)),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Emergency SOS Banner
            _EmergencyBanner(),
            const SizedBox(height: 16),

            // Current state indicator
            if (_selectedState != 'ALL')
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Showing helplines for ${IndianStates.getName(_selectedState)}',
                      style: const TextStyle(color: AppColors.primary),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _selectedState = 'ALL'),
                      child: const Text(
                        'Show All',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_selectedState != 'ALL') const SizedBox(height: 16),

            // Helpline categories
            ...HelplineCategory.values.map((category) {
              final helplines = HelplineService.getByCategory(
                category,
                stateCode: _selectedState,
              );
              if (helplines.isEmpty) return const SizedBox.shrink();

              final info = HelplineService.getCategoryInfo(category);
              return _HelplineCategorySection(
                category: category,
                helplines: helplines,
                info: info,
              );
            }),

            const SizedBox(height: 24),

            // Stress relief section
            const _SectionTitle(
              title: 'Stress Relief',
              icon: Icons.self_improvement,
            ),
            const SizedBox(height: 12),
            _ResourceCard(
              title: 'Breathing Exercise',
              description: '4-7-8 breathing technique to calm your mind',
              icon: Icons.air,
              color: AppColors.fertility,
              onTap: () => _showBreathingExercise(context),
            ),
            const SizedBox(height: 8),
            _ResourceCard(
              title: 'Grounding Technique',
              description: '5-4-3-2-1 sensory grounding for anxiety',
              icon: Icons.landscape,
              color: AppColors.pregnancy,
              onTap: () => _showGroundingTechnique(context),
            ),
            const SizedBox(height: 24),

            // Self-help tips
            const _SectionTitle(
              title: 'Self-Help Tips',
              icon: Icons.tips_and_updates,
            ),
            const SizedBox(height: 12),
            const _TipCard(tip: 'Get at least 7-8 hours of sleep'),
            const _TipCard(
              tip: 'Stay hydrated - drink 8 glasses of water daily',
            ),
            const _TipCard(tip: 'Take short walks in nature'),
            const _TipCard(
              tip: 'Practice gratitude - write 3 things you\'re grateful for',
            ),
            const _TipCard(tip: 'Limit screen time before bed'),
            const _TipCard(tip: 'Connect with loved ones regularly'),
          ],
        ),
      ),
    );
  }

  void _showBreathingExercise(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('4-7-8 Breathing'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. Breathe IN through your nose for 4 seconds'),
            SizedBox(height: 8),
            Text('2. HOLD your breath for 7 seconds'),
            SizedBox(height: 8),
            Text('3. Breathe OUT through mouth for 8 seconds'),
            SizedBox(height: 16),
            Text(
              'Repeat 4 times for best results.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showGroundingTechnique(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('5-4-3-2-1 Grounding'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Look around and identify:'),
            SizedBox(height: 8),
            Text('👀 5 things you can SEE'),
            Text('✋ 4 things you can TOUCH'),
            Text('👂 3 things you can HEAR'),
            Text('👃 2 things you can SMELL'),
            Text('👅 1 thing you can TASTE'),
            SizedBox(height: 16),
            Text(
              'This helps bring you back to the present moment.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

/// Emergency SOS Banner at top
class _EmergencyBanner extends StatelessWidget {
  Future<void> _call112() async {
    final uri = Uri.parse('tel:112');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _call112,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.error,
              AppColors.error.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.error.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emergency,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency? Call 112',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Tap to call Police, Ambulance, Fire',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.phone_in_talk,
              color: Colors.white,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

/// Helpline category section with expandable list
class _HelplineCategorySection extends StatelessWidget {
  final HelplineCategory category;
  final List<Helpline> helplines;
  final Map<String, dynamic> info;

  const _HelplineCategorySection({
    required this.category,
    required this.helplines,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(info['color'] as int);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: ExpansionTile(
        leading:
            Text(info['emoji'] as String, style: const TextStyle(fontSize: 24)),
        title: Text(
          info['name'] as String,
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
        subtitle: Text(
          '${info['nameHindi']} • ${helplines.length} helplines',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        initiallyExpanded: category == HelplineCategory.emergency,
        children: helplines
            .map((helpline) => _HelplineListTile(helpline: helpline))
            .toList(),
      ),
    );
  }
}

/// Individual helpline tile
class _HelplineListTile extends StatelessWidget {
  final Helpline helpline;

  const _HelplineListTile({required this.helpline});

  Future<void> _makeCall() async {
    final uri = Uri.parse('tel:${helpline.number}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = HelplineService.getCategoryInfo(helpline.category);
    final color = Color(info['color'] as int);

    return InkWell(
      onTap: _makeCall,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.divider.withValues(alpha: 0.5)),
          ),
        ),
        child: Row(
          children: [
            Text(helpline.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          helpline.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (helpline.is24x7)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '24×7',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    helpline.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone, size: 14, color: color),
                  const SizedBox(width: 4),
                  Text(
                    helpline.number,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ResourceCard({
    required this.title,
    required this.description,
    required this.icon,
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
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String tip;

  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(tip)),
        ],
      ),
    );
  }
}
