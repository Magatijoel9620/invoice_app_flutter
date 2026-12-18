import 'package:shared_preferences/shared_preferences.dart';

/// Persists the optional onboarding decision in the authenticated user's
/// private local preference namespace.
///
/// This is deliberately separate from business data and does not participate
/// in sync, subscription, or startup bootstrap operations.
class OnboardingService {
  static const String _keyPrefix = 'invoice_easy_onboarding_completed_v1';

  String _keyFor(String userId) =>
      '$_keyPrefix.${Uri.encodeComponent(userId.trim())}';

  Future<bool> isCompleted(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return true;

    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_keyFor(id)) ?? false;
  }

  /// Records completion only after the user explicitly skips or finishes.
  Future<void> markCompleted(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_keyFor(id), true);
  }
}
