import 'package:flutter/material.dart';

import '../../../core/di.dart';
import '../../../core/presentation/drawer_menu_button.dart';
import '../domain/repair.dart';
import 'repair_form_page.dart';
import 'repair_detail_page.dart';

class RepairListPage extends StatefulWidget {
  const RepairListPage(this.deps, {super.key});

  final AppDeps deps;

  @override
  State<RepairListPage> createState() => _RepairListPageState();
}

class _RepairListPageState extends State<RepairListPage> {
  String _query = '';
  RepairCategory? _category;
  RepairStatus? _status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: const Text('Repairs'),
        actions: [
          IconButton(
            tooltip: 'Create repair',
            icon: const Icon(Icons.add),
            onPressed: () async {
              final repair = await Navigator.push<Repair>(
                context,
                MaterialPageRoute(builder: (_) => RepairFormPage()),
              );
              if (repair != null) {
                await widget.deps.repairs.save(repair);
              }
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.deps.repairs,
        builder: (context, _) {
          var repairs = widget.deps.repairs.items;
          if (_category != null) {
            repairs =
                repairs.where((item) => item.category == _category).toList();
          }
          if (_status != null) {
            repairs = repairs.where((item) => item.status == _status).toList();
          }
          if (_query.trim().isNotEmpty) {
            final value = _query.toLowerCase().trim();
            repairs = repairs
                .where((item) =>
                    item.vehicleName.toLowerCase().contains(value) ||
                    item.registration.toLowerCase().contains(value) ||
                    item.problem.toLowerCase().contains(value) ||
                    item.diagnosis.toLowerCase().contains(value))
                .toList();
          }

          if (widget.deps.repairs.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search vehicle, registration or problem',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('All categories'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Mechanical'),
                      selected: _category == RepairCategory.mechanical,
                      onSelected: (_) =>
                          setState(() => _category = RepairCategory.mechanical),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Electrical'),
                      selected: _category == RepairCategory.electrical,
                      onSelected: (_) =>
                          setState(() => _category = RepairCategory.electrical),
                    ),
                    const SizedBox(width: 16),
                    FilterChip(
                      label: const Text('All statuses'),
                      selected: _status == null,
                      onSelected: (_) => setState(() => _status = null),
                    ),
                    const SizedBox(width: 8),
                    for (final status in RepairStatus.values) ...[
                      FilterChip(
                        label: Text(repairStatusLabel(status)),
                        selected: _status == status,
                        onSelected: (_) => setState(() => _status = status),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: repairs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.build_circle_outlined,
                                size: 72, color: colorScheme.outline),
                            const SizedBox(height: 12),
                            const Text('No repair work orders found'),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        itemCount: repairs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final repair = repairs[index];
                          return Card(
                            margin: EdgeInsets.zero,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor:
                                    repair.category == RepairCategory.mechanical
                                        ? colorScheme.primaryContainer
                                        : colorScheme.tertiaryContainer,
                                child: Icon(
                                  repair.category == RepairCategory.mechanical
                                      ? Icons.settings_outlined
                                      : Icons.electrical_services_outlined,
                                  color: repair.category ==
                                          RepairCategory.mechanical
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onTertiaryContainer,
                                ),
                              ),
                              title: Text(
                                '${repair.vehicleName} · ${repair.registration}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                  '${repairStatusLabel(repair.status)} · ${repairCategoryLabel(repair.category)}\n${repair.problem.isEmpty ? 'No problem description' : repair.problem}'),
                              isThreeLine: true,
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    repair.finalCost.toStringAsFixed(2),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  Text(repairPaymentStatusLabel(
                                      repair.paymentStatus)),
                                ],
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RepairDetailPage(
                                    deps: widget.deps,
                                    repairId: repair.id,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
