import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import 'number_to_words.dart';

class PdfGenerator {
  static Future<void> printInvoice(Job job, GarageProfile profile) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => _buildInvoicePage(job, profile),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  static Future<void> printMechanicCopy(Job job, GarageProfile profile) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => _buildMechanicCopyPage(job, profile),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  static pw.Widget _buildInvoicePage(Job job, GarageProfile profile) {
    final isPaid = job.status == JobStatus.completed;

    return pw.Stack(
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(job, profile),
            pw.SizedBox(height: 16),

            // Customer & Vehicle Info
            _buildCustomerVehicleInfo(job),
            pw.SizedBox(height: 16),

            // Items Table
            _buildItemsTable(job),
            pw.SizedBox(height: 16),

            // Totals
            _buildTotals(job),
            pw.SizedBox(height: 16),

            // Amount in Words
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'Amount in Words: ${NumberToWords.convert(job.total)}',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.Spacer(),

            // Terms
            if (profile.termsAndConditions != null &&
                profile.termsAndConditions!.isNotEmpty) ...[
              pw.Text(
                'Terms & Conditions:',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                profile.termsAndConditions!,
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],

            pw.SizedBox(height: 24),

            // Signature
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 120,
                      height: 1,
                      color: PdfColors.grey400,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text('Customer Signature', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 120,
                      height: 1,
                      color: PdfColors.grey400,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text('Authorized Signature', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ],
            ),
          ],
        ),
        if (isPaid)
          pw.Positioned(
            top: 200,
            left: 100,
            child: pw.Transform.rotate(
              angle: -0.3,
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.green800, width: 3),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Text(
                  'PAID',
                  style: pw.TextStyle(
                    fontSize: 48,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  static pw.Widget _buildMechanicCopyPage(Job job, GarageProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Header
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text(
                profile.shopName,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'MECHANIC COPY',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 16),

        // Job Info
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Job #: ${job.jobNumber}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Vehicle: ${job.vehicleNumber}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 8),
              if (job.vehicleMake != null || job.vehicleModel != null)
                pw.Text(
                    'Model: ${job.vehicleMake ?? ''} ${job.vehicleModel ?? ''}'),
              if (job.kmReading != null) pw.Text('KM Reading: ${job.kmReading}'),
              if (job.fuelLevel != null)
                pw.Text('Fuel Level: ${job.fuelLevel!.displayName}'),
              if (job.assignedMechanic != null)
                pw.Text('Assigned To: ${job.assignedMechanic}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ),
        pw.SizedBox(height: 16),

        // Complaints
        if (job.complaints != null && job.complaints!.isNotEmpty) ...[
          pw.Text(
            'Customer Complaints:',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(job.complaints!),
          ),
          pw.SizedBox(height: 16),
        ],

        // Parts & Consumables
        if (job.spares.isNotEmpty || job.lubes.isNotEmpty) ...[
          pw.Text(
            'Parts & Consumables:',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          ...job.spares.map((item) => _buildChecklistItem(item.name, item.quantity)),
          ...job.lubes.map((item) => _buildChecklistItem(item.name, item.quantity)),
          pw.SizedBox(height: 16),
        ],

        // Service Checklist
        if (job.services.isNotEmpty) ...[
          pw.Text(
            'Service Checklist:',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          ...job.services.map((item) => _buildChecklistItem(item.name, item.quantity)),
        ],

        pw.Spacer(),

        // Signature
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 120,
                  height: 1,
                  color: PdfColors.grey400,
                ),
                pw.SizedBox(height: 4),
                pw.Text('Mechanic Signature', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Container(
                  width: 80,
                  height: 1,
                  color: PdfColors.grey400,
                ),
                pw.SizedBox(height: 4),
                pw.Text('Date', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildChecklistItem(String name, double qty) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Container(
            width: 16,
            height: 16,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600),
              borderRadius: pw.BorderRadius.circular(2),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Text(name)),
          pw.Text('Qty: ${qty.toStringAsFixed(qty == qty.roundToDouble() ? 0 : 1)}'),
        ],
      ),
    );
  }

  static pw.Widget _buildHeader(Job job, GarageProfile profile) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  profile.shopName,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (profile.address != null)
                  pw.Text(profile.address!, style: const pw.TextStyle(fontSize: 10)),
                if (profile.phone != null)
                  pw.Text('Phone: ${profile.phone}', style: const pw.TextStyle(fontSize: 10)),
                if (profile.gstNumber != null)
                  pw.Text('GST: ${profile.gstNumber}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.indigo800,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    job.status.documentTitle,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text('No: ${job.jobNumber}', style: const pw.TextStyle(fontSize: 10)),
                pw.Text(
                  'Date: ${job.createdAt.day}/${job.createdAt.month}/${job.createdAt.year}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        pw.Divider(color: PdfColors.grey400),
      ],
    );
  }

  static pw.Widget _buildCustomerVehicleInfo(Job job) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Customer Details',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                pw.SizedBox(height: 4),
                pw.Text('Name: ${job.customerName}', style: const pw.TextStyle(fontSize: 10)),
                if (job.customerPhone != null)
                  pw.Text('Phone: ${job.customerPhone}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Vehicle Details',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                pw.SizedBox(height: 4),
                pw.Text('Reg No: ${job.vehicleNumber}', style: const pw.TextStyle(fontSize: 10)),
                if (job.vehicleMake != null || job.vehicleModel != null)
                  pw.Text('Model: ${job.vehicleMake ?? ''} ${job.vehicleModel ?? ''}',
                      style: const pw.TextStyle(fontSize: 10)),
                if (job.kmReading != null)
                  pw.Text('KM: ${job.kmReading}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(Job job) {
    final allItems = job.items;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      columnWidths: {
        0: const pw.FlexColumnWidth(0.5),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _tableHeader('#'),
            _tableHeader('Description'),
            _tableHeader('Qty'),
            _tableHeader('Rate'),
            _tableHeader('Amount'),
          ],
        ),
        ...allItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return pw.TableRow(
            children: [
              _tableCell('${index + 1}'),
              _tableCell(item.name),
              _tableCell(item.quantity.toStringAsFixed(
                  item.quantity == item.quantity.roundToDouble() ? 0 : 1)),
              _tableCell('₹${item.unitPrice.toStringAsFixed(2)}'),
              _tableCell('₹${item.total.toStringAsFixed(2)}'),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _tableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _tableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
    );
  }

  static pw.Widget _buildTotals(Job job) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              _totalRow('Subtotal', '₹${job.subtotal.toStringAsFixed(2)}'),
              if (job.discount > 0)
                _totalRow('Discount', '-₹${job.discount.toStringAsFixed(2)}'),
              pw.Divider(color: PdfColors.grey400),
              _totalRow('Total', '₹${job.total.toStringAsFixed(2)}', bold: true),
              if (job.amountPaid > 0)
                _totalRow('Paid', '₹${job.amountPaid.toStringAsFixed(2)}'),
              if (job.balanceDue > 0)
                _totalRow('Balance Due', '₹${job.balanceDue.toStringAsFixed(2)}',
                    bold: true),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _totalRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
