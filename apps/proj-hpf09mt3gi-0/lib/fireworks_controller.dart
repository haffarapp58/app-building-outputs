import 'dart:math';

import 'package:flutter/material.dart';

@immutable
class FireworkColor {
  const FireworkColor(this.name, this.color);

  final String name;
  final Color color;
}

const List<FireworkColor> kFireworkColors = <FireworkColor>[
  FireworkColor('وردي', Color(0xFFFF5C9A)),
  FireworkColor('برتقالي', Color(0xFFFF963D)),
  FireworkColor('ذهبي', Color(0xFFFFD23F)),
  FireworkColor('أخضر', Color(0xFF4BE38A)),
  FireworkColor('فيروزي', Color(0xFF3DD9E6)),
  FireworkColor('أزرق', Color(0xFF6C9BFF)),
  FireworkColor('بنفسجي', Color(0xFFB07CFF)),
  FireworkColor('فضي', Color(0xFFE9E4FF)),
];

@immutable
class LaunchRecord {
  const LaunchRecord({required this.colorIndex, required this.at});

  final int colorIndex;
  final DateTime at;
}

class FireworksController extends ChangeNotifier {
  int _selectedColorIndex = 0;
  bool _randomColors = false;
  int _totalLaunched = 0;
  final List<int> _counts = List<int>.filled(kFireworkColors.length, 0);
  final List<LaunchRecord> _history = <LaunchRecord>[];

  int get selectedColorIndex => _selectedColorIndex;
  bool get randomColors => _randomColors;
  int get totalLaunched => _totalLaunched;
  FireworkColor get selectedColor => kFireworkColors[_selectedColorIndex];
  List<LaunchRecord> get history => _history;

  int countFor(int colorIndex) => _counts[colorIndex];

  void selectColor(int index) {
    if (index < 0 || index >= kFireworkColors.length) return;
    if (_selectedColorIndex == index && !_randomColors) return;
    _selectedColorIndex = index;
    _randomColors = false;
    notifyListeners();
  }

  void setRandomColors(bool value) {
    if (_randomColors == value) return;
    _randomColors = value;
    notifyListeners();
  }

  int pickColorIndex(Random random) {
    if (_randomColors) return random.nextInt(kFireworkColors.length);
    return _selectedColorIndex;
  }

  void recordLaunch(int colorIndex) {
    if (colorIndex < 0 || colorIndex >= kFireworkColors.length) return;
    _totalLaunched += 1;
    _counts[colorIndex] += 1;
    _history.add(LaunchRecord(colorIndex: colorIndex, at: DateTime.now()));
    if (_history.length > 40) {
      _history.removeAt(0);
    }
    notifyListeners();
  }

  void resetStats() {
    if (_totalLaunched == 0 && _history.isEmpty) return;
    _totalLaunched = 0;
    for (int i = 0; i < _counts.length; i++) {
      _counts[i] = 0;
    }
    _history.clear();
    notifyListeners();
  }
}
