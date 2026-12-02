import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';
import 'poultry_forms.dart';

class PoultrySalesPage extends StatelessWidget {
  const PoultrySalesPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([deps.poultrySales, deps.poultryBatches]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final batches = {
            for (final batch in deps.poultryBatches.items) batch.id: batch.name,
          };
          return CrudPage<PoultrySale>(
            title: l10n.poultrySales,
            icon: Icons.point_of_sale_outlined,
            emptyText: l10n.noSales,
            controller: deps.poultrySales,
            titleOf: (sale) => sale.clientName,
            subtitleOf: (sale) {
              final phone = sale.phone.isEmpty ? '' : ' · ${sale.phone}';
              final batch = batches[sale.batchId];
              return '${sale.weightKg} kg × ${sale.pricePerKg.toStringAsFixed(2)}'
                  ' · ${DateFormat.yMMMd(l10n.localeName).format(sale.date)}'
                  '${batch == null ? '' : ' · $batch'}$phone';
            },
            trailingBuilder: (context, sale) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  sale.total.toStringAsFixed(2),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  sale.paid ? l10n.paid : l10n.unpaid,
                  style: TextStyle(
                    color: sale.paid
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            onForm: (ctx, sale) => poultrySaleForm(
              ctx,
              sale,
              deps.poultryBatches.items,
            ),
          );
        },
      );
}
