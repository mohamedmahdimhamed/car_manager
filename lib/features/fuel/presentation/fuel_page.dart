import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/crud.dart';
import '../../../core/presentation/crud_controller.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../core/presentation/form_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/fuel_log.dart';

final _d = DateFormat.yMMMd();
String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Widget fuelPage(CrudController<FuelLog> c) => Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return CrudPage<FuelLog>(
          title: l10n.fuel,
          icon: Icons.local_gas_station_outlined,
          emptyText: l10n.noFillUps,
          controller: c,
          titleOf: (e) =>
              '${e.liters.toStringAsFixed(1)} L  ·  ${e.station.isEmpty ? l10n.fillUp : e.station}',
          subtitleOf: (e) => '${_d.format(e.date)}  ·  ${e.odometer} km',
          trailingOf: (e) => e.total.toStringAsFixed(2),
          onForm: (ctx, e) async {
            final v = await showFormSheet(
              ctx,
              title: e == null ? l10n.newFillUp : l10n.editFillUp,
              fields: [
                Field('date', l10n.date, date: true),
                Field('liters', l10n.liters, type: numType),
                Field('price', l10n.pricePerLiter, type: numType),
                Field('odo', l10n.odometerKm, type: TextInputType.number),
                Field('station', l10n.station, required: false),
              ],
              initial: e == null
                  ? {'date': _iso(DateTime.now())}
                  : {
                      'date': _iso(e.date),
                      'liters': '${e.liters}',
                      'price': '${e.pricePerLiter}',
                      'odo': '${e.odometer}',
                      'station': e.station,
                    },
            );
            if (v == null) return null;
            return FuelLog(
              id: e?.id ?? newId(),
              date: DateTime.parse(v['date']!),
              liters: dbl(v['liters']!),
              pricePerLiter: dbl(v['price']!),
              odometer: int.parse(v['odo']!),
              station: v['station']!,
            );
          },
        );
      },
    );
