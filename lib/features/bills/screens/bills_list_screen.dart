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
  static final List<BillModel> _mockBills = [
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';
    final l10n = AppLocalizations.of(context);
    final searchQuery = ref.watch(billSearchQueryProvider);
    final selectedCategory = ref.watch(billCategoryFilterProvider);
    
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
                  onChanged: (value) => ref.read(billSearchQueryProvider.notifier).state = value,
                  decoration: InputDecoration(
                    hintText: l10n.translate('search_bill'),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                ),
              ),
              _CategoryFilterBar(
                selectedCategory: selectedCategory,
                onCategorySelected: (cat) => ref.read(billCategoryFilterProvider.notifier).state = cat,
              ),
            ],
          ),
        ),
      ),
      body: user == null 
        ? _buildBillsList(_filterMockBills(_mockBills, searchQuery, selectedCategory), ref, l10n) 
        : _buildFilteredList(userId, ref, l10n),
    );
  }

  List<BillModel> _filterMockBills(List<BillModel> bills, String query, String cat) {
    return bills.where((bill) {
      final matchesSearch = bill.title.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = cat == 'All' || bill.category == cat;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Widget _buildFilteredList(String userId, WidgetRef ref, AppLocalizations l10n) {
    final filteredBills = ref.watch(filteredBillsProvider(userId));
    final billsAsync = ref.watch(billsProvider(userId));

    return billsAsync.when(
      data: (_) {
        return filteredBills.isEmpty 
          ? _buildEmptyState(l10n) 
          : _buildBillsList(filteredBills, ref, l10n);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Theme.of(context).disabledColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            l10n.translate('empty_bills'), 
            style: TextStyle(fontSize: 18, color: Theme.of(context).disabledColor)
          ),
          const SizedBox(height: 8),
          Text(
            l10n.translate('add_first_bill'), 
            style: TextStyle(color: Theme.of(context).disabledColor.withOpacity(0.8))
          ),
        ],
      ),
    );
  }

  Widget _buildBillsList(List<BillModel> bills, WidgetRef ref, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        return _BillCard(
          bill: bills[index],
          onEdit: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddBillScreen(billToEdit: bills[index]),
              ),
            );
          },
          onMarkAsPaid: () => _markAsPaid(context, bills[index], ref, l10n),
        );
      },
    );
  }

  Future<void> _markAsPaid(BuildContext context, BillModel bill, WidgetRef ref, AppLocalizations l10n) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _PaymentConfirmationDialog(bill: bill),
    );

    if (result != null) {
      try {
        final double fine = result['fine'] ?? 0;
        
        // Update bill status and save payment with fine
        await ref.read(dataServiceProvider).updateBill(bill.copyWith(status: 'paid'));
        
        // Create payment record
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

class _PaymentConfirmationDialog extends StatefulWidget {
  final BillModel bill;
  const _PaymentConfirmationDialog({required this.bill});

  @override
  State<_PaymentConfirmationDialog> createState() => _PaymentConfirmationDialogState();
}

class _PaymentConfirmationDialogState extends State<_PaymentConfirmationDialog> {
  late final TextEditingController _fineController;
  late final bool _isOverdue;

  @override
  void initState() {
    super.initState();
    _isOverdue = widget.bill.status == 'overdue' || widget.bill.dueDate.isBefore(DateTime.now());
    _fineController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _fineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.translate('confirm_payment')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${l10n.translate('confirm_payment_msg')} ${widget.bill.title}?'),
          if (_isOverdue) ...[
            const SizedBox(height: 20),
            Text(l10n.translate('bill_overdue_msg'), 
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _fineController,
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
        TextButton(
          onPressed: () => Navigator.pop(context), 
          child: Text(l10n.translate('cancel'))
        ),
        ElevatedButton(
          onPressed: () {
            final double fine = double.tryParse(_fineController.text) ?? 0;
            Navigator.pop(context, {'fine': fine});
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green, 
            foregroundColor: Colors.white
          ),
          child: Text(l10n.translate('yes_paid')),
        ),
      ],
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  static const List<String> _categories = [
    'All', 'Electricity', 'Water', 'Internet', 'Credit Card', 
    'Loan', 'Rent', 'Insurance', 'Streaming Subscription', 'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(cat == 'All' ? l10n.translate('all_categories') : 
                          (cat == 'Other' ? l10n.translate('other') : cat)),
              onSelected: (selected) => onCategorySelected(cat),
              selectedColor: Colors.blue.withOpacity(0.2),
              checkmarkColor: Colors.blue,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final BillModel bill;
  final VoidCallback onEdit;
  final VoidCallback onMarkAsPaid;

  const _BillCard({
    required this.bill,
    required this.onEdit,
    required this.onMarkAsPaid,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isOverdue = bill.status == 'overdue' || (bill.status == 'pending' && bill.dueDate.isBefore(DateTime.now()));
    final Color statusColor = bill.status == 'paid' 
        ? Colors.green 
        : (isOverdue ? Colors.red : Colors.orange);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
                            onPressed: onEdit,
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
                    onPressed: onMarkAsPaid,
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
}
