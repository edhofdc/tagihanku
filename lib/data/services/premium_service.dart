import 'package:flutter/material.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class PremiumService {
  static const int freeBillLimit = 10;

  /// Check if user can add more bills
  static bool canAddMoreBills(int currentBillCount, String planType) {
    if (planType != 'free') return true;
    return currentBillCount < freeBillLimit;
  }

  /// Simulation of AdMob Banner
  static Widget buildAdBanner(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('ADVERTISING', style: TextStyle(fontSize: 10, color: Colors.grey)),
            Text(l10n.translate('remove_ads_msg'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  /// Show premium upgrade modal
  static void showUpgradeModal(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: SizedBox(
                    width: 40,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.translate('upgrade_to_premium'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(l10n.translate('premium_subtitle'), style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 32),
                _buildFeatureItem(Icons.all_inclusive, l10n.translate('unlimited_bills')),
                _buildFeatureItem(Icons.cloud_sync, l10n.translate('cloud_sync')),
                _buildFeatureItem(Icons.history, l10n.translate('full_history')),
                _buildFeatureItem(Icons.document_scanner, l10n.translate('ocr_scan')),
                _buildFeatureItem(Icons.ad_units_outlined, l10n.translate('no_ads')),
                const SizedBox(height: 40),
                _buildPlanButton(l10n.translate('starter_plan'), 'Rp 9.000 ${l10n.translate('per_month')}', Colors.blue[50]!, Colors.blue),
                const SizedBox(height: 12),
                _buildPlanButton('${l10n.translate('pro_plan')} (Recommended)', 'Rp 19.000 ${l10n.translate('per_month')}', Colors.blue, Colors.white),
                const SizedBox(height: 12),
                _buildPlanButton(l10n.translate('lifetime_plan'), 'Rp 79.000 ${l10n.translate('once_payment')}', Colors.grey[200]!, Colors.black87),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _buildFeatureItem(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  static Widget _buildPlanButton(String title, String price, Color bgColor, Color textColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: bgColor == Colors.white ? Border.all(color: Colors.blue) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
          Text(price, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
