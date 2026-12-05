import 'package:shared_preferences/shared_preferences.dart';

/// Çocuğun bilinen alerjenlerini ve yaşını cihazda saklayan servis
class AllergyProfileService {
  static const _key = 'known_allergies';
  static const _ageKey = 'child_age_years';

  Future<List<String>> getAllergies() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> saveAllergies(List<String> allergies) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, allergies);
  }

  /// Çocuğun yaşı (yıl); belirtilmemişse null
  Future<int?> getChildAge() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_ageKey);
  }

  Future<void> saveChildAge(int? ageYears) async {
    final prefs = await SharedPreferences.getInstance();
    if (ageYears == null) {
      await prefs.remove(_ageKey);
    } else {
      await prefs.setInt(_ageKey, ageYears);
    }
  }
}
