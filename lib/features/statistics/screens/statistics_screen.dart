import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/bill_model.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';
    final l10n = AppLocalizations.of(context);
    final hideAmount = ref.watch(hideAmountProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('statistics'))),
      body: ref.watch(billsProvider(userId)).when(
        data: (bills) {
          if (bills.isEmpty) {
            return Center(child: Text(l10n.translate('empty_bills')));
          }
          return _buildStatistics(context, bills, l10n, hideAmount);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatistics(BuildContext context, List<BillModel> bills, AppLocalizations l10n, bool hideAmount) {
    final double totalExpense = bills.fold(0, (sum, item) => sum + item.amount);
    final Map<String, double> categoryExpenses = {};
    for (var bill in bills) {
      categoryExpenses[bill.category] = (categoryExpenses[bill.category] ?? 0) + bill.amount;
    }

    final sortedCategories = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTotalCard(l10n, bills, hideAmount),
          const SizedBox(height: 24),
          Text(
            l10n.translate('category_distribution'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...sortedCategories.map((entry) => _buildCategoryRow(context, entry.key, entry.value, totalExpense, hideAmount)),
          const SizedBox(height: 24),
          _buildSimpleTrendChart(context, l10n, bills),
        ],
      ),
    );
  }

  Widget _buildTotalCard(AppLocalizations l10n, List<BillModel> bills, bool hideAmount) {
    final now = DateTime.now();
    final currentMonthBills = bills.where((b) => b.dueDate.month == now.month && b.dueDate.year == now.year);
    final double total = currentMonthBills.fold(0, (sum, b) => sum + b.amount);

    final lastMonth = now.month == 1 ? 12 : now.month - 1;
    final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
    final lastMonthBills = bills.where((b) => b.dueDate.month == lastMonth && b.dueDate.year == lastMonthYear);
    final double lastMonthTotal = lastMonthBills.fold(0, (sum, b) => sum + b.amount);

    final double diff = total - lastMonthTotal;
    final double percent = lastMonthTotal > 0 ? (diff / lastMonthTotal * 100).abs() : 0;
    final bool isUp = diff > 0;
    final bool isStable = diff == 0 || lastMonthTotal == 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.translate('total_expense'),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isStable ? Icons.horizontal_rule : (isUp ? Icons.trending_up : Icons.trending_down),
                      color: isStable ? Colors.white : (isUp ? Colors.redAccent : Colors.greenAccent),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isStable ? l10n.translate('bill_stable') : 
                      (isUp ? l10n.translate('bill_increased').replaceFirst('{}', '${percent.round()}%') : 
                              l10n.translate('bill_decreased').replaceFirst('{}', '${percent.round()}%')),
                      style: TextStyle(
                        color: isStable ? Colors.white : (isUp ? Colors.redAccent : Colors.greenAccent),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hideAmount ? 'Rp ••••••••' : NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(total),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.translate('vs_last_month')}: ${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(lastMonthTotal)}',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context, String category, double amount, double total, bool hideAmount) {
    final percentage = amount / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                hideAmount ? '••••' : NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(amount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor: Theme.of(context).dividerColor.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(category)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleTrendChart(BuildContext context, AppLocalizations l10n, List<BillModel> bills) {
    final now = DateTime.now();
    final List<Map<String, dynamic>> monthlyTotals = [];
    
    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final monthName = _getMonthKey(monthDate.month);
      final monthTotal = bills
          .where((b) => b.dueDate.month == monthDate.month && b.dueDate.year == monthDate.year)
          .fold(0.0, (sum, b) => sum + b.amount);
      monthlyTotals.add({'name': l10n.translate(monthName), 'total': monthTotal});
    }

    final maxTotal = monthlyTotals.map((m) => m['total'] as double).reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.translate('monthly_trend'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          height: 150,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: monthlyTotals.map((m) {
              final double factor = maxTotal > 0 ? (m['total'] as double) / maxTotal : 0.0;
              return _buildBar(context, m['name'], factor);
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getMonthKey(int month) {
    final keys = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
    return keys[month - 1];
  }

  Widget _buildBar(BuildContext context, String month, double heightFactor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 120 * heightFactor,
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.6),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          month, 
          style: TextStyle(fontSize: 10, color: Theme.of(context).disabledColor)
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Electricity': return Colors.yellow[700]!;
      case 'Water': return Colors.blue;
      case 'Internet': return Colors.purple;
      case 'Credit Card': return Colors.red;
      case 'Loan': return Colors.orange;
      case 'Rent': return Colors.green;
      case 'Insurance': return Colors.teal;
      case 'Streaming Subscription': return Colors.pink;
      default: return Colors.grey;
    }
  }
}
