import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/models/bill_model.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('history')),
      ),
      body: ref.watch(billsProvider(userId)).when(
        data: (bills) {
          return StreamBuilder<List<PaymentModel>>(
            stream: ref.watch(dataServiceProvider).getPayments(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final payments = snapshot.data ?? [];
              if (payments.isEmpty) {
                return _buildEmptyState(context, l10n);
              }

              // Sort by date descending
              payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: payments.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final payment = payments[index];
                  final bill = bills.where((b) => b.id == payment.billId).firstOrNull;
                  return _buildPaymentCard(context, payment, bill, l10n);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Theme.of(context).disabledColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            l10n.translate('no_payment_history'),
            style: TextStyle(fontSize: 18, color: Theme.of(context).disabledColor),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, PaymentModel payment, BillModel? bill, AppLocalizations l10n) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withOpacity(0.1),
          child: const Icon(Icons.check, color: Colors.green),
        ),
        title: Text(
          bill?.title ?? 'Unknown Bill',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd MMMM yyyy, HH:mm').format(payment.paymentDate),
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
            if (payment.fineAmount > 0)
              Text(
                l10n.translate('includes_fine').replaceFirst('{}', 
                  NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(payment.fineAmount)
                ),
                style: const TextStyle(fontSize: 10, color: Colors.red),
              ),
          ],
        ),
        trailing: Text(
          NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0)
              .format(payment.paidAmount),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    );
  }
}
