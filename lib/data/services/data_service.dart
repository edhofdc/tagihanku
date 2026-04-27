import 'dart:async';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';
import 'package:tagihanku/data/services/gamification_service.dart';
import 'package:tagihanku/data/services/financial_score_service.dart';
import 'package:tagihanku/data/services/notification_service.dart';
import 'package:uuid/uuid.dart';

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
      final updatedUser =
          GamificationService.processXP(user, GamificationService.xpPerNewBill);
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
    // Save payment record
    await _storage.savePayment(payment);
    _paymentsController.add(_storage.getPayments());

    // Update bill status
    final bills = _storage.getCachedBills();
    final index = bills.indexWhere((b) => b.id == billId);
    if (index != -1) {
      final bill = bills[index];
      bills[index] = bill.copyWith(status: 'paid');
      await _storage.cacheBills(bills);
      _billsController.add(bills);

      // Handle Recurring Bill
      if (bill.isRecurring) {
        DateTime nextDueDate;
        switch (bill.recurringInterval) {
          case 'weekly':
            nextDueDate = bill.dueDate.add(const Duration(days: 7));
            break;
          case 'yearly':
            nextDueDate = DateTime(bill.dueDate.year + 1, bill.dueDate.month,
                bill.dueDate.day, bill.dueDate.hour, bill.dueDate.minute);
            break;
          case 'monthly':
          default:
            nextDueDate = DateTime(bill.dueDate.year, bill.dueDate.month + 1,
                bill.dueDate.day, bill.dueDate.hour, bill.dueDate.minute);
            break;
        }

        final nextBill = BillModel(
          id: const Uuid().v4(),
          userId: bill.userId,
          title: bill.title,
          category: bill.category,
          amount: bill.amount,
          dueDate: nextDueDate,
          status: 'pending',
          isRecurring: true,
          recurringInterval: bill.recurringInterval,
          notes: bill.notes,
          createdAt: DateTime.now(),
        );

        await addBill(nextBill);
        await NotificationService.scheduleBillReminder(nextBill);
      }

      // Award XP for paying a bill
      final user = _storage.getCachedUser();
      if (user != null) {
        int xpGain = GamificationService.xpPerPayment;
        // Check if on time (payment date <= due date)
        if (payment.paymentDate.isBefore(bill.dueDate) ||
            (payment.paymentDate.year == bill.dueDate.year &&
                payment.paymentDate.month == bill.dueDate.month &&
                payment.paymentDate.day == bill.dueDate.day)) {
          xpGain += GamificationService.xpPerOnTimePayment;
        }

        final updatedUser = GamificationService.processXP(user, xpGain);

        // Update financial score
        final payments = _storage.getPayments();
        final newScore = FinancialScoreService.calculateScore(bills, payments);

        await updateUser(updatedUser.copyWith(financialScore: newScore));
      }
    }
  }

  Stream<List<PaymentModel>> getPayments() {
    Timer(const Duration(milliseconds: 100), () {
      _paymentsController.add(_storage.getPayments());
    });
    return _paymentsController.stream;
  }

  Stream<List<PaymentModel>> getPaymentHistory(String billId) {
    Timer(const Duration(milliseconds: 100), () {
      final payments =
          _storage.getPayments().where((p) => p.billId == billId).toList();
      _paymentsController.add(payments);
    });
    return _paymentsController.stream;
  }
}
