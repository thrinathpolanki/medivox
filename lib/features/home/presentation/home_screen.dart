import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/medivox_logo.dart';
import '../../../l10n/app_strings.g.dart';
import '../../../l10n/l10n_labels.dart';
import '../../../l10n/l10n_scope.dart';
import '../../medicine/domain/medicine_plan.dart';
import '../../../core/constants/app_info.dart';
import '../../../core/utils/format.dart';
import '../../adherence/domain/adherence_stats.dart';
import '../../onboarding/data/settings_controller.dart';
import '../../reminders/data/reminder_providers.dart';
import '../../reminders/domain/dose_models.dart';

/// Milestone 1 home: shows setup status. Feature tiles are visibly DISABLED
/// (and announced as "not available yet") until their modules are built, so
/// nothing looks functional that is not.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _months = ['January','February','March','April','May','June',
    'July','August','September','October','November','December'];
  static const _days = ['Monday','Tuesday','Wednesday','Thursday','Friday',
    'Saturday','Sunday'];

  // (icon, label, route). A null route means the feature is not built yet.
  static const _tiles = <(IconData, String, String?)>[
    (Icons.camera_alt, 'scan', '/scan'),
    (Icons.add_circle_outline, 'add', '/medicines/add'),
    (Icons.medication, 'meds', '/medicines'),
    (Icons.calendar_today, 'schedule', '/schedule'),
    (Icons.notifications_active, 'reminders', '/reminders'),
    (Icons.insights, 'reports', '/reports'),
    (Icons.document_scanner, 'packaging', '/packaging'),
    (Icons.mic, 'voice', '/voice'),
  ];

  String _greeting(AppL10n l) {
    final h = DateTime.now().hour;
    if (h < 12) return l.greetMorning;
    if (h < 17) return l.greetAfternoon;
    return l.greetEvening;
  }

  String _label(AppL10n l, String key) => switch (key) {
        'scan' => l.homeScan,
        'add' => l.homeAdd,
        'meds' => l.homeMyMedicines,
        'schedule' => l.homeSchedule,
        'reminders' => l.homeReminders,
        'reports' => l.homeReports,
        'packaging' => l.homeReadPackaging,
        _ => l.homeVoice,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final l = L10n.of(context);
    final now = DateTime.now();
    final date = '${l.weekday(now.weekday - 1)}, ${now.day}/${now.month}/${now.year}';
    final name = (s.displayName == null || s.displayName!.isEmpty)
        ? ''
        : ', ${s.displayName}';
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Align(alignment: Alignment.centerLeft, child: MediVoxLogo(size: 36)),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text('${_greeting(l)}$name',
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Text(date, style: t.titleMedium),
            const SizedBox(height: 16),
            Consumer(builder: (context, ref, _) {
              final l = L10n.of(context);
              final today = dateOnly(DateTime.now());
              final doses = ref.watch(dayDosesProvider(today)).valueOrNull ?? const <DoseItem>[];
              if (doses.isEmpty) return const SizedBox.shrink();
              final st = AdherenceStats.from(doses);
              final now = DateTime.now();
              final next = doses
                  .where((d) =>
                      (d.status == DoseStatus.pending || d.status == DoseStatus.snoozed) &&
                      !d.scheduledAt.isBefore(now.subtract(const Duration(hours: 2))))
                  .toList();
              return Semantics(
                button: true,
                label: '${l.todaysDoses}. ${l.doseSummary(taken: '${st.taken}', pending: '${st.open}', missed: '${st.missed}', skipped: '${st.skipped}')}',
                child: ExcludeSemantics(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push('/schedule'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.todaysDoses,
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(l.doseSummary(taken: '${st.taken}', pending: '${st.open}', missed: '${st.missed}', skipped: '${st.skipped}')),
                        if (next.isNotEmpty)
                          Text(l.nextDose(
                              name: next.first.title,
                              time: MedicinePlan.displayTime(l, next.first.scheduledAt.hour, next.first.scheduledAt.minute))),
                      ]),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 112 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8),
              ),
              children: [
                for (final tile in _tiles)
                  if (tile.$3 != null)
                    Semantics(
                      button: true,
                      label: _label(l, tile.$2),
                      child: ExcludeSemantics(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.push(tile.$3!),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(tile.$1, size: 36, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(height: 8),
                                Text(_label(l, tile.$2),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Semantics(
                      enabled: false,
                      label: _label(l, tile.$2),
                      child: ExcludeSemantics(
                        child: Opacity(
                          opacity: 0.5,
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(tile.$1, size: 36),
                                const SizedBox(height: 8),
                                Text(_label(l, tile.$2), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                                const Text('Coming soon', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text('${AppInfo.name} ${AppInfo.version} · ${AppInfo.build}',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () async {
                  await ref.read(settingsProvider.notifier).resetAll();
                  if (context.mounted) context.go('/welcome');
                },
                child: const Text('Reset setup (debug builds only)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
