import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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
            if (userData == null)
              return const Center(child: CircularProgressIndicator());

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  l10n.translate('app_title'),
                  style:
                      GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                ),
                actions: [
                  IconButton(
                    icon: Icon(hideAmount
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () {
                      final newState = !hideAmount;
                      ref.read(hideAmountProvider.notifier).state = newState;
                      ref
                          .read(localStorageServiceProvider)
                          .saveHideAmount(newState);
                    },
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
                    colors: [
                      Colors.blue.withOpacity(0.05),
                      Theme.of(context).scaffoldBackgroundColor
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(16.0),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _GreetingSection(userData: userData),
                          const SizedBox(height: 24),
                          _SummaryCard(userId: userId, hideAmount: hideAmount),
                          const SizedBox(height: 24),
                          _BudgetCard(
                              userId: userId,
                              userData: userData,
                              hideAmount: hideAmount),
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: l10n.translate('upcoming_bills'),
                            onTap: onSeeAllBills ?? () {},
                          ),
                          const SizedBox(height: 12),
                        ]),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      sliver: _UpcomingBillsList(userId: userId),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(16.0),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: l10n.translate('financial_score'),
                            onTap: () {},
                          ),
                          const SizedBox(height: 12),
                          _FinancialScoreCard(userData: userData),
                          const SizedBox(height: 32),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
        );
  }
}

class _GreetingSection extends StatelessWidget {
  final dynamic userData;
  const _GreetingSection({required this.userData});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.translate('greeting_hello').split(',')[0]}, ${userData.name}!',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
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
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  final String userId;
  final bool hideAmount;
  const _SummaryCard({required this.userId, required this.hideAmount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref.watch(billsProvider(userId)).when(
          data: (bills) {
            final double total = bills.fold(0, (sum, b) => sum + b.amount);
            final double paid = bills
                .where((b) => b.status == 'paid')
                .fold(0, (sum, b) => sum + b.amount);
            final double unpaid = total - paid;
            final int overdueCount =
                bills.where((b) => b.status == 'overdue').length;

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
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () => PremiumService.showUpgradeModal(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'PRO',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hideAmount
                        ? 'Rp ••••••••'
                        : NumberFormat.currency(
                                locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                            .format(total),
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
                      _SummaryItem(
                          label: l10n.translate('paid'),
                          value: NumberFormat.compactCurrency(
                                  locale: 'id', symbol: 'Rp ')
                              .format(paid),
                          color: Colors.greenAccent,
                          hideAmount: hideAmount),
                      _SummaryItem(
                          label: l10n.translate('unpaid'),
                          value: NumberFormat.compactCurrency(
                                  locale: 'id', symbol: 'Rp ')
                              .format(unpaid),
                          color: Colors.orangeAccent,
                          hideAmount: hideAmount),
                      _SummaryItem(
                          label: l10n.translate('overdue'),
                          value: overdueCount.toString(),
                          color: Colors.redAccent,
                          hideAmount: false),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
                child: CircularProgressIndicator(color: Colors.blue)),
          ),
          error: (e, s) => Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(child: Text('Error: $e')),
          ),
        );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool hideAmount;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.hideAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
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
}

class _BudgetCard extends ConsumerWidget {
  final String userId;
  final dynamic userData;
  final bool hideAmount;
  const _BudgetCard(
      {required this.userId, required this.userData, required this.hideAmount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final double budget = userData.monthlyBudget;

    return ref.watch(billsProvider(userId)).when(
          data: (bills) {
            final double spent = bills
                .where((b) => b.status == 'paid')
                .fold(0, (sum, b) => sum + b.amount);
            final double remaining = budget - spent;
            final double progress =
                budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
            final bool isExceeded = spent > budget && budget > 0;

            Color getProgressColor() {
              if (isExceeded || progress > 0.9) return Colors.red;
              if (progress > 0.7) return Colors.orange;
              return Colors.green;
            }

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5)),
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
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          if (budget > 0) ...[
                            const SizedBox(width: 8),
                            Text(
                              hideAmount
                                  ? '(Rp ••••)'
                                  : '(${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(budget)})',
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color
                                      ?.withOpacity(0.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.normal),
                            ),
                          ],
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            size: 20, color: Colors.blue),
                        onPressed: () =>
                            _showBudgetDialog(context, ref, l10n, userData),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (budget == 0)
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            _showBudgetDialog(context, ref, l10n, userData),
                        child: Text(l10n.translate('set_budget')),
                      ),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.translate('remaining_budget')}:',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withOpacity(0.6),
                              fontSize: 13),
                        ),
                        Text(
                          NumberFormat.currency(
                                  locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                              .format(remaining),
                          style: TextStyle(
                            color: getProgressColor(),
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
                        valueColor:
                            AlwaysStoppedAnimation<Color>(getProgressColor()),
                      ),
                    ),
                    if (isExceeded) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.translate('budget_exceeded'),
                        style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ],
              ),
            );
          },
          loading: () => const SizedBox(
              height: 100, child: Center(child: CircularProgressIndicator())),
          error: (e, s) => Center(child: Text('Error: $e')),
        );
  }

  void _showBudgetDialog(BuildContext context, WidgetRef ref,
      AppLocalizations l10n, dynamic userData) {
    final controller =
        TextEditingController(text: userData.monthlyBudget.round().toString());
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
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.translate('cancel'))),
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
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _SectionHeader({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
}

class _UpcomingBillsList extends ConsumerWidget {
  final String userId;
  const _UpcomingBillsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref.watch(billsProvider(userId)).when(
          data: (bills) {
            final upcomingBills = bills
                .where((b) => b.status != 'paid')
                .toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

            final displayBills = upcomingBills.take(3).toList();

            if (displayBills.isEmpty) {
              return SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 48, color: Theme.of(context).disabledColor),
                        const SizedBox(height: 12),
                        Text(
                          l10n.translate('no_upcoming_bills'),
                          style:
                              TextStyle(color: Theme.of(context).disabledColor),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final bill = displayBills[index];
                  final daysLeft =
                      bill.dueDate.difference(DateTime.now()).inDays;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.withOpacity(0.1),
                          child: const Icon(Icons.receipt_outlined,
                              color: Colors.blue),
                        ),
                        title: Text(bill.title),
                        subtitle: Text(daysLeft == 0
                            ? l10n.translate('due_today')
                            : daysLeft < 0
                                ? l10n.translate('overdue')
                                : l10n
                                    .translate('due_in_days')
                                    .replaceFirst('{}', daysLeft.toString())),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              NumberFormat.currency(
                                      locale: 'id',
                                      symbol: 'Rp ',
                                      decimalDigits: 0)
                                  .format(bill.amount),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                                bill.status == 'overdue'
                                    ? l10n.translate('overdue')
                                    : l10n.translate('unpaid'),
                                style: TextStyle(
                                    color: bill.status == 'overdue'
                                        ? Colors.red
                                        : Colors.orange,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: displayBills.length,
              ),
            );
          },
          loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator())),
          error: (e, s) =>
              SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
        );
  }
}

class _FinancialScoreCard extends StatelessWidget {
  final dynamic userData;
  const _FinancialScoreCard({required this.userData});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String scoreMessage =
        FinancialScoreService.getScoreMessage(userData.financialScore);
    final int score = userData.financialScore;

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
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    scoreMessage,
                    style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withOpacity(0.7),
                        height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            RepaintBoundary(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: 8,
                      backgroundColor: Colors.blue.withOpacity(0.1),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.blue),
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
            ),
          ],
        ),
      ),
    );
  }
}
