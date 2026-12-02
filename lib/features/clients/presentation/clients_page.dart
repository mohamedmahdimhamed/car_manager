import 'package:flutter/material.dart';
import '../../../core/di.dart';
import '../../../core/presentation/avatar.dart';
import '../../../core/presentation/crud_page.dart';
import '../domain/client.dart';
import 'client_detail_page.dart';
import 'client_form.dart';
import '../../../l10n/app_localizations.dart';

Widget clientsPage(AppDeps deps) => ListenableBuilder(
      listenable: deps.trips,
      builder: (context, __) {
        final l10n = AppLocalizations.of(context);
        return CrudPage<Client>(
          title: l10n.clients,
          icon: Icons.business_center_outlined,
          emptyText: l10n.noClients,
          controller: deps.clients,
          leadingOf: (e) => InitialsAvatar(e.name),
          titleOf: (e) => e.name,
          subtitleOf: (e) {
            final ts = deps.trips.items.where((t) => t.clientId == e.id);
            final km = ts.fold<double>(0, (s, t) => s + t.distanceKm);
            return '${l10n.tripCount(ts.length)}  ·  ${l10n.kilometers(km.toStringAsFixed(0))}${e.phone.isEmpty ? '' : '  ·  ${e.phone}'}';
          },
          onOpen: (ctx, e) => Navigator.push(ctx,
              MaterialPageRoute(builder: (_) => ClientDetailPage(deps, e.id))),
          onForm: clientForm,
        );
      },
    );
