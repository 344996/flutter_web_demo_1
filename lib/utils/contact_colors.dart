import 'package:flutter/cupertino.dart';

class ContactColors {
  static const Map<String, Color> colors = {
    'blue': CupertinoColors.systemBlue,
    'green': CupertinoColors.systemGreen,
    'orange': CupertinoColors.systemOrange,
    'red': CupertinoColors.systemRed,
    'purple': CupertinoColors.systemPurple,
    'pink': CupertinoColors.systemPink,
    'teal': CupertinoColors.systemTeal,
    'indigo': CupertinoColors.systemIndigo,
  };

  static const List<String> colorNames = [
    'blue',
    'green', 
    'orange',
    'red',
    'purple',
    'pink',
    'teal',
    'indigo',
  ];

  static Color getColor(String colorName) {
    return colors[colorName] ?? CupertinoColors.systemBlue;
  }

  static String getColorName(Color color) {
    for (var entry in colors.entries) {
      if (entry.value == color) {
        return entry.key;
      }
    }
    return 'blue';
  }
}
