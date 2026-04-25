import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/data/models/payment_model.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Mock data for payment history
    final List<PaymentModel> mockPayments = [
      PaymentModel(
        id: 'p1',
        billId: 'b1',
        paidAmount: 350000,
        paymentDate: DateTime.now().subtract(const Duration(days: 2)),
        status: 'paid',
      ),
      PaymentModel(
        id: 'p2',
        billId: 'b2',
        paidAmount: 450000,
        paymentDate: DateTime.now().subtract(const Duration(days: 32)),
        status: 'paid',
      ),
      PaymentModel(
        id: 'p3',
        billId: 'b1',
        paidAmount: 345000,
        paymentDate: DateTime.now().subtract(const Duration(days: 33)),
        status: 'paid',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('history')),
      ),
      body: mockPayments.isEmpty
          ? _buildEmptyState(l10n)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: mockPayments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final payment = mockPayments[index];
                return _buildPaymentCard(payment, l10n);
              },
            ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(l10n.translate('no_payment_history'),
              style: const TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(PaymentModel payment, AppLocalizations l10n) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withOpacity(0.1),
          child: const Icon(Icons.check, color: Colors.green),
        ),
        title: Text(
          payment.billId == 'b1' ? 'Listrik PLN' : 'Internet IndiHome',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd MMMM yyyy, HH:mm').format(payment.paymentDate),
              style: const TextStyle(fontSize: 12),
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
