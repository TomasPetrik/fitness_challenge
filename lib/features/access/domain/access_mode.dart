enum AccessMode { free, premium }

/// None leaves the account entitlement. Free or premium replaces it.
enum AccessForce { none, free, premium }

AccessMode accessModeFromJson(Object? value) {
  return value == 'premium' ? AccessMode.premium : AccessMode.free;
}

AccessForce accessForceFromJson(Object? access) {
  if (access is! Map || access['forced'] != true) {
    return AccessForce.none;
  }
  return access['mode'] == 'premium' ? AccessForce.premium : AccessForce.free;
}

/// A forced premium opens the app. A forced free closes it.
bool historyIsVisible(AccessMode mode) => mode == AccessMode.premium;

bool paywallIsShown(AccessMode mode) => mode != AccessMode.premium;
