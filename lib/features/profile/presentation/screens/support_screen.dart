import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

/// Support screen - helpline numbers and FAQs
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
        title: const Text('Help & Support'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Emergency helplines
            const _SectionTitle(
                title: 'Emergency Helplines', icon: Icons.emergency),
            const SizedBox(height: 12),
            _HelplineCard(
              title: 'Women\'s Helpline',
              number: AppConstants.helplineNumbers['women_helpline']!,
              description: '24/7 support for women in distress',
              color: AppColors.period,
            ),
            const SizedBox(height: 8),
            _HelplineCard(
              title: 'Mental Health (iCall)',
              number: AppConstants.helplineNumbers['mental_health']!,
              description: 'Mon-Sat, 8 AM - 10 PM',
              color: AppColors.fertility,
            ),
            const SizedBox(height: 8),
            _HelplineCard(
              title: 'Emergency Services',
              number: AppConstants.helplineNumbers['emergency']!,
              description: 'Police, Ambulance, Fire',
              color: AppColors.error,
            ),
            const SizedBox(height: 24),

            // FAQ
            const _SectionTitle(
              title: 'Frequently Asked Questions',
              icon: Icons.help_outline,
            ),
            const SizedBox(height: 12),
            const _FaqTile(
              question: 'How is my data stored?',
              answer: 'Your data is stored securely on your device. '
                  'We do not share your personal health information with third parties.',
            ),
            const _FaqTile(
              question: 'How do I track my period?',
              answer: 'Go to the Cycle tab, tap on the calendar, '
                  'and select the dates when your period started and ended.',
            ),
            const _FaqTile(
              question: 'How accurate are the predictions?',
              answer: 'Predictions improve over time as you log more cycles. '
                  'After 3 cycles, accuracy increases significantly.',
            ),
            const _FaqTile(
              question: 'I have PCOS. Will the app work for me?',
              answer: 'Yes! Enable "Irregular Cycles" in your profile. '
                  'We\'ll track your cycle variance and show how late you are from expected dates.',
            ),
            const _FaqTile(
              question: 'How do I change my language?',
              answer:
                  'Go to Profile > Language and select from 6 Indian languages.',
            ),
            const SizedBox(height: 24),

            // Contact
            const _SectionTitle(title: 'Contact Us', icon: Icons.email),
            const SizedBox(height: 12),
            _ContactCard(
              icon: Icons.email,
              title: 'Email Support',
              subtitle: 'support@sakhi.app',
              onTap: () => _launchEmail('support@sakhi.app'),
            ),
            const SizedBox(height: 8),
            _ContactCard(
              icon: Icons.feedback,
              title: 'Send Feedback',
              subtitle: 'Help us improve Sakhi',
              onTap: () => _launchEmail('feedback@sakhi.app'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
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

class _HelplineCard extends StatelessWidget {
  final String title;
  final String number;
  final String description;
  final Color color;

  const _HelplineCard({
    required this.title,
    required this.number,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _makeCall(number),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.phone, color: color),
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
            Text(
              number,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _makeCall(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(question, style: Theme.of(context).textTheme.titleSmall),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 16),
      children: [Text(answer, style: Theme.of(context).textTheme.bodyMedium)],
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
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
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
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
