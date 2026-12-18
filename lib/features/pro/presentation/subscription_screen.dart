import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/dummy/dummy_pricing.dart';
import 'widgets/benefit_row.dart';
import 'widgets/plan_option_card.dart';

/// S10 - Subscription / "Go Pro" paywall.
///
/// Full-bleed layout (the mockup's device shell is presentation only). Plan
/// selection is visual state; "Continue" is a `TODO(logic)` stub and no
/// billing, network or purchase logic exists. Prices come from
/// `DummyPricing` and are obviously fake `X.XX` placeholders.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedPlan = 0; // 0 = yearly (mockup default), 1 = monthly

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.screenPadding,
                AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: AppStrings.backTooltip,
                    iconSize: 24,
                    icon: Icon(AppIcons.arrowBack, color: c.textPrimary),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize:
                              const Size(AppSpacing.minTapTarget, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          foregroundColor: c.primary,
                        ),
                        // TODO(logic): restore purchases through Google Play.
                        onPressed: () {},
                        child: Text(
                          AppStrings.proRestorePurchases,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelLg.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Hero(c: c),
                    const SizedBox(height: AppSpacing.lg),
                    _SectionHeader(label: AppStrings.proBenefitsHeader),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.x14),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: AppRadii.largeCardRadius,
                        border: appBorder(c.border),
                      ),
                      child: Column(
                        children: <Widget>[
                          const BenefitRow(
                            icon: AppIcons.folderManaged,
                            title: AppStrings.proBenefitRoomTitle,
                            description: AppStrings.proBenefitRoomDesc,
                          ),
                          Divider(
                            height: AppSpacing.lg,
                            thickness: 1,
                            color: c.divider,
                          ),
                          const BenefitRow(
                            icon: AppIcons.autoStories,
                            title: AppStrings.proBenefitOrgTitle,
                            description: AppStrings.proBenefitOrgDesc,
                          ),
                          Divider(
                            height: AppSpacing.lg,
                            thickness: 1,
                            color: c.divider,
                          ),
                          const BenefitRow(
                            icon: AppIcons.handyman,
                            title: AppStrings.proBenefitToolsTitle,
                            description: AppStrings.proBenefitToolsDesc,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SectionHeader(label: AppStrings.proChoosePlan),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          AppStrings.proCancelAnytime,
                          maxLines: 1,
                          style: context.text.bodySm
                              .copyWith(color: c.textTertiary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    PlanOptionCard(
                      title: AppStrings.proYearlyTitle,
                      period: AppStrings.proYearlyPeriod,
                      billed: AppStrings.proYearlyBilled,
                      price: DummyPricing.yearlyPrice,
                      popular: true,
                      selected: _selectedPlan == 0,
                      onTap: () => setState(() => _selectedPlan = 0),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PlanOptionCard(
                      title: AppStrings.proMonthlyTitle,
                      period: AppStrings.proMonthlyPeriod,
                      billed: AppStrings.proMonthlyBilled,
                      price: DummyPricing.monthlyPrice,
                      selected: _selectedPlan == 1,
                      onTap: () => setState(() => _selectedPlan = 1),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      height: AppSpacing.primaryButtonHeight,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.onPrimary,
                          minimumSize: const Size.fromHeight(
                            AppSpacing.primaryButtonHeight,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          textStyle: context.text.buttonLarge,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadii.largeCardRadius,
                          ),
                        ),
                        // TODO(logic): start the Google Play billing flow.
                        onPressed: () {},
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              AppStrings.proContinue,
                              maxLines: 1,
                              style: context.text.buttonLarge
                                  .copyWith(color: c.onPrimary),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              AppIcons.arrowForward,
                              size: 20,
                              color: c.onPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 2,
                      children: <Widget>[
                        Icon(
                          AppIcons.verifiedUser,
                          size: 14,
                          color: c.textTertiary,
                        ),
                        Text(
                          AppStrings.proBillingNote,
                          textAlign: TextAlign.center,
                          style: context.text.bodySm
                              .copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(height: 1, thickness: 1, color: c.divider),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Text(
                          AppStrings.proRenewalNote,
                          textAlign: TextAlign.center,
                          style: context.text.meta.copyWith(
                            color: c.textTertiary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _LegalLink(
                          label: AppStrings.proTerms,
                          // TODO(logic): open the Terms of Service page.
                          onTap: () {},
                        ),
                        Text(
                          AppStrings.proBullet,
                          style: context.text.bodySm
                              .copyWith(color: c.textTertiary),
                        ),
                        _LegalLink(
                          label: AppStrings.proPrivacy,
                          // TODO(logic): open the Privacy Policy page.
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.c});

  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: AppSpacing.emblemSize,
              height: AppSpacing.emblemSize,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: AppRadii.largeCardRadius,
                border: Border.all(
                  color: c.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Icon(
                AppIcons.workspacePremium,
                size: 30,
                color: c.primary,
              ),
            ),
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.background, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.proHeroTitle,
          textAlign: TextAlign.center,
          style: context.text.heroTitle.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            AppStrings.proHeroSubtitle,
            textAlign: TextAlign.center,
            style: context.text.bodyMd.copyWith(
              color: c.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xxs),
      child: Text(
        label,
        style: context.text.sectionCaptionSm.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 40),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        foregroundColor: c.textSecondary,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.text.bodySm.copyWith(
          color: c.textSecondary,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
