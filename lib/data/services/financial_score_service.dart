import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';

class FinancialScoreService {
  /// Calculate financial discipline score (0-100)
  static int calculateScore(List<BillModel> bills, List<PaymentModel> payments) {
    if (bills.isEmpty) return 0;

    int paidCount = bills.where((b) => b.status == 'paid').length;
    if (paidCount == 0) return 0;

    int onTimeCount = 0;
    for (var bill in bills) {
      if (bill.status == 'paid') {
        final payment = payments.where((p) => p.billId == bill.id).firstOrNull;
        if (payment != null) {
          // Check if paid on or before due date
          if (payment.paymentDate.isBefore(bill.dueDate) || 
              (payment.paymentDate.year == bill.dueDate.year && 
               payment.paymentDate.month == bill.dueDate.month && 
               payment.paymentDate.day == bill.dueDate.day)) {
            onTimeCount++;
          }
        }
      }
    }

    int overdueCount = bills.where((b) => b.status == 'overdue').length;

    // 1. On-time ratio (Base 60 points)
    double onTimeRatio = onTimeCount / paidCount;
    double onTimeScore = onTimeRatio * 60;

    // 2. Penalty for overdue (Base 20 points)
    double overduePenalty = (overdueCount * 5).toDouble();
    double penaltyScore = (20 - overduePenalty).clamp(0, 20);

    // 3. Consistency (Base 20 points)
    double consistencyScore = (paidCount >= 5) ? 20 : (paidCount * 4).toDouble();

    return (onTimeScore + penaltyScore + consistencyScore).round().clamp(0, 100);
  }

  static String getScoreMessage(int score) {
    if (score >= 90) return 'Luar Biasa! Kamu sangat disiplin.';
    if (score >= 75) return 'Bagus! Pertahankan disiplin bayarmu.';
    if (score >= 50) return 'Cukup baik, tapi hindari keterlambatan.';
    return 'Ayo lebih disiplin agar terhindar dari denda!';
  }
}
