import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tagihanku/data/models/bill_model.dart';

class CsvService {
  static Future<void> exportBillsToCsv(List<BillModel> bills) async {
    String csvData = 'Name,Category,Amount,Due Date,Status,Notes\n';

    for (var bill in bills) {
      String row = [
        bill.title,
        bill.category,
        bill.amount.toString(),
        DateFormat('yyyy-MM-dd').format(bill.dueDate),
        bill.status,
        bill.notes ?? '',
      ].map((e) => '"${e.replaceAll('"', '""')}"').join(',');
      csvData += '$row\n';
    }

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/tagihan_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csvData);

    await Share.shareXFiles([XFile(path)], text: 'Data Tagihan Saya');
  }
}
