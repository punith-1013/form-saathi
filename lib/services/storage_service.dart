import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/form_catalogue_model.dart';

/// Centralized local persistent storage service.
/// Enforces trust and privacy: data never leaves the user's device.
class StorageService {
  static const String _draftsStorageKey = 'formsaathi_saved_bank_drafts_v1';
  static const String _saveConsentKey = 'formsaathi_save_consent_v1';
  static const String _textScaleKey = 'formsaathi_text_scale_v1';
  static const String _highContrastKey = 'formsaathi_high_contrast_v1';
  static const String _darkModeKey = 'formsaathi_dark_mode_v1';
  static const String _autoReadTtsKey = 'formsaathi_auto_read_tts_v1';
  static const String _languageKey = 'formsaathi_language_v1';

  /// Loads all saved drafts locally.
  static Future<List<SavedDraft>> loadDrafts(
    List<FormCatalogueItem> availableForms,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedDrafts = preferences.getString(_draftsStorageKey);
      if (encodedDrafts == null) return [];

      final decoded = jsonDecode(encodedDrafts);
      if (decoded is! List) return [];

      final restored = <SavedDraft>[];
      for (final entry in decoded) {
        if (entry is! Map<String, dynamic>) continue;
        final title = entry['serviceTitle'] ?? entry['formTitle'];
        final rawAnswers = entry['answers'];
        if (title is! String || rawAnswers is! Map) continue;

        // Verify form exists in catalogue
        final exists = availableForms.any((f) => f.title == title);
        if (!exists) continue;

        restored.add(SavedDraft.fromJson(entry));
      }
      return restored;
    } catch (_) {
      return [];
    }
  }

  /// Persists a draft locally.
  static Future<void> saveDraft(SavedDraft draft) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedDrafts = preferences.getString(_draftsStorageKey);
      final List<Map<String, dynamic>> draftsList = [];

      if (encodedDrafts != null) {
        final decoded = jsonDecode(encodedDrafts);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              // Replace existing draft for this form, or keep
              final itemTitle = item['formTitle'] ?? item['serviceTitle'];
              if (itemTitle != draft.formTitle) {
                draftsList.add(item);
              }
            }
          }
        }
      }

      draftsList.add(draft.toJson());
      await preferences.setString(_draftsStorageKey, jsonEncode(draftsList));
    } catch (_) {
      // Ignored for resilience
    }
  }

  /// Deletes a specific draft by form title.
  static Future<void> deleteDraft(String formTitle) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedDrafts = preferences.getString(_draftsStorageKey);
      if (encodedDrafts == null) return;

      final decoded = jsonDecode(encodedDrafts);
      if (decoded is! List) return;

      final updated = decoded
          .whereType<Map<String, dynamic>>()
          .where(
            (item) => (item['formTitle'] ?? item['serviceTitle']) != formTitle,
          )
          .toList();

      await preferences.setString(_draftsStorageKey, jsonEncode(updated));
    } catch (_) {
      // Ignored for resilience
    }
  }

  /// Completely erases all drafts and user-generated data.
  static Future<void> clearAllUserData() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_draftsStorageKey);
      await preferences.remove(_saveConsentKey);
    } catch (_) {
      // Ignored for resilience
    }
  }

  /// Checks if the user gave explicit consent to save drafts on this device.
  static Future<bool> hasSaveConsent() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_saveConsentKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Stores user's explicit consent decision.
  static Future<void> setSaveConsent(bool consent) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_saveConsentKey, consent);
    } catch (_) {
      // Ignored for resilience
    }
  }

  // Accessibility preferences persistence
  static Future<double> loadTextScale() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_textScaleKey) ?? 1.0;
  }

  static Future<void> saveTextScale(double scale) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_textScaleKey, scale);
  }

  static Future<bool> loadHighContrast() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_highContrastKey) ?? false;
  }

  static Future<void> saveHighContrast(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_highContrastKey, enabled);
  }

  static Future<bool> loadDarkMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, enabled);
  }

  static Future<bool> loadAutoReadTts() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_autoReadTtsKey) ?? false;
  }

  static Future<void> saveAutoReadTts(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_autoReadTtsKey, enabled);
  }

  static Future<String> loadLanguage() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_languageKey) ?? 'en';
  }

  static Future<void> saveLanguage(String lang) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_languageKey, lang);
  }
}
