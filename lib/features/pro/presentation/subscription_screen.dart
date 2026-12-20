import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/dummy/dummy_pricing.dart';
import 'widgets/benefit_row.dart';
import 'widgets/plan_option_card.dart';
import 'widgets/subscription_footer.dart';
import 'widgets/subscription_hero.dart';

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
                    tooltip: CollectionDetailsStrings.backTooltip,
                    iconSize: 24,
                    icon: Icon(AppIcons.arrowBack, color: c.textPrimary),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            AppSpacing.minTapTarget,
                            AppSpacing.compactButtonHeight,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          foregroundColor: c.primary,
                        ),
                        // TODO(logic): restore purchases through Google Play.
                        onPressed: () {},
                        child: Text(
                          ProStrings.proRestorePurchases,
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
                    const SubscriptionHero(),
                    const SizedBox(height: AppSpacing.lg),
                    const SubscriptionSectionHeader(
                      label: ProStrings.proBenefitsHeader,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.x14),
                      decoration: appCardDecoration(
                        context,
                        radius: AppRadii.largeCardRadius,
                      ),
                      child: Column(
                        children: <Widget>[
                          const BenefitRow(
                            icon: AppIcons.folderManaged,
                            title: ProStrings.proBenefitRoomTitle,
                            description: ProStrings.proBenefitRoomDesc,
                          ),
                          Divider(
                            height: AppSpacing.lg,
                            thickness: AppSpacing.dividerThickness,
                            color: c.divider,
                          ),
                          const BenefitRow(
                            icon: AppIcons.autoStories,
                            title: ProStrings.proBenefitOrgTitle,
                            description: ProStrings.proBenefitOrgDesc,
                          ),
                          Divider(
                            height: AppSpacing.lg,
                            thickness: AppSpacing.dividerThickness,
                            color: c.divider,
                          ),
                          const BenefitRow(
                            icon: AppIcons.handyman,
                            title: ProStrings.proBenefitToolsTitle,
                            description: ProStrings.proBenefitToolsDesc,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: SubscriptionSectionHeader(
                            label: ProStrings.proChoosePlan,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          ProStrings.proCancelAnytime,
                          maxLines: 1,
                          style: context.text.bodySm.copyWith(
                            color: c.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x10),
                    PlanOptionCard(
                      title: ProStrings.proYearlyTitle,
                      period: ProStrings.proYearlyPeriod,
                      billed: ProStrings.proYearlyBilled,
                      price: DummyPricing.yearlyPrice,
                      popular: true,
                      selected: _selectedPlan == 0,
                      onTap: () => setState(() => _selectedPlan = 0),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PlanOptionCard(
                      title: ProStrings.proMonthlyTitle,
                      period: ProStrings.proMonthlyPeriod,
                      billed: ProStrings.proMonthlyBilled,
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
                          shape: const StadiumBorder(),
                        ),
                        // TODO(logic): start the Google Play billing flow.
                        onPressed: () {},
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              ProStrings.proContinue,
                              maxLines: 1,
                              style: context.text.buttonLarge.copyWith(
                                color: c.onPrimary,
                              ),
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
                      spacing: AppSpacing.x6,
                      runSpacing: AppSpacing.x2,
                      children: <Widget>[
                        Icon(
                          AppIcons.verifiedUser,
                          size: 14,
                          color: c.textTertiary,
                        ),
                        Text(
                          ProStrings.proBillingNote,
                          textAlign: TextAlign.center,
                          style: context.text.bodySm.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(
                      height: AppSpacing.dividerThickness,
                      thickness: AppSpacing.dividerThickness,
                      color: c.divider,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.renewalNoteMaxWidth,
                        ),
                        child: Text(
                          ProStrings.proRenewalNote,
                          textAlign: TextAlign.center,
                          style: context.text.meta.copyWith(
                            color: c.textTertiary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const SubscriptionLegalFooter(),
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
