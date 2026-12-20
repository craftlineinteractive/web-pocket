import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/clock.dart';
import '../../data/policy/limit_policy.dart';

/// Injectable clock (UTC). Tests override it with a fixed time.
final Provider<Clock> clockProvider = Provider<Clock>((Ref ref) {
  return () => DateTime.now().toUtc();
});

/// Pro limit hook. Default: always allow (no limits defined yet).
final Provider<LimitPolicy> limitPolicyProvider = Provider<LimitPolicy>((
  Ref ref,
) {
  return const AlwaysAllowLimitPolicy();
});
