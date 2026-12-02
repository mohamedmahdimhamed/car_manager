import 'package:flutter/material.dart';
import '../domain/crud.dart';
import 'toast.dart';
import 'crud_controller.dart';
import 'app_states.dart';
import 'drawer_menu_button.dart';
import '../theme.dart';
import '../../l10n/app_localizations.dart';

class CrudPage<T extends Entity> extends StatelessWidget {
  const CrudPage({
    super.key,
    required this.title,
    required this.icon,
    required this.emptyText,
    required this.controller,
    required this.titleOf,
    required this.subtitleOf,
    required this.onForm,
    this.trailingOf,
    this.actionsBuilder,
    this.onOpen,
    this.leadingOf,
    this.trailingBuilder,
    this.itemsFilter,
    this.listHeaderBuilder,
    this.filteredEmptyText,
  });

  final String title, emptyText;
  final IconData icon;
  final CrudController<T> controller;
  final String Function(T) titleOf, subtitleOf;
  final String Function(T)? trailingOf;
  final List<Widget> Function(BuildContext)? actionsBuilder;
  final Widget Function(T)? leadingOf;
  final Widget Function(BuildContext, T)? trailingBuilder;
  final List<T> Function(List<T>)? itemsFilter;
  final Widget Function(BuildContext)? listHeaderBuilder;
  final String? filteredEmptyText;
  final void Function(BuildContext, T)?
      onOpen; // tap opens details instead of edit
  final Future<T?> Function(BuildContext, T?) onForm;

  Future<void> _edit(BuildContext ctx, [T? item]) async {
    final result = await onForm(ctx, item);
    if (result == null) return;
    await controller.save(result);
    if (ctx.mounted) {
      showToast(
          ctx,
          item == null
              ? AppLocalizations.of(ctx).addedSuccessfully
              : AppLocalizations.of(ctx).changesSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: Text(title),
        actions: actionsBuilder?.call(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.add),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, __) {
          if (controller.loading) {
            return AppLoadingState(message: l10n.loadingRecords);
          }
          if (controller.items.isEmpty) {
            return AppEmptyState(
              icon: icon,
              title: emptyText,
              message: l10n.addRecordMessage,
              actionLabel: l10n.addRecordAction,
              onAction: () => _edit(context),
            );
          }
          return LayoutBuilder(builder: (_, constraints) {
            final items =
                itemsFilter?.call(controller.items) ?? controller.items;
            final horizontal =
                constraints.maxWidth >= 840 ? 24.0 : AppSpacing.page;
            final maxWidth =
                constraints.maxWidth >= 1000 ? 920.0 : double.infinity;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 96),
                  itemCount: items.length +
                      (listHeaderBuilder == null ? 0 : 1) +
                      (items.isEmpty && listHeaderBuilder != null ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm + 2),
                  itemBuilder: (_, i) {
                    if (listHeaderBuilder != null && i == 0) {
                      return listHeaderBuilder!(context);
                    }
                    final itemIndex = i - (listHeaderBuilder == null ? 0 : 1);
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(filteredEmptyText ?? emptyText),
                        ),
                      );
                    }
                    final e = items[itemIndex];
                    return Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                        child: Icon(Icons.delete_outline,
                            color: cs.onErrorContainer),
                      ),
                      confirmDismiss: (_) async =>
                          await showDialog<bool>(
                            context: context,
                            builder: (d) => AlertDialog(
                              title: Text(l10n.deleteEntryTitle),
                              content: Text(l10n.deleteEntryMessage),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(d, false),
                                  child: Text(l10n.cancel),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(d, true),
                                  child: Text(l10n.delete),
                                ),
                              ],
                            ),
                          ) ??
                          false,
                      onDismissed: (_) async {
                        await controller.remove(e.id);
                        if (context.mounted) {
                          showToast(
                            context,
                            l10n.deleted,
                            icon: Icons.delete_outline,
                            actionLabel: l10n.undo,
                            onAction: () => controller.save(e),
                          );
                        }
                      },
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          leading: leadingOf?.call(e) ??
                              CircleAvatar(
                                backgroundColor: cs.primaryContainer,
                                child: Icon(icon, color: cs.onPrimaryContainer),
                              ),
                          title: Text(
                            titleOf(e),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(subtitleOf(e)),
                          ),
                          trailing: trailingBuilder != null
                              ? trailingBuilder!(context, e)
                              : trailingOf == null
                                  ? null
                                  : Text(
                                      trailingOf!(e),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                          onTap: () => onOpen != null
                              ? onOpen!(context, e)
                              : _edit(context, e),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
