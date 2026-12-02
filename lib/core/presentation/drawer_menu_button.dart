import 'package:drawer_pro/drawer_pro.dart';
import 'package:flutter/material.dart';

Widget? drawerMenuButton(BuildContext context) {
  final drawer = DrawerPro.of(context);
  if (drawer == null) return null;

  return IconButton(
    tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
    icon: const Icon(Icons.menu),
    onPressed: drawer.open,
  );
}
