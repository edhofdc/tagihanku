import 'dart:convert';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';

class BackupService {
  static const String billsBoxName = 'billsBox';
  static const String userBoxName = 'userBox';
  static const String paymentsBoxName = 'paymentsBox';

  static Future<void> exportBackup() async {
    final Map<String, dynamic> backupData = {
      'timestamp': DateTime.now().toIso8601String(),
      'version': '1.0.0',
      'data': {
        billsBoxName: Hive.box(billsBoxName).toMap(),
        userBoxName: Hive.box(userBoxName).toMap(),
        paymentsBoxName: Hive.box(paymentsBoxName).toMap(),
      }
    };

    final String jsonString = jsonEncode(backupData);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/tagihanku_backup.json');
    await file.writeAsString(jsonString);

    await Share.shareXFiles([XFile(file.path)], text: 'Backup Data TagihanKu');
  }

  static Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final String jsonString = await file.readAsString();
      final Map<String, dynamic> backupData = jsonDecode(jsonString);

      if (backupData.containsKey('data')) {
        final data = backupData['data'] as Map<String, dynamic>;
        
        // Restore each box
        if (data.containsKey(billsBoxName)) {
          await Hive.box(billsBoxName).clear();
          await Hive.box(billsBoxName).putAll(Map<String, dynamic>.from(data[billsBoxName]));
        }
        
        if (data.containsKey(userBoxName)) {
          await Hive.box(userBoxName).clear();
          await Hive.box(userBoxName).putAll(Map<String, dynamic>.from(data[userBoxName]));
        }

        if (data.containsKey(paymentsBoxName)) {
          await Hive.box(paymentsBoxName).clear();
          await Hive.box(paymentsBoxName).putAll(Map<String, dynamic>.from(data[paymentsBoxName]));
        }

        return true;
      }
    }
    return false;
  }
}
