import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../core/services/accessibility_service.dart';
import '../../../../core/services/auth_upgrade_service.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_styles.dart';

/// Profile screen - user settings and account info
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
          title: const Text('Profile v1.3')), // Version marker to verify deploy
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppStyles.heroGradient(
                  primaryColor: AppColors.primary,
                  secondaryColor: AppColors.primary.withValues(alpha: 0.8),
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppStyles.neumorphicLight(intensity: 0.3, offset: 6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        profile.name.isNotEmpty
                            ? profile.name[0].toUpperCase()
                            : 'S',
                        style: const TextStyle(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name.isNotEmpty ? profile.name : 'Sakhi User',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                        ),
                        if (profile.email.isNotEmpty)
                          Text(
                            profile.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon:
                          const Icon(Icons.edit_outlined, color: Colors.white),
                      tooltip: 'Edit Profile',
                      onPressed: () => context.go('/profile/edit'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Settings section
            Text('Settings', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              decoration: AppStyles.elevatedCard(
                  backgroundColor: AppColors.surface, borderRadius: 20),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.language,
                    title: 'Language',
                    subtitle: _getLanguageName(profile.locale),
                    onTap: () => _showLanguageSelector(context, ref),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.dark_mode,
                    title: 'Dark Mode',
                    trailing: Switch(
                      value: themeMode == ThemeMode.dark,
                      activeThumbColor: AppColors.primary,
                      onChanged: (value) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setTheme(value ? ThemeMode.dark : ThemeMode.light);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.contrast,
                    title: 'High Contrast Mode',
                    subtitle: 'Increases legibility for easier reading',
                    trailing: Switch(
                      value:
                          ref.watch(accessibilityServiceProvider).highContrast,
                      activeThumbColor: AppColors.primary,
                      onChanged: (value) {
                        ref
                            .read(accessibilityServiceProvider.notifier)
                            .toggleHighContrast(value);

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(value
                                ? 'High contrast mode enabled'
                                : 'High contrast mode disabled'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.track_changes,
                    title: 'Tracking Features',
                    subtitle: _getSelectedGoalsLabel(profile.selectedGoals),
                    onTap: () => _showGoalsEditor(context, ref),
                  ),
                  // Removed duplicate High Contrast Mode tile from here
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.text_fields,
                    title: 'Text Size',
                    subtitle: 'Adjust app font size',
                    onTap: () => _showFontScaleDialog(context, ref),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    onTap: () {
                      context.go('/onboarding/notifications');
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Support section
            Text('Support', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              decoration: AppStyles.elevatedCard(
                  backgroundColor: AppColors.surface, borderRadius: 20),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () => context.go('/profile/support'),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Privacy Policy coming soon')),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  _SettingsTile(
                    icon: Icons.description_outlined,
                    title: 'Terms of Service',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Terms of Service coming soon')),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // About
            Text('About', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              decoration: AppStyles.elevatedCard(
                  backgroundColor: AppColors.surface, borderRadius: 20),
              child: _SettingsTile(
                icon: Icons.info_outline,
                title: 'About Sakhi',
                onTap: () {},
              ),
            ),

            const SizedBox(height: 24),

            // Account Security
            Text('Account', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _AccountSecurityCard(ref: ref),

            // Logout
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppStyles.neumorphicLight(intensity: 0.1),
              ),
              child: OutlinedButton.icon(
                onPressed: () => _showLogoutDialog(context, ref),
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _getLanguageName(String code) {
    final languages = {
      'en': 'English',
      'hi': 'हिंदी (Hindi)',
      'mr': 'मराठी (Marathi)',
      'gu': 'ગુજરાતી (Gujarati)',
      'ta': 'தமிழ் (Tamil)',
      'te': 'తెలుగు (Telugu)',
    };
    return languages[code] ?? 'English';
  }

  String _getSelectedGoalsLabel(List<String> goals) {
    if (goals.isEmpty) return 'None selected';
    final labels = {
      'reproductive': 'Cycle',
      'mental': 'Mood',
      'pregnancy': 'Pregnancy',
    };
    return goals.map((g) => labels[g] ?? g).join(', ');
  }

  void _showGoalsEditor(BuildContext context, WidgetRef ref) {
    final currentGoals = ref.read(userProfileProvider).selectedGoals.toSet();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tracking Features',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose what you want to track',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _GoalToggle(
                title: 'Reproductive Health',
                subtitle: 'Period tracking, fertility, symptoms',
                icon: Icons.favorite,
                color: AppColors.period,
                isSelected: currentGoals.contains('reproductive'),
                onTap: () {
                  setModalState(() {
                    if (currentGoals.contains('reproductive')) {
                      currentGoals.remove('reproductive');
                    } else {
                      currentGoals.add('reproductive');
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              _GoalToggle(
                title: 'Mental Wellness',
                subtitle: 'Mood tracking, journaling',
                icon: Icons.psychology,
                color: AppColors.fertility,
                isSelected: currentGoals.contains('mental'),
                onTap: () {
                  setModalState(() {
                    if (currentGoals.contains('mental')) {
                      currentGoals.remove('mental');
                    } else {
                      currentGoals.add('mental');
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              _GoalToggle(
                title: 'Pregnancy Support',
                subtitle: 'Week-by-week guidance',
                icon: Icons.child_care,
                color: AppColors.pregnancy,
                isSelected: currentGoals.contains('pregnancy'),
                onTap: () {
                  setModalState(() {
                    if (currentGoals.contains('pregnancy')) {
                      currentGoals.remove('pregnancy');
                    } else {
                      currentGoals.add('pregnancy');
                    }
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: currentGoals.isNotEmpty
                    ? () {
                        ref
                            .read(userProfileProvider.notifier)
                            .setSelectedGoals(currentGoals.toList());
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Tracking features updated!'),
                          ),
                        );
                      }
                    : null,
                child: const Text('Save Changes'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context, WidgetRef ref) {
    final languages = [
      {'code': 'en', 'name': 'English', 'native': 'English'},
      {'code': 'hi', 'name': 'Hindi', 'native': 'हिंदी'},
      {'code': 'mr', 'name': 'Marathi', 'native': 'मराठी'},
      {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી'},
      {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்'},
      {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Select Language',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: languages
                    .map(
                      (lang) => ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            lang['code']!.toUpperCase(),
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 10),
                          ),
                        ),
                        title: Text(lang['native']!,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(lang['name']!),
                        trailing: ref.watch(userProfileProvider).locale ==
                                lang['code']
                            ? const Icon(Icons.check_circle,
                                color: AppColors.primary)
                            : null,
                        onTap: () {
                          ref
                              .read(userProfileProvider.notifier)
                              .updateLocale(lang['code']!);
                          Navigator.pop(context);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text(
          'Your data is saved locally and won\'t be deleted.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              // Go to splash screen for animation
              context.go('/');
              // Logout after short delay to allow navigation to complete
              Future.delayed(const Duration(milliseconds: 50), () {
                ref.read(userProfileProvider.notifier).logout();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _showFontScaleDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Text Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Drag to adjust text size',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Consumer(
              builder: (context, ref, _) {
                final scale =
                    ref.watch(accessibilityServiceProvider).fontScaleFactor;
                return Column(
                  children: [
                    Slider(
                      value: scale,
                      min: 0.8,
                      max: 1.5,
                      divisions: 7,
                      label: '${(scale * 100).toInt()}%',
                      activeColor: AppColors.primary,
                      onChanged: (value) {
                        ref
                            .read(accessibilityServiceProvider.notifier)
                            .setFontScale(value);
                      },
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('A', style: TextStyle(fontSize: 14)),
                        Text('A',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                  fontSize: 13))
          : null,
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _GoalToggle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalToggle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? color : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSecurityCard extends ConsumerWidget {
  final WidgetRef ref;
  const _AccountSecurityCard({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authUpgradeServiceProvider);

    if (authState.isAnonymous) {
      // Anonymous user — prompt to upgrade
      return Container(
        decoration: AppStyles.elevatedCard(
          backgroundColor: AppColors.surface,
          borderRadius: 20,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                const SizedBox(width: 12),
                Text(
                  'Guest Account',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your data is currently tied to this device. If you clear your browser data or switch devices, your health tracking history will be lost.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showUpgradeDialog(context, ref),
                icon: const Icon(Icons.lock_outline),
                label: const Text('Secure Your Account'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Named user — show success state
      return Container(
        decoration: AppStyles.elevatedCard(
          backgroundColor: AppColors.surface,
          borderRadius: 20,
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified_user, color: Colors.green),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Secured',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your data is safely backed up to the cloud.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  void _showUpgradeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _AuthUpgradeDialog(),
    );
  }
}

class _AuthUpgradeDialog extends ConsumerStatefulWidget {
  const _AuthUpgradeDialog();

  @override
  ConsumerState<_AuthUpgradeDialog> createState() => _AuthUpgradeDialogState();
}

class _AuthUpgradeDialogState extends ConsumerState<_AuthUpgradeDialog> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authUpgradeServiceProvider);

    return AlertDialog(
      title: const Text('Secure Account'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Link an email and password to permanently save your data.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (authState.errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  authState.errorMessage!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty || !value.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Password must be at least 6 chars';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        if (!authState.isUpgrading)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ElevatedButton(
          onPressed: authState.isUpgrading
              ? null
              : () async {
                  if (_formKey.currentState!.validate()) {
                    await ref
                        .read(authUpgradeServiceProvider.notifier)
                        .linkWithEmailAndPassword(
                          email: _emailController.text.trim(),
                          password: _passwordController.text,
                        );
                    // If successful, dialog should be manually dismissed by checking state in a listener,
                    // but for simplicity, if error is null after upgrade, pop it.
                    if (mounted) {
                      final newState = ref.read(authUpgradeServiceProvider);
                      if (newState.errorMessage == null &&
                          !newState.isAnonymous) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Account backed up successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: authState.isUpgrading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save Account'),
        ),
      ],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
