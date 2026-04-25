import 'package:flutter/material.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class FamilySharedScreen extends StatelessWidget {
  const FamilySharedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Mock data for family members
    final List<Map<String, String>> familyMembers = [
      {'name': 'Edho (Admin)', 'email': 'edho@example.com', 'role': 'Admin'},
      {'name': 'Siti', 'email': 'siti@example.com', 'role': 'Member'},
      {'name': 'Budi', 'email': 'budi@example.com', 'role': 'Member'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('family_account')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFamilyStatusCard(l10n),
            const SizedBox(height: 24),
            Text(
              l10n.translate('family_members'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...familyMembers.map((member) => _buildMemberTile(member, l10n)),
            const SizedBox(height: 24),
            _buildAddMemberButton(context, l10n),
            const SizedBox(height: 32),
            _buildInfoSection(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyStatusCard(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF673AB7), Color(0xFF512DA8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate('family_name'),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.translate('family_status'),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberTile(Map<String, String> member, AppLocalizations l10n) {
    final role = member['role'] == 'Admin' ? l10n.translate('admin') : l10n.translate('member');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(member['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(member['email']!),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: member['role'] == 'Admin' ? Colors.orange.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            role,
            style: TextStyle(
              color: member['role'] == 'Admin' ? Colors.orange : Colors.blue,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddMemberButton(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          _showInviteDialog(context, l10n);
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(l10n.translate('invite_member')),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildInfoSection(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.translate('shared_bill_info'),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('invite_member')),
        content: TextField(
          decoration: InputDecoration(
            hintText: l10n.translate('invite_hint'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.translate('cancel'))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.translate('invite_sent'))),
              );
            },
            child: Text(l10n.translate('send_invite')),
          ),
        ],
      ),
    );
  }
}
