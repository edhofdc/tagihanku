import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/services/gamification_service.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('badges')),
      ),
      body: ref.watch(userStreamProvider(userId)).when(
        data: (userData) {
          if (userData == null) return const Center(child: CircularProgressIndicator());
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLevelCard(l10n, userData),
                const SizedBox(height: 24),
                Text(
                  l10n.translate('my_badges'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.8,
                  children: [
                    _buildBadge('On-Time Payer', Icons.timer, Colors.blue, true),
                    _buildBadge('Discipline Master', Icons.verified, Colors.green, false),
                    _buildBadge('Debt Slayer', Icons.gavel, Colors.orange, true),
                    _buildBadge('Budget Guardian', Icons.shield, Colors.purple, false),
                    _buildBadge('Streak Champ', Icons.local_fire_department, Colors.red, true),
                    _buildBadge('Money Master', Icons.psychology, Colors.teal, false),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildLevelCard(AppLocalizations l10n, dynamic userData) {
    final progress = GamificationService.getLevelProgress(userData.xp, userData.level);
    final nextXP = GamificationService.getXPToNextLevel(userData.level);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFFE3F2FD),
            child: Icon(Icons.person, size: 40, color: Colors.blue),
          ),
          const SizedBox(height: 12),
          Text(
            '${l10n.translate('level')} ${userData.level}: ${GamificationService.getLevelName(userData.level)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('${userData.xp} / $nextXP XP', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, IconData icon, Color color, bool isUnlocked) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isUnlocked ? color.withOpacity(0.1) : Colors.grey[100],
            shape: BoxShape.circle,
            border: isUnlocked ? Border.all(color: color, width: 2) : null,
          ),
          child: Icon(
            icon,
            color: isUnlocked ? color : Colors.grey[400],
            size: 32,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
            color: isUnlocked ? Colors.black87 : Colors.grey,
          ),
        ),
      ],
    );
  }
}
