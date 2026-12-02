import 'package:flutter/material.dart';

import '../../../core/domain/crud.dart';
import '../../../core/presentation/form_sheet.dart';
import '../../../core/presentation/toast.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';

Map<String, String> _batchOptions(
  AppLocalizations l10n,
  List<PoultryBatch> batches, {
  bool includeAll = false,
}) =>
    {
      if (includeAll) '': l10n.allBatches,
      for (final batch in batches) batch.id: batch.name,
    };

Future<PoultryBatch?> poultryBatchForm(
  BuildContext context,
  PoultryBatch? existing,
) async {
  final l10n = AppLocalizations.of(context);
  final values = await showFormSheet(
    context,
    title: existing == null ? l10n.newBatch : l10n.editBatch,
    fields: [
      Field('name', l10n.batchName),
      Field('initialBirds', l10n.chicksCount, type: TextInputType.number),
      Field('startDate', l10n.startDate, date: true),
      Field('closedAt', l10n.endDate, date: true, required: false),
      Field('notes', l10n.notes, required: false),
    ],
    initial: existing == null
        ? {'startDate': _date(DateTime.now())}
        : {
            'name': existing.name,
            'initialBirds': existing.initialBirds.toString(),
            'startDate': _date(existing.startDate),
            'closedAt':
                existing.closedAt == null ? '' : _date(existing.closedAt!),
            'notes': existing.notes,
          },
  );
  if (values == null || !context.mounted) return null;
  final count = int.tryParse(values['initialBirds'] ?? '');
  final startDate = DateTime.tryParse(values['startDate'] ?? '');
  if (count == null || count <= 0) {
    showToast(context, l10n.positiveNumber, error: true);
    return null;
  }
  if (startDate == null || startDate.isAfter(DateTime.now())) {
    showToast(context, l10n.futureStartDate, error: true);
    return null;
  }
  final closedAtValue = values['closedAt'] ?? '';
  final closedAt =
      closedAtValue.isEmpty ? null : DateTime.tryParse(closedAtValue);
  final candidate = PoultryBatch(
    id: existing?.id ?? newId(),
    name: values['name']!,
    startDate: startDate,
    initialBirds: count,
    closedAt: closedAt,
    notes: values['notes']!,
  );
  if (closedAtValue.isNotEmpty &&
      (closedAt == null ||
          closedAt.isAfter(DateTime.now()) ||
          !candidate.hasValidCycleDuration)) {
    showToast(context, l10n.cycleDurationInvalid, error: true);
    return null;
  }
  return candidate;
}

Future<PoultryCost?> poultryCostForm(
  BuildContext context,
  PoultryCost? existing,
  List<PoultryBatch> batches,
) async {
  final l10n = AppLocalizations.of(context);
  final values = await showFormSheet(
    context,
    title: existing == null ? l10n.newCost : l10n.editCost,
    fields: [
      Field(
        'type',
        l10n.costType,
        options: {
          PoultryCostType.feed.name: l10n.feed,
          PoultryCostType.water.name: l10n.water,
          PoultryCostType.gas.name: l10n.gas,
          PoultryCostType.medicine.name: l10n.medicine,
          PoultryCostType.bedding.name: l10n.bedding,
        },
      ),
      Field(
        'batchId',
        l10n.batch,
        required: false,
        options: _batchOptions(l10n, batches, includeAll: true),
      ),
      Field('name', l10n.costName, required: false),
      Field('quantity', l10n.quantity, type: numType),
      Field('unitPrice', l10n.unitPrice, type: numType),
      Field('disease', l10n.disease, required: false),
      Field('date', l10n.date, date: true),
    ],
    initial: existing == null
        ? {'type': PoultryCostType.feed.name, 'date': _date(DateTime.now())}
        : {
            'type': existing.type.name,
            'batchId': existing.batchId,
            'name': existing.name,
            'quantity': existing.quantity.toString(),
            'unitPrice': existing.unitPrice.toString(),
            'disease': existing.disease,
            'date': _date(existing.date),
          },
  );
  if (values == null || !context.mounted) return null;
  final quantity = _positiveDouble(values['quantity']);
  final unitPrice = _positiveDouble(values['unitPrice']);
  final type = PoultryCostType.values.firstWhere(
    (item) => item.name == values['type'],
  );
  if (quantity == null || unitPrice == null) {
    showToast(context, l10n.positiveNumber, error: true);
    return null;
  }
  if (type == PoultryCostType.medicine &&
      ((values['name'] ?? '').isEmpty || (values['disease'] ?? '').isEmpty)) {
    showToast(context, l10n.requiredField, error: true);
    return null;
  }
  return PoultryCost(
    id: existing?.id ?? newId(),
    date: DateTime.parse(values['date']!),
    type: type,
    quantity: quantity,
    unitPrice: unitPrice,
    batchId: values['batchId'] ?? '',
    name: values['name']!,
    disease: values['disease']!,
  );
}

Future<PoultrySale?> poultrySaleForm(
  BuildContext context,
  PoultrySale? existing,
  List<PoultryBatch> batches,
) async {
  final l10n = AppLocalizations.of(context);
  final values = await showFormSheet(
    context,
    title: existing == null ? l10n.newSale : l10n.editSale,
    fields: [
      Field(
        'batchId',
        l10n.batch,
        required: false,
        options: _batchOptions(l10n, batches, includeAll: true),
      ),
      Field('clientName', l10n.clientName),
      Field('phone', l10n.phone, type: TextInputType.phone, required: false),
      Field('weightKg', l10n.weightKg, type: numType),
      Field('pricePerKg', l10n.pricePerKg, type: numType),
      Field(
        'paid',
        l10n.payment,
        options: {'true': l10n.paid, 'false': l10n.unpaid},
      ),
      Field('date', l10n.date, date: true),
    ],
    initial: existing == null
        ? {'paid': 'false', 'date': _date(DateTime.now())}
        : {
            'batchId': existing.batchId,
            'clientName': existing.clientName,
            'phone': existing.phone,
            'weightKg': existing.weightKg.toString(),
            'pricePerKg': existing.pricePerKg.toString(),
            'paid': existing.paid.toString(),
            'date': _date(existing.date),
          },
  );
  if (values == null || !context.mounted) return null;
  final weight = _positiveDouble(values['weightKg']);
  final price = _positiveDouble(values['pricePerKg']);
  if (weight == null || price == null) {
    showToast(context, l10n.positiveNumber, error: true);
    return null;
  }
  return PoultrySale(
    id: existing?.id ?? newId(),
    date: DateTime.parse(values['date']!),
    clientName: values['clientName']!,
    phone: values['phone']!,
    weightKg: weight,
    pricePerKg: price,
    paid: values['paid'] == 'true',
    batchId: values['batchId'] ?? '',
  );
}

Future<PoultryMortality?> poultryMortalityForm(
  BuildContext context,
  PoultryMortality? existing,
  List<PoultryBatch> batches,
  List<PoultryMortality> mortalities,
) async {
  final l10n = AppLocalizations.of(context);
  final activeBatches = batches.where((batch) => batch.isActive).toList();
  if (existing == null && activeBatches.isEmpty) {
    showToast(context, l10n.noActiveBatches, error: true);
    return null;
  }
  final selectableBatches = existing == null ? activeBatches : batches;
  final values = await showFormSheet(
    context,
    title: existing == null ? l10n.newMortality : l10n.editMortality,
    fields: [
      Field(
        'batchId',
        l10n.batch,
        options: _batchOptions(l10n, selectableBatches),
      ),
      Field('count', l10n.deathCount, type: TextInputType.number),
      Field('date', l10n.date, date: true),
      Field('notes', l10n.notes, required: false),
    ],
    initial: existing == null
        ? {'date': _date(DateTime.now())}
        : {
            'batchId': existing.batchId,
            'count': existing.count.toString(),
            'date': _date(existing.date),
            'notes': existing.notes,
          },
  );
  if (values == null || !context.mounted) return null;
  final count = int.tryParse(values['count'] ?? '');
  if (count == null || count <= 0) {
    showToast(context, l10n.positiveNumber, error: true);
    return null;
  }
  PoultryBatch? batch;
  for (final item in selectableBatches) {
    if (item.id == values['batchId']) {
      batch = item;
      break;
    }
  }
  final selectedBatch = batch;
  if (selectedBatch == null) {
    showToast(context, l10n.noBatches, error: true);
    return null;
  }
  final recordedDeaths = mortalities
      .where(
          (item) => item.batchId == selectedBatch.id && item.id != existing?.id)
      .fold<int>(0, (total, item) => total + item.count);
  if (recordedDeaths + count > selectedBatch.initialBirds) {
    showToast(context, l10n.deathCountTooHigh, error: true);
    return null;
  }
  return PoultryMortality(
    id: existing?.id ?? newId(),
    date: DateTime.parse(values['date']!),
    batchId: selectedBatch.id,
    count: count,
    notes: values['notes']!,
  );
}

double? _positiveDouble(String? value) {
  final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
  return parsed != null && parsed > 0 ? parsed : null;
}

String _date(DateTime value) => value.toIso8601String().substring(0, 10);
