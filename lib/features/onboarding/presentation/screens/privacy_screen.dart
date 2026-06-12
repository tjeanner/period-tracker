import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/notifiers/settings_notifier.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isLoading = !ref.watch(settingsProvider).hasValue;

    return Scaffold(
      backgroundColor: colorScheme.primaryContainer,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontalPadding,
                  vertical: AppSpacing.sectionGap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const FlutterLogo(size: 80),
                    const SizedBox(height: AppSpacing.componentGap),
                    Text(
                      l10n.appName,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    _PrivacyBlock(
                      icon: Icons.lock_outline,
                      text: l10n.privacyBlock1,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.wifi_off,
                      text: l10n.privacyBlock2,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.person_off,
                      text: l10n.privacyBlock3,
                    ),
                    const SizedBox(height: AppSpacing.componentGap),
                    _PrivacyBlock(
                      icon: Icons.enhanced_encryption,
                      text: l10n.privacyBlock4,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    Text(
                      l10n.privacyDisclaimer,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.neutral500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.componentGap,
                AppSpacing.screenHorizontalPadding,
                AppSpacing.sectionGap,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          await ref
                              .read(settingsProvider.notifier)
                              .markPrivacySeen();
                        },
                  child: Text(
                    l10n.privacyContinue,
                    style: AppTextStyles.labelLarge,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyBlock extends StatelessWidget {
  const _PrivacyBlock({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24, semanticLabel: ''),
        const SizedBox(width: AppSpacing.componentGap),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyLarge,
          ),
        ),
      ],
    );
  }
}
