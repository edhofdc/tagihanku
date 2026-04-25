import 'package:tagihanku/data/models/bill_model.dart';

class SubscriptionDetector {
  /// Detect potential recurring subscriptions from the bill list
  static List<BillModel> detectRecurring(List<BillModel> bills) {
    return bills.where((b) => b.isRecurring || _isCommonSubscription(b.title)).toList();
  }

  /// Analyze potential money leakage (redundant or unused subscriptions)
  /// Mock logic: if there are multiple streaming subscriptions, suggest checking them
  static List<String> detectLeakage(List<BillModel> bills) {
    List<String> warnings = [];
    
    final streamingBills = bills.where((b) => b.category == 'Streaming Subscription').toList();
    if (streamingBills.length > 2) {
      warnings.add('Kamu punya ${streamingBills.length} langganan streaming. Coba cek yang jarang dipakai.');
    }

    final highBills = bills.where((b) => b.amount > 1000000).toList();
    for (var bill in highBills) {
      warnings.add('Tagihan ${bill.title} cukup tinggi (Rp ${bill.amount.round()}). Cek apakah ada paket lebih hemat.');
    }

    return warnings;
  }

  static bool _isCommonSubscription(String title) {
    final lowerTitle = title.toLowerCase();
    final commonKeywords = ['netflix', 'spotify', 'youtube', 'disney', 'cloud', 'hosting', 'internet'];
    return commonKeywords.any((kw) => lowerTitle.contains(kw));
  }
}
