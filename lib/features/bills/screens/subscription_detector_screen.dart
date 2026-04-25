import 'package:flutter/material.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/services/subscription_detector.dart';

class SubscriptionDetectorScreen extends StatelessWidget {
  final List<BillModel> bills;

  const SubscriptionDetectorScreen({super.key, required this.bills});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recurring = SubscriptionDetector.detectRecurring(bills);
    final leakages = SubscriptionDetector.detectLeakage(bills);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('subscription_detector')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(l10n.translate('detected_subs'), Icons.refresh),
            const SizedBox(height: 12),
            ...recurring.map((b) => _buildBillTile(b)),
            if (recurring.isEmpty) Text(l10n.translate('no_detected_subs')),
            const SizedBox(height: 32),
            _buildSectionHeader(l10n.translate('potential_leakage'), Icons.warning_amber_rounded),
            const SizedBox(height: 12),
            ...leakages.map((msg) => _buildLeakageCard(msg)),
            if (leakages.isEmpty) Text(l10n.translate('healthy_finance')),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBillTile(BillModel bill) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(bill.title),
        subtitle: Text(bill.category),
        trailing: Text('Rp ${bill.amount.round()}'),
      ),
    );
  }

  Widget _buildLeakageCard(String message) {
    return Card(
      color: Colors.orange[50],
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
          ],
        ),
      ),
    );
  }
}
