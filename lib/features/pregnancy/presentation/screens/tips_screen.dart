import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

/// Tips screen - carousel of pregnancy tips
class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final List<_TipCategory> _categories = [
    _TipCategory(
      title: 'Nutrition',
      icon: Icons.restaurant,
      color: AppColors.pregnancy,
      tips: [
        'Eat plenty of leafy greens for folate',
        'Include protein in every meal',
        'Stay hydrated - drink 8-10 glasses of water',
        'Avoid raw fish and unpasteurized dairy',
        'Take iron supplements if prescribed',
      ],
    ),
    _TipCategory(
      title: 'Exercise',
      icon: Icons.fitness_center,
      color: AppColors.fertility,
      tips: [
        'Walking is excellent during pregnancy',
        'Prenatal yoga helps with flexibility',
        'Swimming reduces joint stress',
        'Avoid high-impact exercises',
        'Listen to your body - rest when needed',
      ],
    ),
    _TipCategory(
      title: 'Self-Care',
      icon: Icons.spa,
      color: AppColors.period,
      tips: [
        'Get plenty of rest - aim for 8 hours',
        'Practice relaxation techniques',
        'Keep comfortable with pregnancy pillows',
        'Wear comfortable, breathable clothes',
        'Ask for help when you need it',
      ],
    ),
    _TipCategory(
      title: 'Preparation',
      icon: Icons.checklist,
      color: AppColors.primary,
      tips: [
        'Attend prenatal classes',
        'Prepare the baby\'s room by week 36',
        'Pack your hospital bag early',
        'Discuss birth plan with your doctor',
        'Set up postpartum support system',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/pregnancy'),
        ),
        title: const Text('Pregnancy Tips'),
      ),
      body: Column(
        children: [
          // Page indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_categories.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? _categories[index].color
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),

          // Tip cards
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _categories.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final category = _categories[index];
                return _TipCategoryCard(category: category);
              },
            ),
          ),

          // Navigation arrows
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: _currentPage > 0
                      ? () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          )
                      : null,
                ),
                Text(
                  '${_currentPage + 1} / ${_categories.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios),
                  onPressed: _currentPage < _categories.length - 1
                      ? () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> tips;

  _TipCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.tips,
  });
}

class _TipCategoryCard extends StatelessWidget {
  final _TipCategory category;

  const _TipCategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(category.icon, color: category.color, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            category.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),

          // Tips list
          ...category.tips.asMap().entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${entry.key + 1}',
                        style: TextStyle(
                          color: category.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(entry.value)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
