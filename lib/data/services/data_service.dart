import 'dart:async';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';
import 'package:tagihanku/data/services/gamification_service.dart';

class DataService {
  final LocalStorageService _storage = LocalStorageService();
  
  // Stream controllers to simulate real-time updates
  final _billsController = StreamController<List<BillModel>>.broadcast();
  final _paymentsController = StreamController<List<PaymentModel>>.broadcast();
  final _userController = StreamController<UserModel?>.broadcast();

  // User methods
  Future<void> createUser(UserModel user) async {
    await _storage.cacheUser(user);
    _userController.add(user);
  }

  Future<void> updateUser(UserModel user) async {
    await _storage.cacheUser(user);
    _userController.add(user);
  }

  Stream<UserModel?> getUserStream(String userId) {
    Timer(const Duration(milliseconds: 100), () {
      _userController.add(_storage.getCachedUser());
    });
    return _userController.stream;
  }

  // Bill methods
  Future<void> addBill(BillModel bill) async {
    final bills = _storage.getCachedBills();
    bills.add(bill);
    await _storage.cacheBills(bills);
    _billsController.add(bills);

    // Award XP for adding a bill
    final user = _storage.getCachedUser();
    if (user != null) {
      final updatedUser = GamificationService.processXP(user, GamificationService.xpPerNewBill);
      await updateUser(updatedUser);
    }
  }

  Future<void> updateBill(BillModel bill) async {
    final bills = _storage.getCachedBills();
    final index = bills.indexWhere((b) => b.id == bill.id);
    if (index != -1) {
      bills[index] = bill;
      await _storage.cacheBills(bills);
      _billsController.add(bills);
    }
  }

  Future<void> deleteBill(String billId) async {
    final bills = _storage.getCachedBills();
    bills.removeWhere((b) => b.id == billId);
    await _storage.cacheBills(bills);
    _billsController.add(bills);
  }

  Stream<List<BillModel>> getBills(String userId) {
    // Initial data
    Timer(const Duration(milliseconds: 100), () {
      _billsController.add(_storage.getCachedBills());
    });
    return _billsController.stream;
  }

  // Payment methods
  Future<void> addPayment(PaymentModel payment, String billId) async {
    // Update bill status
    final bills = _storage.getCachedBills();
    final index = bills.indexWhere((b) => b.id == billId);
    if (index != -1) {
      final bill = bills[index];
      bills[index] = bill.copyWith(status: 'paid');
      await _storage.cacheBills(bills);
      _billsController.add(bills);

      // Award XP for paying a bill
      final user = _storage.getCachedUser();
      if (user != null) {
        int xpGain = GamificationService.xpPerPayment;
        // Check if on time
        if (DateTime.now().isBefore(bill.dueDate) || 
            DateTime.now().year == bill.dueDate.year && 
            DateTime.now().month == bill.dueDate.month && 
            DateTime.now().day == bill.dueDate.day) {
          xpGain += GamificationService.xpPerOnTimePayment;
        }
        
        final updatedUser = GamificationService.processXP(user, xpGain);
        await updateUser(updatedUser);
      }
    }
    
    // Save payment history (Simplified)
    // In a full implementation, you'd have a separate box for payments
  }

  Stream<List<PaymentModel>> getPaymentHistory(String billId) {
    return _paymentsController.stream;
  }
}
