import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class PdfService {
  static Future<void> generateMonthlyReport({
    required List<PaymentModel> payments,
    required List<BillModel> bills,
    required DateTime month,
    required AppLocalizations l10n,
  }) async {
    final pdf = pw.Document();
    final monthYear = DateFormat('MMMM yyyy').format(month);
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    // Calculate totals
    double totalAmount = 0;
    double totalFine = 0;
    for (var p in payments) {
      totalAmount += p.paidAmount;
      totalFine += p.fineAmount;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(l10n.translate('monthly_report'), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text(monthYear, style: pw.TextStyle(fontSize: 18)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            
            // Summary Card
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(l10n.translate('total_payment'), currencyFormat.format(totalAmount)),
                  _buildSummaryItem(l10n.translate('fine'), currencyFormat.format(totalFine)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                // Header
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell(l10n.translate('bill_name'), isHeader: true),
                    _buildTableCell(l10n.translate('payment_date'), isHeader: true),
                    _buildTableCell(l10n.translate('amount'), isHeader: true),
                    _buildTableCell(l10n.translate('fine'), isHeader: true),
                  ],
                ),
                // Rows
                ...payments.map((payment) {
                  final bill = bills.where((b) => b.id == payment.billId).firstOrNull;
                  return pw.TableRow(
                    children: [
                      _buildTableCell(bill?.title ?? 'Unknown'),
                      _buildTableCell(DateFormat('dd/MM/yyyy').format(payment.paymentDate)),
                      _buildTableCell(currencyFormat.format(payment.paidAmount)),
                      _buildTableCell(currencyFormat.format(payment.fineAmount)),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Tagihan_$monthYear.pdf',
    );
  }

  static pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        pw.SizedBox(height: 5),
        pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: 10,
        ),
        textAlign: isHeader ? pw.TextAlign.center : pw.TextAlign.left,
      ),
    );
  }
}
