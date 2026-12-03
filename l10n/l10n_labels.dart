import 'package:shared_preferences/shared_preferences.dart';

import '../features/medicine/domain/medicine_models.dart';
import '../features/reminders/domain/dose_models.dart';
import 'app_strings.g.dart';

extension AppL10nLabels on AppL10n {
  String weekday(int index) => [dayMon, dayTue, dayWed, dayThu, dayFri, daySat, daySun][index];

  String food(FoodInstruction f) => switch (f) {
        FoodInstruction.beforeFood => foodBefore,
        FoodInstruction.afterFood => foodAfter,
        FoodInstruction.withFood => foodWith,
        FoodInstruction.asPrescribed => foodAsPrescribed,
      };

  String period(SchedulePeriod p) => switch (p) {
        SchedulePeriod.morning => periodMorning,
        SchedulePeriod.afternoon => periodAfternoon,
        SchedulePeriod.night => periodNight,
        SchedulePeriod.custom => periodCustom,
      };

  String status(DoseStatus s) => switch (s) {
        DoseStatus.pending => statusPending,
        DoseStatus.taken => statusTaken,
        DoseStatus.snoozed => statusSnoozed,
        DoseStatus.skipped => statusSkipped,
        DoseStatus.missed => statusMissed,
      };
}

/// Notification wording in the user's language.
class ReminderText {
  static String title(AppL10n l) => l.reminderTitle;
  static String body(DoseItem d, AppL10n l) {
    final parts = <String>[d.title];
    if (d.dosageText.isNotEmpty) parts.add(d.dosageText);
    parts.add(l.food(d.food));
    return parts.join(' · ');
  }
}

/// The saved language, readable from any isolate (notification actions run in
/// a background isolate). Falls back to English if it cannot be read.
Future<AppL10n> currentL10n() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.reload();
    return AppL10n.forCode(p.getString('preferredLanguage'));
  } catch (_) {
    return AppL10n.forCode('en');
  }
}
