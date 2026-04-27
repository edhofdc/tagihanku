import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/models/payment_model.dart';
import 'package:tagihanku/data/services/notification_service.dart';
import 'package:tagihanku/features/bills/screens/add_bill_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:lottie/lottie.dart';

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
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Colors.grey[50]
          : Colors.grey[900],
      appBar: AppBar(
        title: Text(l10n.translate('bills'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          _SummaryDashboard(userId: userId),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (value) =>
                  ref.read(billSearchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: l10n.translate('search_bill'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          _CategoryFilterBar(
            selectedCategory: selectedCategory,
            onCategorySelected: (cat) =>
                ref.read(billCategoryFilterProvider.notifier).state = cat,
          ),
          Expanded(
            child: user == null
                ? _BillsList(
                    bills: _filterMockBills(
                        _mockBills, searchQuery, selectedCategory),
                  )
                : _FilteredBillsList(userId: userId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddBillScreen()),
          );
        },
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.translate('add_bill')),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  List<BillModel> _filterMockBills(
      List<BillModel> bills, String query, String cat) {
    return bills.where((bill) {
      final matchesSearch =
          bill.title.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = cat == 'All' || bill.category == cat;
      return matchesSearch && matchesCategory;
    }).toList();
  }
}

class _SummaryDashboard extends ConsumerWidget {
  final String userId;
  const _SummaryDashboard({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final billsAsync = ref.watch(billsProvider(userId));

    return billsAsync.when(
      data: (bills) {
        final totalAmount = bills.fold(0.0, (sum, item) => sum + item.amount);
        final paidAmount = bills
            .where((b) => b.status == 'paid')
            .fold(0.0, (sum, item) => sum + item.amount);
        final remainingAmount = totalAmount - paidAmount;
        final double paidPercentage =
            totalAmount > 0 ? (paidAmount / totalAmount) * 100 : 0;

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.translate('total_monthly_bills'),
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            NumberFormat.currency(
                                    locale: 'id',
                                    symbol: 'Rp ',
                                    decimalDigits: 0)
                                .format(totalAmount),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  RepaintBoundary(
                    child: SizedBox(
                      height: 60,
                      width: 60,
                      child: Stack(
                        children: [
                          PieChart(
                            PieChartData(
                              sectionsSpace: 0,
                              centerSpaceRadius: 22,
                              sections: [
                                PieChartSectionData(
                                  color: Colors.white.withOpacity(0.3),
                                  value: 100 - paidPercentage,
                                  title: '',
                                  radius: 6,
                                ),
                                PieChartSectionData(
                                  color: Colors.white,
                                  value: paidPercentage,
                                  title: '',
                                  radius: 8,
                                ),
                              ],
                            ),
                          ),
                          Center(
                            child: Text(
                              '${paidPercentage.toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _SummaryItem(
                    label: l10n.translate('paid'),
                    amount: paidAmount,
                    icon: Icons.check_circle_outline,
                  ),
                  const SizedBox(width: 16),
                  _SummaryItem(
                    label: l10n.translate('unpaid'),
                    amount: remainingAmount,
                    icon: Icons.pending_actions,
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(height: 150),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 11),
                  ),
                  Text(
                    NumberFormat.currency(
                            locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                        .format(amount),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilteredBillsList extends ConsumerWidget {
  final String userId;
  const _FilteredBillsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filteredBills = ref.watch(filteredBillsProvider(userId));
    final billsAsync = ref.watch(billsProvider(userId));

    return billsAsync.when(
      data: (_) {
        return filteredBills.isEmpty
            ? _EmptyState()
            : _BillsList(bills: filteredBills);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class _BillsList extends ConsumerWidget {
  final List<BillModel> bills;
  const _BillsList({required this.bills});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        return _BillCard(
          bill: bill,
          onEdit: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddBillScreen(billToEdit: bill),
              ),
            );
          },
          onMarkAsPaid: () => _markAsPaid(context, bill, ref),
        );
      },
    );
  }

  Future<void> _markAsPaid(
      BuildContext context, BillModel bill, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _PaymentConfirmationDialog(bill: bill),
    );

    if (result != null) {
      try {
        final double fine = result['fine'] ?? 0;
        final String? proofPath = result['proof'];

        await ref
            .read(dataServiceProvider)
            .updateBill(bill.copyWith(status: 'paid'));

        final payment = PaymentModel(
          id: const Uuid().v4(),
          billId: bill.id,
          paidAmount: bill.amount + fine,
          fineAmount: fine,
          paymentDate: DateTime.now(),
          paymentProof: proofPath,
        );

        await ref.read(dataServiceProvider).addPayment(payment, bill.id);
        await NotificationService.cancelNotification(bill.id);

        if (context.mounted) {
          _showSuccessCelebration(context, l10n);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  void _showSuccessCelebration(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 3), () {
          if (context.mounted) Navigator.pop(context);
        });
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.network(
                'https://lottie.host/80c6e08c-0672-4638-9e53-d9d83a31c51b/vA4X8R7X5X.json',
                width: 280,
                height: 280,
                repeat: false,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.stars_rounded,
                      color: Colors.amber, size: 100);
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n.translate('success_paid'),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 100, color: Colors.blue.withOpacity(0.2)),
                  Transform.translate(
                    offset: const Offset(30, -30),
                    child: Icon(Icons.add_circle,
                        size: 40, color: Colors.blue[400]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.translate('empty_bills'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                l10n.translate('add_first_bill'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AddBillScreen()),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.translate('add_bill')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentConfirmationDialog extends StatefulWidget {
  final BillModel bill;
  const _PaymentConfirmationDialog({required this.bill});

  @override
  State<_PaymentConfirmationDialog> createState() =>
      _PaymentConfirmationDialogState();
}

class _PaymentConfirmationDialogState
    extends State<_PaymentConfirmationDialog> {
  late final TextEditingController _fineController;
  late final bool _isOverdue;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _isOverdue = widget.bill.status == 'overdue' ||
        widget.bill.dueDate.isBefore(DateTime.now());
    _fineController = TextEditingController(text: '0');
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024, // Resize agar tidak terlalu besar
        maxHeight: 1024,
        imageQuality: 80, // Kompresi kualitas
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.translate('camera')),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.translate('gallery')),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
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
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '${l10n.translate('confirm_payment_msg')} ${widget.bill.title}?'),
            const SizedBox(height: 20),
            if (_isOverdue) ...[
              Text(l10n.translate('bill_overdue_msg'),
                  style: const TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _fineController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.translate('fine_amount'),
                  hintText: l10n.translate('fine_amount_hint'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixText: 'Rp ',
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(l10n.translate('payment_proof'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _showImageSourceActionSheet(context),
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: _selectedImage != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child:
                                Image.file(_selectedImage!, fit: BoxFit.cover),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.red,
                              radius: 18,
                              child: IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 18, color: Colors.white),
                                onPressed: () =>
                                    setState(() => _selectedImage = null),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              size: 40, color: Colors.grey[600]),
                          const SizedBox(height: 8),
                          Text(l10n.translate('add_payment_proof'),
                              style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel'))),
        ElevatedButton(
          onPressed: () {
            final double fine = double.tryParse(_fineController.text) ?? 0;
            Navigator.pop(context, {
              'fine': fine,
              'proof': _selectedImage?.path,
            });
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green, foregroundColor: Colors.white),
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
    'All',
    'Electricity',
    'Water',
    'Internet',
    'Credit Card',
    'Loan',
    'Rent',
    'Insurance',
    'Streaming Subscription',
    'Other'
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
              label: Text(cat == 'All'
                  ? l10n.translate('all_categories')
                  : (cat == 'Other' ? l10n.translate('other') : cat)),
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
    final bool isOverdue = bill.status == 'overdue' ||
        (bill.status == 'pending' && bill.dueDate.isBefore(DateTime.now()));
    final Color statusColor = bill.status == 'paid'
        ? Colors.green
        : (isOverdue ? Colors.red : Colors.orange);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Status Indicator Bar
                Container(
                  width: 6,
                  color: statusColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                  bill.icon != null
                                      ? IconData(int.parse(bill.icon!),
                                          fontFamily: 'MaterialIcons')
                                      : _getCategoryIcon(bill.category),
                                  color: statusColor,
                                  size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bill.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    bill.category,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  NumberFormat.currency(
                                          locale: 'id',
                                          symbol: 'Rp ',
                                          decimalDigits: 0)
                                      .format(bill.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    bill.status == 'paid'
                                        ? l10n.translate('paid').toUpperCase()
                                        : (isOverdue
                                            ? l10n
                                                .translate('overdue')
                                                .toUpperCase()
                                            : l10n
                                                .translate('unpaid')
                                                .toUpperCase()),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.event_note,
                                    size: 16, color: Colors.grey[400]),
                                const SizedBox(width: 6),
                                Text(
                                  '${l10n.translate('due_date')}: ${DateFormat('dd MMM yyyy').format(bill.dueDate)}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit_note_rounded,
                                      size: 22, color: Colors.grey[400]),
                                  onPressed: onEdit,
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                                if (bill.status != 'paid') ...[
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: onMarkAsPaid,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.translate('pay'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.verified_rounded,
                                      size: 22, color: Colors.green[400]),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Electricity':
        return Icons.bolt;
      case 'Water':
        return Icons.water_drop;
      case 'Internet':
        return Icons.wifi;
      case 'Credit Card':
        return Icons.credit_card;
      case 'Loan':
        return Icons.money;
      case 'Rent':
        return Icons.home;
      case 'Insurance':
        return Icons.security;
      case 'Streaming Subscription':
        return Icons.play_circle_fill;
      default:
        return Icons.receipt;
    }
  }
}
