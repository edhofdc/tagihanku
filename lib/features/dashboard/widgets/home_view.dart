import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/features/bills/screens/add_bill_screen.dart';
import 'package:tagihanku/data/services/financial_score_service.dart';
import 'package:tagihanku/data/services/premium_service.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/services/gamification_service.dart';

class HomeView extends ConsumerWidget {
  final VoidCallback? onSeeAllBills;
  const HomeView({super.key, this.onSeeAllBills});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';
    final l10n = AppLocalizations.of(context);
    final hideAmount = ref.watch(hideAmountProvider);
    
    return ref.watch(userStreamProvider(userId)).when(
      data: (userData) {
        if (userData == null) return const Center(child: CircularProgressIndicator());
        
        final String scoreMessage = FinancialScoreService.getScoreMessage(userData.financialScore);
        final String planType = userData.planType;
        
        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.translate('app_title'),
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: Icon(hideAmount ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => ref.read(hideAmountProvider.notifier).state = !hideAmount,
              ),
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.withOpacity(0.05), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreeting(l10n, userData),
                  const SizedBox(height: 24),
                  _buildSummaryCard(context, l10n, hideAmount),
                  const SizedBox(height: 24),
                  _buildBudgetCard(context, ref, l10n, userData, hideAmount),
                  const SizedBox(height: 24),
                  _buildSectionHeader(l10n.translate('upcoming_bills'), onSeeAllBills ?? () {}, l10n),
                  const SizedBox(height: 12),
                  _buildUpcomingBills(l10n),
                  const SizedBox(height: 24),
                  _buildSectionHeader(l10n.translate('financial_score'), () {}, l10n),
                  const SizedBox(height: 12),
                  _buildFinancialScore(userData.financialScore, scoreMessage, l10n),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildGreeting(AppLocalizations l10n, dynamic userData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.translate('greeting_hello').split(',')[0]}, ${userData.name}!',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    '${l10n.translate('level')} ${userData.level} - ${GamificationService.getLevelName(userData.level)}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.translate('greeting_subtitle'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref, AppLocalizations l10n, dynamic userData, bool hideAmount) {
    final double budget = userData.monthlyBudget;
    // In a real app, calculate actual total from current month bills
    const double spent = 1250000; 
    final double remaining = budget - spent;
    final double progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final bool isExceeded = spent > budget && budget > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    l10n.translate('monthly_budget'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  if (budget > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      hideAmount ? '(Rp ••••)' : '(${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(budget)})',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.normal),
                    ),
                  ],
                ],
              ),
              IconButton(                icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.blue),
                onPressed: () => _showBudgetDialog(context, ref, l10n, userData),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (budget == 0)
            Center(
              child: TextButton(
                onPressed: () => _showBudgetDialog(context, ref, l10n, userData),
                child: Text(l10n.translate('set_budget')),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.translate('remaining_budget')}:',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                Text(
                  NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(remaining),
                  style: TextStyle(
                    color: isExceeded ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(isExceeded ? Colors.red : Colors.blue),
              ),
            ),
            if (isExceeded) ...[
              const SizedBox(height: 8),
              Text(
                l10n.translate('budget_exceeded'),
                style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, WidgetRef ref, AppLocalizations l10n, dynamic userData) {
    final controller = TextEditingController(text: userData.monthlyBudget.round().toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('set_budget')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: l10n.translate('enter_budget_amount'),
            prefixText: 'Rp ',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.translate('cancel'))),
          ElevatedButton(
            onPressed: () async {
              final double newBudget = double.tryParse(controller.text) ?? 0;
              final updatedUser = userData.copyWith(monthlyBudget: newBudget);
              await ref.read(dataServiceProvider).updateUser(updatedUser);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.translate('budget_updated'))),
                );
              }
            },
            child: Text(l10n.translate('save_budget')),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, AppLocalizations l10n, bool hideAmount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.translate('total_monthly_bills'),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              GestureDetector(
                onTap: () => PremiumService.showUpgradeModal(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hideAmount ? 'Rp ••••••••' : 'Rp 1.250.000',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(l10n.translate('paid'), 'Rp 450k', Colors.greenAccent, hideAmount),
              _buildSummaryItem(l10n.translate('unpaid'), 'Rp 800k', Colors.orangeAccent, hideAmount),
              _buildSummaryItem(l10n.translate('overdue'), '2', Colors.redAccent, false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color, bool hideAmount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          hideAmount ? '••••' : value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap, AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(l10n.translate('see_all')),
        ),
      ],
    );
  }

  Widget _buildUpcomingBills(AppLocalizations l10n) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 2,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: const Icon(Icons.bolt, color: Colors.blue),
            ),
            title: Text(index == 0 ? 'Listrik PLN' : 'Internet IndiHome'),
            subtitle: Text(
              l10n.translate('due_in_days').replaceFirst('{}', index == 0 ? '3' : '5')
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(index == 0 ? 350000 : 450000),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(l10n.translate('unpaid'), style: const TextStyle(color: Colors.orange, fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFinancialScore(int score, String message, AppLocalizations l10n) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.translate('discipline_score_title'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
                Text(
                  '$score',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
