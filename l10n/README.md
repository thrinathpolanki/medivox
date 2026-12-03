# Translations

* Source of truth: `tool/l10n_src/<code>.txt` (one `key: text` per line, same keys as `en.txt`).
* Regenerate everything: `cd tool/l10n_src && python gen_l10n.py`
  (checks every key and every `{placeholder}`; writes `lib/l10n/app_*.arb`,
  `lib/l10n/app_strings.g.dart` and `lib/l10n/translation_template.csv`).
* The app reads `app_strings.g.dart` (no code generator or build step needed). The `.arb` files are
  standard ARB so the project can move to Flutter gen-l10n later.

## Adding or fixing a language
1. Copy `en.txt` to `<code>.txt` (e.g. `brx.txt`) and translate the text after each `key: `.
   Keep every `{placeholder}` exactly as written. Keep medicine words as they are.
2. Run the generator, then `flutter test` (test/l10n_test.dart checks keys and placeholders).
3. In `lib/features/localization/language_registry.dart` set `ui: Capability.unverified` for the
   language (it is `unavailable` until translated).
4. Have a native speaker AND a pharmacist review it, especially: planTake*, food*, time*, day*,
   spoken* and reminderAnnounce*.
