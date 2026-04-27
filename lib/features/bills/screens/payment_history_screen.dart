import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/services/pdf_service.dart';
import 'dart:io';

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
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: l10n.translate('export_pdf'),
            onPressed: () => _exportHistoryToPdf(context, ref, userId, l10n),
          ),
        ],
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
                  payments
                      .sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      final bill = bills
                          .where((b) => b.id == payment.billId)
                          .firstOrNull;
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

  Future<void> _exportHistoryToPdf(BuildContext context, WidgetRef ref,
      String userId, AppLocalizations l10n) async {
    final bills = ref.read(billsProvider(userId)).value ?? [];
    // For demo, we get all payments. In real app, you might want to filter by month
    final payments = await ref.read(dataServiceProvider).getPayments().first;

    if (payments.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('no_payment_history'))),
        );
      }
      return;
    }

    await PdfService.generateMonthlyReport(
      payments: payments,
      bills: bills,
      month: DateTime.now(),
      l10n: l10n,
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history,
              size: 80,
              color: Theme.of(context).disabledColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            l10n.translate('no_payment_history'),
            style:
                TextStyle(fontSize: 18, color: Theme.of(context).disabledColor),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, PaymentModel payment,
      BillModel? bill, AppLocalizations l10n) {
    return Card(
      child: Column(
        children: [
          ListTile(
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
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color),
                ),
                if (payment.fineAmount > 0)
                  Text(
                    l10n.translate('includes_fine').replaceFirst(
                        '{}',
                        NumberFormat.currency(
                                locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                            .format(payment.fineAmount)),
                    style: const TextStyle(fontSize: 10, color: Colors.red),
                  ),
              ],
            ),
            trailing: Text(
              NumberFormat.currency(
                      locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                  .format(payment.paidAmount),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
          if (payment.paymentProof != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(l10n.translate('payment_proof'),
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () =>
                        _showProofDialog(context, payment.paymentProof!, l10n),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: Text(l10n.translate('view_proof'),
                        style: const TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showProofDialog(
      BuildContext context, String path, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(l10n.translate('payment_proof')),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(path),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.broken_image,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(l10n.translate('no_proof')),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
