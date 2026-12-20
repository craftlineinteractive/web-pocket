/// Injectable time source. Repositories never call DateTime.now() directly.
library;

/// Returns the current time. The app provider returns UTC.
typedef Clock = DateTime Function();
