/// Pro limit hook. No numbers are defined yet (S10 billing is untouched).
///
/// Repositories call these checks before an insert. The default policy always
/// allows; a future billing batch can swap the provider implementation.
library;

abstract interface class LimitPolicy {
  Future<bool> canAddItem();

  Future<bool> canAddCollection();
}

/// Default policy: unlimited items and collections.
class AlwaysAllowLimitPolicy implements LimitPolicy {
  const AlwaysAllowLimitPolicy();

  @override
  Future<bool> canAddItem() async => true;

  @override
  Future<bool> canAddCollection() async => true;
}
