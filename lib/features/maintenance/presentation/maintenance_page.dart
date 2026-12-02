import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/crud.dart';
import '../../../core/presentation/crud_controller.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../core/presentation/form_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/service_record.dart';

final _d = DateFormat.yMMMd();
String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Widget maintenancePage(CrudController<ServiceRecord> c) => Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return CrudPage<ServiceRecord>(
          title: l10n.service,
          icon: Icons.build_outlined,
          emptyText: l10n.noServiceRecords,
          controller: c,
          titleOf: (e) => e.title,
          subtitleOf: (e) =>
              '${_d.format(e.date)}  ·  ${e.odometer} km${e.nextDate == null ? '' : '\n${l10n.next}: ${_d.format(e.nextDate!)}'}',
          trailingOf: (e) => e.cost.toStringAsFixed(2),
          onForm: (ctx, e) async {
            final v = await showFormSheet(
              ctx,
              title: e == null ? l10n.newService : l10n.editService,
              fields: [
                Field('title', l10n.serviceTitle),
                Field('date', l10n.date, date: true),
                Field('odo', l10n.odometerKm, type: TextInputType.number),
                Field('cost', l10n.cost, type: numType),
                Field('next', l10n.nextDueDate, date: true, required: false),
              ],
              initial: e == null
                  ? {'date': _iso(DateTime.now())}
                  : {
                      'title': e.title,
                      'date': _iso(e.date),
                      'odo': '${e.odometer}',
                      'cost': '${e.cost}',
                      'next': e.nextDate == null ? '' : _iso(e.nextDate!),
                    },
            );
            if (v == null) return null;
            return ServiceRecord(
              id: e?.id ?? newId(),
              title: v['title']!,
              date: DateTime.parse(v['date']!),
              odometer: int.parse(v['odo']!),
              cost: dbl(v['cost']!),
              nextDate: v['next']!.isEmpty ? null : DateTime.parse(v['next']!),
            );
          },
        );
      },
    );
