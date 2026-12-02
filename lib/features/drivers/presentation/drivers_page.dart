import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/domain/crud.dart';
import '../../../core/presentation/crud_controller.dart';
import '../../../core/presentation/avatar.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../core/presentation/form_sheet.dart';
import '../domain/driver.dart';
import '../../../l10n/app_localizations.dart';

final _d = DateFormat.yMMMd();
String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

Widget driversPage(CrudController<Driver> c) => Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return CrudPage<Driver>(
          title: l10n.drivers,
          icon: Icons.person_outline,
          emptyText: l10n.noDrivers,
          controller: c,
          leadingOf: (e) => InitialsAvatar(e.name),
          titleOf: (e) => e.name,
          subtitleOf: (e) =>
              '${l10n.license} ${e.licenseNo}  ·  ${l10n.expires} ${_d.format(e.licenseExpiry)}',
          trailingOf: (e) => e.phone,
          onForm: (ctx, e) async {
            final v = await showFormSheet(
              ctx,
              title: e == null ? l10n.newDriver : l10n.editDriver,
              fields: [
                Field('name', l10n.fullName),
                Field('phone', l10n.phone,
                    type: TextInputType.phone, required: false),
                Field('license', l10n.licenseNumber),
                Field('expiry', l10n.licenseExpiry, date: true),
              ],
              initial: e == null
                  ? {}
                  : {
                      'name': e.name,
                      'phone': e.phone,
                      'license': e.licenseNo,
                      'expiry': _iso(e.licenseExpiry),
                    },
            );
            if (v == null) return null;
            return Driver(
              id: e?.id ?? newId(),
              name: v['name']!,
              phone: v['phone']!,
              licenseNo: v['license']!,
              licenseExpiry: DateTime.parse(v['expiry']!),
            );
          },
        );
      },
    );
