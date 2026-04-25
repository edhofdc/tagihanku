import 'package:tagihanku/data/models/bill_model.dart';

class FinancialScoreService {
  /// Calculate financial discipline score (0-100)
  /// Formula factors:
  /// - On-time payment ratio (60%)
  /// - Late payment count penalty (20%)
  /// - Streak consistency (20%)
  static int calculateScore(List<BillModel> bills) {
    if (bills.isEmpty) return 0;

    int totalBills = bills.length;
    int paidOnTime = bills.where((b) => b.status == 'paid').length; // Simplified for mock
    int overdueCount = bills.where((b) => b.status == 'overdue').length;

    // 1. On-time ratio (Base 60 points)
    double onTimeRatio = paidOnTime / totalBills;
    double onTimeScore = onTimeRatio * 60;

    // 2. Penalty for overdue (Base 20 points)
    double overduePenalty = (overdueCount * 5).toDouble(); // -5 points per overdue
    double penaltyScore = (20 - overduePenalty).clamp(0, 20);

    // 3. Consistency/Streak (Base 20 points)
    // For now, let's mock it based on total paid bills
    double streakScore = (paidOnTime >= 5) ? 20 : (paidOnTime * 4).toDouble();

    return (onTimeScore + penaltyScore + streakScore).round().clamp(0, 100);
  }

  static String getScoreMessage(int score) {
    if (score >= 90) return 'Luar Biasa! Kamu sangat disiplin.';
    if (score >= 75) return 'Bagus! Pertahankan disiplin bayarmu.';
    if (score >= 50) return 'Cukup baik, tapi hindari keterlambatan.';
    return 'Ayo lebih disiplin agar terhindar dari denda!';
  }
}
