import 'package:flutter/material.dart';

import 'app.dart';
import 'state/habit_store.dart';

void main() {
  runApp(Stress60App(store: HabitStore()));
}
