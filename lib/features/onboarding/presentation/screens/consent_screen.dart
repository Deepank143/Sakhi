import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

/// Consent screen - data privacy and consent
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _agreedToPrivacy = false;
  bool _agreedToDataCollection = false;

  bool get _canContinue => _agreedToPrivacy && _agreedToDataCollection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/cycle'),
        ),
        title: const Text('Data Privacy'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              const LinearProgressIndicator(
                value: 0.6,
                backgroundColor: AppColors.divider,
                valueColor: AlwaysStoppedAnimation(AppColors.primary),
              ),
              const SizedBox(height: 32),

              const Icon(Icons.security, size: 64, color: AppColors.primary),
              const SizedBox(height: 24),

              Text(
                'Your Privacy Matters',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'We take your privacy seriously. Your health data is stored securely on your device and never shared without your explicit permission.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Privacy policy consent
              _ConsentCheckbox(
                title: 'I agree to the Privacy Policy',
                subtitle: 'Your data is encrypted and stored securely',
                icon: Icons.privacy_tip_outlined,
                value: _agreedToPrivacy,
                onChanged: (value) {
                  setState(() => _agreedToPrivacy = value ?? false);
                },
              ),
              const SizedBox(height: 16),

              // Data collection consent
              _ConsentCheckbox(
                title: 'I agree to data collection',
                subtitle: 'Anonymous usage data helps us improve the app',
                icon: Icons.analytics_outlined,
                value: _agreedToDataCollection,
                onChanged: (value) {
                  setState(() => _agreedToDataCollection = value ?? false);
                },
              ),

              const Spacer(),

              // Data protection info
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
                        'You can delete your data anytime from Settings',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed:
                    _canContinue ? () => context.go('/onboarding/goals') : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _ConsentCheckbox({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: value ? AppColors.primary : AppColors.divider,
          ),
          borderRadius: BorderRadius.circular(12),
          color: value ? AppColors.primary.withValues(alpha: 0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
