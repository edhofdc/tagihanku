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
          _buildTotalCard(l10n, totalExpense, hideAmount),
          const SizedBox(height: 24),
          Text(
            l10n.translate('category_distribution'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...sortedCategories.map((entry) => _buildCategoryRow(entry.key, entry.value, totalExpense, hideAmount)),
          const SizedBox(height: 24),
          _buildSimpleTrendChart(l10n),
        ],
      ),
    );
  }

  Widget _buildTotalCard(AppLocalizations l10n, double total, bool hideAmount) {
    // Mock comparison data
    const double lastMonthTotal = 1100000;
    final double diff = total - lastMonthTotal;
    final double percent = (diff / lastMonthTotal * 100).abs();
    final bool isUp = diff > 0;
    final bool isStable = diff == 0;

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

  Widget _buildCategoryRow(String category, double amount, double total, bool hideAmount) {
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
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(category)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleTrendChart(AppLocalizations l10n) {
    // Simple mock trend chart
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
            children: [
              _buildBar(l10n.translate('jan'), 0.4),
              _buildBar(l10n.translate('feb'), 0.6),
              _buildBar(l10n.translate('mar'), 0.8),
              _buildBar(l10n.translate('apr'), 0.5),
              _buildBar(l10n.translate('may'), 0.9),
              _buildBar(l10n.translate('jun'), 0.7),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBar(String month, double heightFactor) {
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
        Text(month, style: const TextStyle(fontSize: 10, color: Colors.grey)),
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
