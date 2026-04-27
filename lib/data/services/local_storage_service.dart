import 'package:hive_flutter/hive_flutter.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';

class LocalStorageService {
  static const String billsBoxName = 'billsBox';
  static const String userBoxName = 'userBox';
  static const String paymentsBoxName = 'paymentsBox';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(billsBoxName);
    await Hive.openBox(userBoxName);
    await Hive.openBox(paymentsBoxName);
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
    await box.put('app_lock_enabled', true);
  }

  bool isAppLockEnabled() {
    final box = Hive.box(userBoxName);
    return box.get('app_lock_enabled', defaultValue: false);
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    final box = Hive.box(userBoxName);
    await box.put('app_lock_enabled', enabled);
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

  // Settings: Theme, Locale, Hide Amount
  Future<void> saveThemeMode(String mode) async {
    final box = Hive.box(userBoxName);
    await box.put('theme_mode', mode);
  }

  String getThemeMode() {
    final box = Hive.box(userBoxName);
    return box.get('theme_mode', defaultValue: 'light');
  }

  Future<void> saveLocale(String languageCode) async {
    final box = Hive.box(userBoxName);
    await box.put('language_code', languageCode);
  }

  String getLocale() {
    final box = Hive.box(userBoxName);
    return box.get('language_code', defaultValue: 'en');
  }

  Future<void> saveHideAmount(bool hide) async {
    final box = Hive.box(userBoxName);
    await box.put('hide_amount', hide);
  }

  bool getHideAmount() {
    final box = Hive.box(userBoxName);
    return box.get('hide_amount', defaultValue: false);
  }

  // Payments
  Future<void> savePayment(PaymentModel payment) async {
    final box = Hive.box(paymentsBoxName);
    final payments = getPayments();
    payments.add(payment);
    final Map<String, dynamic> paymentsMap = {
      for (var p in payments) p.id: p.toJson()
    };
    await box.put('cached_payments', paymentsMap);
  }

  List<PaymentModel> getPayments() {
    final box = Hive.box(paymentsBoxName);
    final paymentsMap = box.get('cached_payments', defaultValue: <String, dynamic>{});
    
    if (paymentsMap is Map) {
      return paymentsMap.values.map((data) => PaymentModel.fromJson(Map<String, dynamic>.from(data))).toList();
    }
    return [];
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
