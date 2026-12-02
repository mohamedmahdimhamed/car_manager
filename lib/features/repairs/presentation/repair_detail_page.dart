import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/di.dart';
import '../../../core/presentation/toast.dart';
import '../data/repair_report_service.dart';
import '../domain/repair.dart';
import 'repair_form_page.dart';

class RepairDetailPage extends StatelessWidget {
  const RepairDetailPage(
      {super.key, required this.deps, required this.repairId});

  final AppDeps deps;
  final String repairId;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();

    return ListenableBuilder(
      listenable: deps.repairs,
      builder: (context, _) {
        final matches = deps.repairs.items.where((item) => item.id == repairId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Repair not found')),
          );
        }

        final repair = matches.first;
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(
                'Repair ${repair.registration.isEmpty ? repair.id : repair.registration}'),
            actions: [
              IconButton(
                tooltip: 'Edit repair',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final updated = await Navigator.push<Repair>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RepairFormPage(repair: repair),
                    ),
                  );
                  if (updated != null) {
                    await deps.repairs.save(updated);
                    if (context.mounted) showToast(context, 'Repair updated');
                  }
                },
              ),
              IconButton(
                tooltip: 'Delete repair',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete repair?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await deps.repairs.remove(repair.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
              IconButton(
                tooltip: 'Export PDF',
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () =>
                    const RepairReportService().previewAndShare(repair),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(repair.vehicleName,
                                style: Theme.of(context).textTheme.titleLarge),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: repair.status == RepairStatus.completed
                                  ? colorScheme.primaryContainer
                                  : colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(repairStatusLabel(repair.status)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                          '${repair.registration} · ${repairCategoryLabel(repair.category)}'),
                      Text(
                          '${dateFormat.format(repair.repairDate)} · ${repair.mileage} km'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _DetailSection(
                title: 'Problem and diagnosis',
                children: [
                  _DetailRow('Problem', repair.problem),
                  _DetailRow('Diagnosis', repair.diagnosis),
                ],
              ),
              _DetailSection(
                title: 'Technician and labor',
                children: [
                  _DetailRow('Technician', repair.technicianName),
                  _DetailRow('Contact', repair.technicianContact),
                  _DetailRow('Work', repair.workDescription),
                  _DetailRow('Duration', '${repair.laborDurationHours} hours'),
                  _DetailRow(
                      'Hourly rate', repair.hourlyRate.toStringAsFixed(2)),
                  _DetailRow(
                      'Labor total', repair.laborTotal.toStringAsFixed(2)),
                ],
              ),
              _DetailSection(
                title: 'Materials and spare parts',
                children: repair.materials.isEmpty
                    ? [const Text('No materials recorded.')]
                    : repair.materials
                        .map((material) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(material.commonName),
                                subtitle: Text(
                                  '${material.technicalName.isEmpty ? '-' : material.technicalName}\n${material.brand.isEmpty ? '-' : material.brand} · ${material.reference.isEmpty ? '-' : material.reference}\nSupplier: ${material.supplier.isEmpty ? '-' : material.supplier}\nWarranty: ${material.warranty.isEmpty ? '-' : material.warranty}',
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('Qty ${material.quantity}'),
                                    Text(material.total.toStringAsFixed(2),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                                isThreeLine: true,
                              ),
                            ))
                        .toList(),
              ),
              _DetailSection(
                title: 'Financial summary',
                children: [
                  _DetailRow('Materials total',
                      repair.materialsTotal.toStringAsFixed(2)),
                  _DetailRow(
                      'Labor total', repair.laborTotal.toStringAsFixed(2)),
                  _DetailRow('Additional expenses',
                      repair.additionalExpenses.toStringAsFixed(2)),
                  _DetailRow('Discount', repair.discount.toStringAsFixed(2)),
                  _DetailRow('Tax', repair.taxAmount.toStringAsFixed(2)),
                  const Divider(),
                  _DetailRow(
                      'Final repair cost', repair.finalCost.toStringAsFixed(2),
                      emphasized: true),
                  _DetailRow('Payment',
                      repairPaymentStatusLabel(repair.paymentStatus)),
                ],
              ),
              _DetailSection(
                title: 'Additional information',
                children: [
                  _DetailRow('Notes', repair.notes),
                  _DetailRow(
                    'Next maintenance',
                    repair.nextMaintenanceDate == null
                        ? '-'
                        : dateFormat.format(repair.nextMaintenanceDate!),
                  ),
                  _DetailRow('Before photos', '${repair.beforePhotos.length}'),
                  _DetailRow('After photos', '${repair.afterPhotos.length}'),
                  _DetailRow('Documents', '${repair.documents.length}'),
                ],
              ),
              _DetailSection(
                title: 'Attachments',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final file = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (file != null) {
                            await deps.repairs.save(repair.copyWith(
                              beforePhotos: [...repair.beforePhotos, file.path],
                            ));
                          }
                        },
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('Before photo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final file = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (file != null) {
                            await deps.repairs.save(repair.copyWith(
                              afterPhotos: [...repair.afterPhotos, file.path],
                            ));
                          }
                        },
                        icon: const Icon(Icons.photo_outlined),
                        label: const Text('After photo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await FilePicker.platform.pickFiles();
                          final paths = result?.files
                                  .where((file) => file.path != null)
                                  .map((file) => file.path!)
                                  .toList() ??
                              const <String>[];
                          if (paths.isNotEmpty) {
                            await deps.repairs.save(repair.copyWith(
                              documents: [...repair.documents, ...paths],
                            ));
                          }
                        },
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Invoice / document'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: children),
              ),
            ),
          ],
        ),
      );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.emphasized = false});
  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: Text(label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            Expanded(
              child: Text(value.isEmpty ? '-' : value,
                  textAlign: TextAlign.end,
                  style: emphasized
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : null),
            ),
          ],
        ),
      );
}
