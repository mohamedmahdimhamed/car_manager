import 'package:flutter/material.dart';
import '../../../core/presentation/crud_controller.dart';
import '../../../core/presentation/toast.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/trip.dart';

Future<void> togglePaid(
    BuildContext ctx, CrudController<Trip> c, Trip t) async {
  final updated = t.copyWith(paid: !t.paid);
  await c.save(updated);
  if (!ctx.mounted) return;
  final l10n = AppLocalizations.of(ctx);
  showToast(
    ctx,
    updated.paid ? l10n.markedPaid : l10n.markedUnpaid,
    icon: updated.paid ? Icons.payments_outlined : Icons.schedule,
    actionLabel: l10n.undo,
    onAction: () => c.save(t),
  );
}

class PaymentChip extends StatelessWidget {
  const PaymentChip({super.key, required this.paid, required this.onTap});
  final bool paid;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = paid ? Colors.green.withValues(alpha: 0.18) : cs.errorContainer;
    final fg = paid
        ? (dark ? Colors.green.shade300 : Colors.green.shade800)
        : cs.onErrorContainer;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(paid ? Icons.check_circle : Icons.schedule, size: 12, color: fg),
          const SizedBox(width: 3),
          Text(
              paid
                  ? AppLocalizations.of(context).paid
                  : AppLocalizations.of(context).unpaid,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
        ]),
      ),
    );
  }
}
