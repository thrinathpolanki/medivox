import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.g.dart';
import '../onboarding/data/settings_controller.dart';

/// The language in use: the saved choice, else the phone's language if we have
/// a translation for it, else English.
final Provider<String> languageCodeProvider = Provider<String>((ref) {
  final saved = ref.watch(settingsProvider.select((s) => s.preferredLanguage));
  if (saved != null) return saved;
  final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return kTranslatedCodes.contains(device) ? device : 'en';
});

/// Strings for non-widget code (speech, notifications).
final Provider<AppL10n> l10nProvider =
    Provider<AppL10n>((ref) => AppL10n.forCode(ref.watch(languageCodeProvider)));
