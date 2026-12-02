import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_info.dart';
import 'features/localization/l10n_providers.dart';
import 'features/localization/language_registry.dart';
import 'l10n/app_strings.g.dart';
import 'l10n/l10n_scope.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/data/settings_controller.dart';
import 'features/reminders/presentation/reminder_lifecycle.dart';
import 'routing/app_router.dart';

class MediVoxApp extends ConsumerWidget {
  const MediVoxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final a = ref.watch(settingsProvider.select((s) => s.accessibility));
    final code = ref.watch(languageCodeProvider);
    final l10n = ref.watch(l10nProvider);
    final rtl = (languageByCode(code)?.rtl ?? false) && kTranslatedCodes.contains(code);
    return MaterialApp.router(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: a.highContrast),
      routerConfig: router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final scale =
            (mq.textScaler.scale(1) * a.effectiveTextScale).clamp(0.8, 2.4);
        return L10n(
          strings: l10n,
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(scale.toDouble())),
              child: ReminderLifecycle(child: child!),
            ),
          ),
        );
      },
    );
  }
}
