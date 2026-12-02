import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';
import 'poultry_forms.dart';

class PoultryMortalityPage extends StatelessWidget {
  const PoultryMortalityPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable:
            Listenable.merge([deps.poultryMortalities, deps.poultryBatches]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final batches = {
            for (final batch in deps.poultryBatches.items) batch.id: batch.name,
          };
          return CrudPage<PoultryMortality>(
            title: l10n.mortality,
            icon: Icons.monitor_heart_outlined,
            emptyText: l10n.noMortalities,
            controller: deps.poultryMortalities,
            titleOf: (record) =>
                '${record.count} · ${batches[record.batchId] ?? l10n.batch}',
            subtitleOf: (record) {
              final notes = record.notes.isEmpty ? '' : ' · ${record.notes}';
              return '${DateFormat.yMMMd(l10n.localeName).format(record.date)}'
                  '$notes';
            },
            onForm: (ctx, record) => poultryMortalityForm(
              ctx,
              record,
              deps.poultryBatches.items,
              deps.poultryMortalities.items,
            ),
          );
        },
      );
}
