import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

/// System, light or dark; stored on this phone.
final themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  static const key = 'appearance';

  @override
  Future<ThemeMode> build() async {
    final stored = await ref.read(preferencesProvider).getString(key);
    return ThemeMode.values.where((m) => m.name == stored).firstOrNull ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(preferencesProvider).setString(key, mode.name);
  }
}

/// The language the person chose, or null for the phone's own; stored on
/// this phone.
final localeProvider = AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends AsyncNotifier<Locale?> {
  static const key = 'language';

  @override
  Future<Locale?> build() async {
    final stored = await ref.read(preferencesProvider).getString(key);
    if (stored == null || stored.isEmpty) return null;
    final parts = stored.split('_');
    return Locale(parts.first, parts.length > 1 ? parts[1] : null);
  }

  /// [locale] null follows the phone.
  Future<void> set(Locale? locale) async {
    state = AsyncData(locale);
    final prefs = ref.read(preferencesProvider);
    if (locale == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, [locale.languageCode, if (locale.countryCode != null) locale.countryCode].join('_'));
    }
  }
}
