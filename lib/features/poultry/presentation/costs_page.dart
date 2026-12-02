import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';
import 'poultry_forms.dart';

class PoultryCostsPage extends StatelessWidget {
  const PoultryCostsPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([deps.poultryCosts, deps.poultryBatches]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final batches = {
            for (final batch in deps.poultryBatches.items) batch.id: batch.name,
          };
          return CrudPage<PoultryCost>(
            title: l10n.poultryCosts,
            icon: Icons.receipt_long_outlined,
            emptyText: l10n.noCosts,
            controller: deps.poultryCosts,
            titleOf: (cost) => cost.name.isEmpty
                ? _typeName(l10n, cost.type)
                : '${_typeName(l10n, cost.type)} · ${cost.name}',
            subtitleOf: (cost) {
              final batchName = batches[cost.batchId];
              final disease = cost.disease.isEmpty ? '' : ' · ${cost.disease}';
              final batch = batchName == null ? '' : ' · $batchName';
              return '${cost.quantity} × ${cost.unitPrice.toStringAsFixed(2)}'
                  ' · ${cost.total.toStringAsFixed(2)}'
                  ' · ${DateFormat.yMMMd(l10n.localeName).format(cost.date)}'
                  '$disease$batch';
            },
            onForm: (ctx, cost) => poultryCostForm(
              ctx,
              cost,
              deps.poultryBatches.items,
            ),
          );
        },
      );
}

String _typeName(AppLocalizations l10n, PoultryCostType type) => switch (type) {
      PoultryCostType.feed => l10n.feed,
      PoultryCostType.water => l10n.water,
      PoultryCostType.gas => l10n.gas,
      PoultryCostType.medicine => l10n.medicine,
      PoultryCostType.bedding => l10n.bedding,
    };
