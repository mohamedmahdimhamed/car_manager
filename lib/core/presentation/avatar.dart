import 'package:flutter/material.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key, this.radius = 20});
  final String name;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final txt = parts.isEmpty
        ? '?'
        : (parts.length == 1 ? parts.first[0] : parts.first[0] + parts.last[0])
            .toUpperCase();
    final hue =
        (name.codeUnits.fold<int>(0, (a, b) => a * 31 + b) % 360).toDouble();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CircleAvatar(
      radius: radius,
      backgroundColor:
          HSLColor.fromAHSL(1, hue, 0.5, dark ? 0.3 : 0.85).toColor(),
      child: Text(txt,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: HSLColor.fromAHSL(1, hue, 0.6, dark ? 0.85 : 0.25)
                  .toColor())),
    );
  }
}
