/// DUMMY PRICES. Replace with Google Play Billing product details at runtime.
/// Never ship hardcoded prices.
///
/// The mockup shows `[Yearly Price]` / `[Monthly Price]` placeholders. These
/// obviously fake `X.XX` values keep the layout honest until billing exists
/// and cannot be mistaken for real prices. Free-vs-Pro numeric limits are not
/// defined anywhere in the mockups (tracked as NEEDS DECISION in the build
/// log), so no limits are stored here.
class DummyPricing {
  const DummyPricing();

  /// Placeholder Google Play product ids (not wired to any billing client).
  static const String yearlyPlanId = 'webpocket_pro_yearly';
  static const String monthlyPlanId = 'webpocket_pro_monthly';

  /// Obviously fake price placeholders; never real prices.
  static const String yearlyPrice = 'X.XX';
  static const String monthlyPrice = 'X.XX';
}
