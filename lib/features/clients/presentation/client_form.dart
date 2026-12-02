import 'package:flutter/material.dart';
import '../../../core/domain/crud.dart';
import '../../../core/presentation/form_sheet.dart';
import '../domain/client.dart';
import '../../../l10n/app_localizations.dart';

Future<Client?> clientForm(BuildContext ctx, Client? e) async {
  final l10n = AppLocalizations.of(ctx);
  final v = await showFormSheet(ctx,
      title: e == null ? l10n.newClient : l10n.editClient,
      fields: [
        Field('name', l10n.clientName),
        Field('phone', l10n.phone, type: TextInputType.phone, required: false),
        Field('notes', l10n.notes, required: false),
      ],
      initial: e == null
          ? {}
          : {'name': e.name, 'phone': e.phone, 'notes': e.notes});
  if (v == null) return null;
  return Client(
      id: e?.id ?? newId(),
      name: v['name']!,
      phone: v['phone']!,
      notes: v['notes']!);
}
