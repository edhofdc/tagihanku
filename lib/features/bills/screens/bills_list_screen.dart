import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/features/bills/screens/add_bill_screen.dart';
import 'package:uuid/uuid.dart';

class BillsListScreen extends ConsumerStatefulWidget {
  const BillsListScreen({super.key});

  @override
  ConsumerState<BillsListScreen> createState() => _BillsListScreenState();
}

class _BillsListScreenState extends ConsumerState<BillsListScreen> {
  String _searchQuery = '';
  String _selectedCategoryFilter = 'All';

  final List<String> _categories = [
    'All', 'Electricity', 'Water', 'Internet', 'Credit Card', 
    'Loan', 'Rent', 'Insurance', 'Streaming Subscription', 'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final l10n = AppLocalizations.of(context);
    
    // Fallback mock data if user is not logged in
    final List<BillModel> mockBills = [
      BillModel(
        id: '1',
        userId: 'user1',
        title: 'Listrik PLN',
        category: 'Electricity',
        amount: 350000,
        dueDate: DateTime.now().add(const Duration(days: 3)),
        status: 'pending',
        isRecurring: true,
        createdAt: DateTime.now(),
      ),
      BillModel(
        id: '2',
        userId: 'user1',
        title: 'Internet IndiHome',
        category: 'Internet',
        amount: 450000,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        status: 'pending',
        isRecurring: true,
        createdAt: DateTime.now(),
      ),
      BillModel(
        id: '3',
        userId: 'user1',
        title: 'Sewa Apartemen',
        category: 'Rent',
        amount: 2500000,
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        status: 'overdue',
        isRecurring: true,
        createdAt: DateTime.now(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('bills')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: l10n.translate('search_bill'),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategoryFilter == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(cat == 'All' ? l10n.translate('all_categories') : 
                                    (cat == 'Other' ? l10n.translate('other') : cat)),
                        onSelected: (selected) {
                          setState(() => _selectedCategoryFilter = cat);
                        },
                        selectedColor: Colors.blue.withOpacity(0.2),
                        checkmarkColor: Colors.blue,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      body: user == null 
        ? _buildBillsList(_filterBills(mockBills), ref, l10n) 
        : ref.watch(billsProvider(user.uid)).when(
            data: (bills) {
              final filtered = _filterBills(bills);
              return filtered.isEmpty ? _buildEmptyState(l10n) : _buildBillsList(filtered, ref, l10n);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
    );
  }

  List<BillModel> _filterBills(List<BillModel> bills) {
    return bills.where((bill) {
      final matchesSearch = bill.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategoryFilter == 'All' || bill.category == _selectedCategoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(l10n.translate('unpaid'), style: const TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(l10n.translate('add_bill'), style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBillsList(List<BillModel> bills, WidgetRef ref, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        return _buildBillCard(context, bill, ref, l10n);
      },
    );
  }

  Widget _buildBillCard(BuildContext context, BillModel bill, WidgetRef ref, AppLocalizations l10n) {
    final bool isOverdue = bill.status == 'overdue' || (bill.status == 'pending' && bill.dueDate.isBefore(DateTime.now()));
    final Color statusColor = bill.status == 'paid' 
        ? Colors.green 
        : (isOverdue ? Colors.red : Colors.orange);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.1),
                  child: Icon(_getCategoryIcon(bill.category), color: statusColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              bill.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddBillScreen(billToEdit: bill),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      Text(
                        bill.category,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(bill.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        bill.status == 'paid' ? l10n.translate('paid').toUpperCase() : 
                        (isOverdue ? l10n.translate('overdue').toUpperCase() : l10n.translate('unpaid').toUpperCase()),
                        style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.translate('due_date')}: ${DateFormat('dd MMM yyyy').format(bill.dueDate)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                if (bill.status != 'paid')
                  TextButton.icon(
                    onPressed: () => _markAsPaid(context, bill, ref, l10n),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(l10n.translate('paid')),
                    style: TextButton.styleFrom(foregroundColor: Colors.green),
                  )
                else
                  Row(
                    children: [
                      const Icon(Icons.check_circle, size: 18, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(l10n.translate('paid'), style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Electricity': return Icons.bolt;
      case 'Water': return Icons.water_drop;
      case 'Internet': return Icons.wifi;
      case 'Credit Card': return Icons.credit_card;
      case 'Loan': return Icons.money;
      case 'Rent': return Icons.home;
      case 'Insurance': return Icons.security;
      case 'Streaming Subscription': return Icons.play_circle_fill;
      default: return Icons.receipt;
    }
  }

  Future<void> _markAsPaid(BuildContext context, BillModel bill, WidgetRef ref, AppLocalizations l10n) async {
    final bool isOverdue = bill.status == 'overdue' || bill.dueDate.isBefore(DateTime.now());
    final TextEditingController fineController = TextEditingController(text: '0');

    // Show confirmation dialog with fine input if overdue
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('confirm_payment')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.translate('confirm_payment_msg')} ${bill.title}?'),
            if (isOverdue) ...[
              const SizedBox(height: 20),
              Text(l10n.translate('bill_overdue_msg'), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: fineController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.translate('fine_amount'),
                  hintText: l10n.translate('fine_amount_hint'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixText: 'Rp ',
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.translate('cancel'))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: Text(l10n.translate('yes_paid')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final double fine = double.tryParse(fineController.text) ?? 0;
        
        // Update bill status and save payment with fine
        await ref.read(dataServiceProvider).updateBill(bill.copyWith(status: 'paid'));
        
        // Create payment record (simulated persistence in data service)
        final payment = PaymentModel(
          id: const Uuid().v4(),
          billId: bill.id,
          paidAmount: bill.amount + fine,
          fineAmount: fine,
          paymentDate: DateTime.now(),
        );
        
        await ref.read(dataServiceProvider).addPayment(payment, bill.id);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.translate('success_paid'))),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}
