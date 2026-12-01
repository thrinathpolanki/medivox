import '../../../core/utils/format.dart';
import '../../../l10n/app_strings.g.dart';
import '../../../l10n/l10n_labels.dart';
import 'medicine_models.dart';

/// Turns a saved medicine into "what to take, how much, when", using ONLY what
/// the user saved, in the user's language. It never suggests or changes a dosage.
/// Medicine names, strengths and dosage text are kept exactly as saved.
class MedicinePlan {
  /// "8 AM" in the language's own form, e.g. "सुबह 8 बजे".
  static String spokenTime(AppL10n l, int h, int m) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final t = m == 0 ? '$h12' : '$h12:${m.toString().padLeft(2, '0')}';
    return h < 12 ? l.timeAm(time: t) : l.timePm(time: t);
  }

  static String displayTime(AppL10n l, int h, int m) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final t = '$h12:${m.toString().padLeft(2, '0')}';
    return h < 12 ? l.timeAm(time: t) : l.timePm(time: t);
  }

  static String title(MedicineDetail d) {
    final s = (d.medicine.strength ?? '').trim();
    return s.isEmpty ? d.medicine.medicineName : '${d.medicine.medicineName} $s';
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static List<ScheduleDraft> _usable(MedicineDetail d, DateTime today) => d.sortedSchedules
      .map(ScheduleDraft.fromRow)
      .where((s) => s.endDate == null || !_day(s.endDate!).isBefore(today))
      .toList();

  static String _when(AppL10n l, ScheduleDraft s, String time) {
    if (s.repeatDays.every((x) => x)) return time;
    final days = [for (var i = 0; i < 7; i++) if (s.repeatDays[i]) l.weekday(i)].join(', ');
    return '$time ${l.planOnDays(days: days)}';
  }

  /// Spoken sentences: name, then each time with its dosage and food instruction.
  static List<String> sentences(MedicineDetail d, AppL10n l, {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    final out = <String>['${title(d)}.'];
    if (d.sortedSchedules.isEmpty) {
      final dose = (d.medicine.dosage ?? '').trim();
      out.add(dose.isEmpty ? l.planNoTimeOrDose : l.planNoTimeDose(dose: dose));
      return out;
    }
    final usable = _usable(d, today);
    if (usable.isEmpty) {
      out.add(l.planEnded);
      return out;
    }
    final enabled = usable.where((s) => s.enabled).toList();
    final use = enabled.isEmpty ? usable : enabled;
    if (enabled.isEmpty) out.add(l.planRemindersOff);
    for (final s in use) {
      final dose = s.dosage.trim();
      final whenText = _when(l, s, spokenTime(l, s.hour, s.minute));
      final food = l.food(s.food).toLowerCase();
      out.add(dose.isEmpty
          ? l.planTakeNoDose(whenText: whenText, food: food)
          : dose.toLowerCase().startsWith('as ')
              ? l.planDoseAsPrescribed(dose: dose, whenText: whenText, food: food)
              : l.planTake(dose: dose, whenText: whenText, food: food));
    }
    return out;
  }

  /// Same information as short screen lines (without the name).
  static List<String> lines(MedicineDetail d, AppL10n l, {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    if (d.sortedSchedules.isEmpty) {
      final dose = (d.medicine.dosage ?? '').trim();
      return [dose.isEmpty ? l.planNoTimeOrDose : l.planNoTimeDose(dose: dose)];
    }
    final usable = _usable(d, today);
    if (usable.isEmpty) return [l.planEnded];
    final enabled = usable.where((s) => s.enabled).toList();
    final use = enabled.isEmpty ? usable : enabled;
    return [
      if (enabled.isEmpty) l.planRemindersOff,
      for (final s in use)
        '${_when(l, s, displayTime(l, s.hour, s.minute))}: '
            '${s.dosage.trim().isEmpty ? '' : '${s.dosage.trim()}, '}${l.food(s.food)}',
    ];
  }
}
