import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found above this widget.');
    return scope!.notifier!;
  }

  static HabitStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found above this widget.');
    return scope!.notifier!;
  }
}
