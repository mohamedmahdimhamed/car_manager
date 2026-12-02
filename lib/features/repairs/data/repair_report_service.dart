import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../domain/repair.dart';

class RepairReportService {
  const RepairReportService();

  Future<void> previewAndShare(Repair repair) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat.yMMMd();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('Vehicle repair work order',
                style:
                    pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Vehicle: ${repair.vehicleName}'),
          pw.Text('Registration: ${repair.registration}'),
          pw.Text('Category: ${repairCategoryLabel(repair.category)}'),
          pw.Text('Date: ${dateFormat.format(repair.repairDate)}'),
          pw.Text('Mileage: ${repair.mileage} km'),
          pw.Text('Status: ${repairStatusLabel(repair.status)}'),
          pw.SizedBox(height: 16),
          pw.Text('Problem',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(repair.problem.isEmpty ? '-' : repair.problem),
          pw.SizedBox(height: 8),
          pw.Text('Diagnosis',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(repair.diagnosis.isEmpty ? '-' : repair.diagnosis),
          pw.SizedBox(height: 16),
          pw.Text('Technician and labor',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Technician: ${repair.technicianName}'),
          pw.Text('Contact: ${repair.technicianContact}'),
          pw.Text('Work: ${repair.workDescription}'),
          pw.Text('Duration: ${repair.laborDurationHours} hours'),
          pw.Text('Hourly rate: ${repair.hourlyRate.toStringAsFixed(2)}'),
          pw.SizedBox(height: 16),
          pw.Text('Materials',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Common name',
              'Technical name',
              'Reference',
              'Qty',
              'Unit',
              'Total'
            ],
            data: repair.materials
                .map((material) => [
                      material.commonName,
                      material.technicalName,
                      material.reference,
                      material.quantity.toString(),
                      material.unitPrice.toStringAsFixed(2),
                      material.total.toStringAsFixed(2),
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Financial summary',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(
              'Materials total: ${repair.materialsTotal.toStringAsFixed(2)}'),
          pw.Text('Labor total: ${repair.laborTotal.toStringAsFixed(2)}'),
          pw.Text(
              'Additional expenses: ${repair.additionalExpenses.toStringAsFixed(2)}'),
          pw.Text('Discount: ${repair.discount.toStringAsFixed(2)}'),
          pw.Text('Tax: ${repair.taxAmount.toStringAsFixed(2)}'),
          pw.Text('Final cost: ${repair.finalCost.toStringAsFixed(2)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(
              'Payment status: ${repairPaymentStatusLabel(repair.paymentStatus)}'),
          pw.SizedBox(height: 16),
          pw.Text('Notes', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(repair.notes.isEmpty ? '-' : repair.notes),
          pw.Text(
              'Next maintenance: ${repair.nextMaintenanceDate == null ? '-' : dateFormat.format(repair.nextMaintenanceDate!)}'),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }
}
