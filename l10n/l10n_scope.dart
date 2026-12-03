import 'package:flutter/widgets.dart';

import 'app_strings.g.dart';

/// Makes the current language's strings available to every widget:
/// `final l = L10n.of(context);  Text(l.homeScan)`.
class L10n extends InheritedWidget {
  const L10n({super.key, required this.strings, required super.child});
  final AppL10n strings;

  static AppL10n of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<L10n>()?.strings ?? AppL10n.forCode('en');

  @override
  bool updateShouldNotify(L10n old) => old.strings.code != strings.code;
}
