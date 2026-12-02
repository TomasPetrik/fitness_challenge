enum AccessMode { free, premium }

AccessMode accessModeFromJson(Object? value) {
  return value == 'premium' ? AccessMode.premium : AccessMode.free;
}

/// Premium closes history and offers the paywall. Free leaves the app open.
bool historyIsVisible(AccessMode mode) => mode != AccessMode.premium;

bool paywallIsShown(AccessMode mode) => mode == AccessMode.premium;
