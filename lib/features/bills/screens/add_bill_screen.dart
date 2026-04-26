import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/services/premium_service.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/data/services/template_service.dart';
import 'package:uuid/uuid.dart';

class AddBillScreen extends ConsumerStatefulWidget {
  final BillModel? billToEdit;
  const AddBillScreen({super.key, this.billToEdit});

  @override
  ConsumerState<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends ConsumerState<AddBillScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late final TextEditingController _customCategoryController;
  
  late String _selectedCategory;
  late DateTime _selectedDueDate;
  late bool _isRecurring;
  late String _selectedReminder;

  final List<String> _categories = [
    'Electricity', 'Water', 'Internet', 'Credit Card', 
    'Loan', 'Rent', 'Insurance', 'Streaming Subscription', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    final bill = widget.billToEdit;
    _titleController = TextEditingController(text: bill?.title ?? '');
    _amountController = TextEditingController(text: bill?.amount.round().toString() ?? '');
    _notesController = TextEditingController(text: bill?.notes ?? '');
    _customCategoryController = TextEditingController();
    
    _selectedCategory = bill?.category ?? 'Other';
    // If category from bill is not in standard list, set to 'Other' and put in custom
    if (bill != null && !_categories.contains(bill.category)) {
      _selectedCategory = 'Other';
      _customCategoryController.text = bill.category;
    }
    
    _selectedDueDate = bill?.dueDate ?? DateTime.now();
    _isRecurring = bill?.isRecurring ?? false;
    _selectedReminder = 'H-1'; // Default reminder
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.billToEdit != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.translate('edit_bill') : l10n.translate('add_bill')),
        actions: [
          if (!isEditing)
            TextButton.icon(
              onPressed: () => _simulateOCR(l10n),
              icon: const Icon(Icons.document_scanner),
              label: Text(l10n.translate('scan')),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isEditing) ...[
                _buildTemplateSection(l10n),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),
              ],
              _buildTextField(l10n.translate('bill_name'), _titleController, l10n.translate('example_bill_name'), l10n),
              const SizedBox(height: 16),
              _buildCategoryDropdown(l10n),
              if (_selectedCategory == 'Other') ...[
                const SizedBox(height: 16),
                _buildTextField(l10n.translate('custom_category'), _customCategoryController, l10n.translate('example_custom_category'), l10n),
              ],
              const SizedBox(height: 16),
              _buildTextField('${l10n.translate('amount')} (Rp)', _amountController, l10n.translate('example_amount'), l10n, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              _buildDatePicker(l10n),
              const SizedBox(height: 16),
              _buildReminderDropdown(l10n),
              const SizedBox(height: 16),
              _buildSwitchRow(l10n.translate('recurring'), _isRecurring, (val) => setState(() => _isRecurring = val)),
              const SizedBox(height: 16),
              _buildTextField(l10n.translate('notes'), _notesController, l10n.translate('example_notes'), l10n, maxLines: 3),
              const SizedBox(height: 32),
              _buildSaveButton(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, AppLocalizations l10n, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).cardColor,
          ),
          validator: (value) => value == null || value.isEmpty ? l10n.translate('field_required') : null,
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('category'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          items: _categories.map((cat) {
            String label = cat;
            if (cat == 'Other') label = '${l10n.translate('other')}';
            return DropdownMenuItem(value: cat, child: Text(label));
          }).toList(),
          onChanged: (val) => setState(() => _selectedCategory = val!),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).cardColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('due_date'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDueDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 3650)),
            );
            if (picked != null) setState(() => _selectedDueDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).cardColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormat('dd MMMM yyyy').format(_selectedDueDate)),
                const Icon(Icons.calendar_today, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReminderDropdown(AppLocalizations l10n) {
    final List<Map<String, String>> reminderOptions = [
      {'val': 'None', 'label': l10n.translate('no_reminder')},
      {'val': 'DayOf', 'label': l10n.translate('reminder_day')},
      {'val': 'H-1', 'label': l10n.translate('reminder_h1')},
      {'val': 'H-3', 'label': l10n.translate('reminder_h3')},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('reminder'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedReminder,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).cardColor,
          ),
          items: reminderOptions.map((opt) {
            return DropdownMenuItem(
              value: opt['val'],
              child: Text(opt['label']!),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedReminder = val!),
        ),
      ],
    );
  }

  Widget _buildSwitchRow(String label, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    final isEditing = widget.billToEdit != null;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _saveBill,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          isEditing ? l10n.translate('update_bill') : l10n.translate('save_bill'), 
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
        ),
      ),
    );
  }

  Widget _buildTemplateSection(AppLocalizations l10n) {
    final templates = TemplateService.getPopularTemplates();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.translate('popular_templates'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.translate('select_template_hint'),
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final template = templates[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => _applyTemplate(template),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 80,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blue.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.blue.withOpacity(0.05),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(template.icon, color: Colors.blue, size: 24),
                        const SizedBox(height: 4),
                        Text(
                          template.name.split(' (')[0],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _applyTemplate(BillTemplate template) {
    setState(() {
      _titleController.text = template.name;
      _selectedCategory = template.category;
      if (template.defaultAmount != null) {
        _amountController.text = template.defaultAmount!.round().toString();
      }
      if (template.defaultNotes != null) {
        _notesController.text = template.defaultNotes!;
      }
    });
  }

  Future<void> _simulateOCR(AppLocalizations l10n) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(l10n.translate('analyzing_bill')),
              ],
            ),
          ),
        ),
      ),
    );

    // Simulate network/processing delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pop(context);
      setState(() {
        _titleController.text = 'PLN Distribusi Jakarta';
        _amountController.text = '525000';
        _selectedCategory = 'Electricity';
        _notesController.text = 'Hasil Scan Otomatis - ID: 12234455';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate('scan_success'))),
      );
    }
  }

  Future<void> _saveBill() async {
    if (_formKey.currentState!.validate()) {
      final l10n = AppLocalizations.of(context);
      final user = ref.read(authServiceProvider).currentUser;
      final userId = user?.uid ?? 'guest_user_123';
      final isEditing = widget.billToEdit != null;
      
      try {
        if (!isEditing) {
          // Get user data for plan check
          final userData = await ref.read(userStreamProvider(userId).future);
          final currentBills = await ref.read(dataServiceProvider).getBills(userId).first;
          final String planType = userData?.planType ?? 'free';
          
          if (!PremiumService.canAddMoreBills(currentBills.length, planType)) {
            if (mounted) PremiumService.showUpgradeModal(context);
            return;
          }
        }
        
        final categoryToSave = _selectedCategory == 'Other' 
            ? _customCategoryController.text 
            : _selectedCategory;

        final double? parsedAmount = double.tryParse(_amountController.text);
        if (parsedAmount == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.translate('invalid_amount'))),
            );
          }
          return;
        }

        final bill = isEditing 
          ? widget.billToEdit!.copyWith(
              title: _titleController.text,
              category: categoryToSave,
              amount: parsedAmount,
              dueDate: _selectedDueDate,
              isRecurring: _isRecurring,
              notes: _notesController.text,
            )
          : BillModel(
              id: const Uuid().v4(),
              userId: userId,
              title: _titleController.text,
              category: categoryToSave,
              amount: parsedAmount,
              dueDate: _selectedDueDate,
              status: 'pending',
              isRecurring: _isRecurring,
              notes: _notesController.text,
              createdAt: DateTime.now(),
            );

        if (isEditing) {
          await ref.read(dataServiceProvider).updateBill(bill);
        } else {
          await ref.read(dataServiceProvider).addBill(bill);
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isEditing ? l10n.translate('success_updated') : l10n.translate('success_saved'))),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}
