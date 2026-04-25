import 'package:hive_flutter/hive_flutter.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/user_model.dart';

class LocalStorageService {
  static const String billsBoxName = 'billsBox';
  static const String userBoxName = 'userBox';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(billsBoxName);
    await Hive.openBox(userBoxName);
  }

  // Cache user
  Future<void> cacheUser(UserModel user) async {
    final box = Hive.box(userBoxName);
    await box.put('current_user', user.toJson());
  }

  // PIN Security
  Future<void> savePin(String pin) async {
    final box = Hive.box(userBoxName);
    await box.put('app_pin', pin);
  }

  String? getPin() {
    final box = Hive.box(userBoxName);
    return box.get('app_pin');
  }

  Future<void> removePin() async {
    final box = Hive.box(userBoxName);
    await box.delete('app_pin');
  }

  // Get cached user
  UserModel? getCachedUser() {
    final box = Hive.box(userBoxName);
    final userData = box.get('current_user');
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  // Cache bills
  Future<void> cacheBills(List<BillModel> bills) async {
    final box = Hive.box(billsBoxName);
    final Map<String, dynamic> billsMap = {
      for (var bill in bills) bill.id: bill.toJson()
    };
    await box.put('cached_bills', billsMap);
  }

  // Get cached bills
  List<BillModel> getCachedBills() {
    final box = Hive.box(billsBoxName);
    final billsMap = box.get('cached_bills', defaultValue: <String, dynamic>{});
    
    if (billsMap is Map) {
      return billsMap.values.map((data) => BillModel.fromJson(Map<String, dynamic>.from(data))).toList();
    }
    return [];
  }

  // Clear cache
  Future<void> clearCache() async {
    final box = Hive.box(billsBoxName);
    await box.clear();
  }
}
