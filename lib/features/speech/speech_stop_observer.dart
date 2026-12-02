import 'package:flutter/widgets.dart';

/// Stops any reading aloud whenever a screen is opened, closed or replaced, so
/// speech never carries on after you press Back or move to another screen.
/// (Dialogs and bottom sheets are ignored.)
class SpeechStopObserver extends NavigatorObserver {
  SpeechStopObserver(this._stop);
  final void Function() _stop;

  void _maybe(Route<dynamic>? route) {
    if (route is PageRoute) _stop();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _maybe(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _maybe(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _maybe(newRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _maybe(route);
}
