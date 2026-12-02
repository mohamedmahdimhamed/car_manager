import 'package:flutter/material.dart';

void showToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_outline,
  bool error = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final cs = Theme.of(context).colorScheme;
  final bg = error ? cs.errorContainer : cs.inverseSurface;
  final fg = error ? cs.onErrorContainer : cs.onInverseSurface;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: bg,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 3),
      content: Row(children: [
        Icon(icon, color: fg, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: TextStyle(color: fg))),
      ]),
      action: actionLabel == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: cs.inversePrimary,
              onPressed: onAction ?? () {}),
    ));
}
