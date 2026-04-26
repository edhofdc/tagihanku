import 'package:flutter/material.dart';
import 'package:tagihanku/data/services/premium_service.dart';
import 'package:tagihanku/features/bills/screens/payment_history_screen.dart';
import 'package:tagihanku/features/bills/screens/subscription_detector_screen.dart';
import 'package:tagihanku/features/profile/screens/family_shared_screen.dart';
import 'package:tagihanku/features/statistics/screens/statistics_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/services/gamification_service.dart';
import 'package:tagihanku/features/auth/screens/pin_screen.dart';
import 'package:tagihanku/features/achievements/screens/achievements_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';
    final l10n = AppLocalizations.of(context);

    return ref.watch(userStreamProvider(userId)).when(
      data: (userData) {
        if (userData == null) return const Center(child: CircularProgressIndicator());
        
        return Scaffold(
          appBar: AppBar(title: Text(l10n.translate('profile'))),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  userData.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(userData.email, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                _buildLevelInfo(l10n, userData),
                const SizedBox(height: 24),
                _buildPremiumCard(context, l10n),
                const SizedBox(height: 12),
                _buildMenuTile(Icons.history, l10n.translate('history'), () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PaymentHistoryScreen()),
                  );
                }),
                _buildMenuTile(Icons.emoji_events_outlined, l10n.translate('badges'), () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AchievementsScreen()),
                  );
                }),
                _buildMenuTile(Icons.search, l10n.translate('subscription_detector'), () async {
                  final bills = await ref.read(billsProvider(userId).future);
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SubscriptionDetectorScreen(bills: bills)),
                    );
                  }
                }),
                _buildMenuTile(Icons.language, l10n.translate('language'), () => _showLanguageDialog(context, ref, l10n)),
                _buildThemeTile(ref, l10n),
                _buildMenuTile(Icons.security, l10n.translate('security'), () => _showSecurityDialog(context, l10n)),
                _buildMenuTile(Icons.logout, l10n.translate('logout'), () {}, color: Colors.red),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildThemeTile(WidgetRef ref, AppLocalizations l10n) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    
    return ListTile(
      leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
      title: Text(l10n.translate('dark_mode')),
      trailing: Switch(
        value: isDark,
        onChanged: (val) {
          final newMode = val ? ThemeMode.dark : ThemeMode.light;
          ref.read(themeProvider.notifier).state = newMode;
          ref.read(localStorageServiceProvider).saveThemeMode(val ? 'dark' : 'light');
        },
      ),
    );
  }

  void _showSecurityDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('security')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.translate('app_lock')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PinScreen(mode: PinMode.setup),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelInfo(AppLocalizations l10n, dynamic userData) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Text(
        '${l10n.translate('level')} ${userData.level} - ${GamificationService.getLevelName(userData.level)}',
        style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TagihanKu Premium',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.translate('greeting_subtitle'),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => PremiumService.showUpgradeModal(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('select_language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.translate('lang_en')),
              leading: const Icon(Icons.language),
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('en');
                ref.read(localStorageServiceProvider).saveLocale('en');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text(l10n.translate('lang_id')),
              leading: const Icon(Icons.language),
              onTap: () {
                ref.read(localeProvider.notifier).state = const Locale('id');
                ref.read(localStorageServiceProvider).saveLocale('id');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
