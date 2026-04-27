import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/services/premium_service.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/data/services/template_service.dart';
import 'package:tagihanku/data/services/notification_service.dart';
import 'package:uuid/uuid.dart';
import 'package:add_2_calendar/add_2_calendar.dart';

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
  late TimeOfDay _selectedTime;
  late bool _isRecurring;
  late String _recurringInterval;
  late bool _syncToCalendar;
  late String _selectedReminder;
  late IconData _selectedIcon;

  final List<String> _categories = [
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

  final List<IconData> _availableIcons = [
    Icons.receipt_outlined,
    Icons.bolt,
    Icons.water_drop,
    Icons.wifi,
    Icons.credit_card,
    Icons.home,
    Icons.car_rental,
    Icons.health_and_safety,
    Icons.movie_filter,
    Icons.shopping_cart,
    Icons.fastfood,
    Icons.school,
    Icons.fitness_center,
    Icons.pets,
    Icons.celebration,
    Icons.card_giftcard,
    Icons.phone_android,
    Icons.gas_meter,
    Icons.cleaning_services,
    Icons.security,
    Icons.family_restroom,
    Icons.commute,
    Icons.restaurant,
  ];

  @override
  void initState() {
    super.initState();
    final bill = widget.billToEdit;
    _titleController = TextEditingController(text: bill?.title ?? '');
    _amountController =
        TextEditingController(text: bill?.amount.round().toString() ?? '');
    _notesController = TextEditingController(text: bill?.notes ?? '');
    _customCategoryController = TextEditingController();

    _selectedCategory = bill?.category ?? 'Other';
    // If category from bill is not in standard list, set to 'Other' and put in custom
    if (bill != null && !_categories.contains(bill.category)) {
      _selectedCategory = 'Other';
      _customCategoryController.text = bill.category;
    }

    _selectedDueDate = bill?.dueDate ?? DateTime.now();
    _selectedTime = TimeOfDay.now();
    _isRecurring = bill?.isRecurring ?? false;
    _recurringInterval = bill?.recurringInterval ?? 'monthly';
    _syncToCalendar = false;
    _selectedReminder = 'H-1'; // Default reminder
    _selectedIcon = _getIconData(bill?.icon) ?? Icons.receipt_outlined;
  }

  IconData? _getIconData(String? iconName) {
    if (iconName == null) return null;
    try {
      return IconData(int.parse(iconName), fontFamily: 'MaterialIcons');
    } catch (e) {
      return null;
    }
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
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Colors.grey[50]
          : Colors.grey[900],
      appBar: AppBar(
        title: Text(
          isEditing ? l10n.translate('edit_bill') : l10n.translate('add_bill'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          if (!isEditing)
            IconButton(
              onPressed: () => _simulateOCR(l10n),
              icon: const Icon(Icons.document_scanner_rounded),
              tooltip: l10n.translate('scan'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isEditing) ...[
                _buildTemplateSection(l10n),
                const SizedBox(height: 24),
              ],
              _buildSectionCard(
                l10n.translate('general_info'),
                [
                  _buildTextField(
                    l10n.translate('bill_name'),
                    _titleController,
                    l10n.translate('example_bill_name'),
                    l10n,
                    icon: Icons.title_rounded,
                  ),
                  const SizedBox(height: 20),
                  _buildCategoryDropdown(l10n),
                  if (_selectedCategory == 'Other') ...[
                    const SizedBox(height: 20),
                    _buildTextField(
                      l10n.translate('custom_category'),
                      _customCategoryController,
                      l10n.translate('example_custom_category'),
                      l10n,
                      icon: Icons.category_rounded,
                    ),
                    const SizedBox(height: 20),
                    _buildIconPicker(l10n),
                  ],
                  const SizedBox(height: 20),
                  _buildTextField(
                    '${l10n.translate('amount')} (Rp)',
                    _amountController,
                    l10n.translate('example_amount'),
                    l10n,
                    keyboardType: TextInputType.number,
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionCard(
                l10n.translate('schedule_reminder'),
                [
                  _buildDatePicker(l10n),
                  const SizedBox(height: 20),
                  _buildReminderDropdown(l10n),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildSwitchRow(
                    l10n.translate('recurring'),
                    _isRecurring,
                    (val) => setState(() => _isRecurring = val),
                    icon: Icons.repeat_rounded,
                  ),
                  if (_isRecurring) ...[
                    const SizedBox(height: 12),
                    _buildRecurringIntervalDropdown(l10n),
                  ],
                  const SizedBox(height: 12),
                  _buildSwitchRow(
                    l10n.translate('calendar_sync'),
                    _syncToCalendar,
                    (val) => setState(() => _syncToCalendar = val),
                    icon: Icons.calendar_month_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionCard(
                l10n.translate('notes'),
                [
                  _buildTextField(
                    '',
                    _notesController,
                    l10n.translate('example_notes'),
                    l10n,
                    maxLines: 3,
                    icon: Icons.note_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSaveButton(l10n),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
                letterSpacing: 0.5,
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      String hint, AppLocalizations l10n,
      {TextInputType keyboardType = TextInputType.text,
      int maxLines = 1,
      IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: icon != null
                ? Icon(icon, color: Colors.blue[400], size: 20)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.blue, width: 1.5),
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[50]
                : Colors.grey[850],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) => value == null || value.isEmpty
              ? l10n.translate('field_required')
              : null,
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('category'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 15,
          ),
          items: _categories.map((cat) {
            String label = cat;
            if (cat == 'Other') label = '${l10n.translate('other')}';
            return DropdownMenuItem(value: cat, child: Text(label));
          }).toList(),
          onChanged: (val) => setState(() => _selectedCategory = val!),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.grid_view_rounded,
                color: Colors.blue[400], size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[50]
                : Colors.grey[850],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildIconPicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pilih Ikon',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 12),
        SizedBox(
          height: 54,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _availableIcons.length,
            itemBuilder: (context, index) {
              final icon = _availableIcons[index];
              final isSelected = _selectedIcon == icon;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => setState(() => _selectedIcon = icon),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 54,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? Colors.white : Colors.grey[600],
                      size: 22,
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

  Widget _buildDatePicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('due_date'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDueDate,
                    firstDate:
                        DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => _selectedDueDate = picked);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey[50]
                        : Colors.grey[850],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              size: 18, color: Colors.blue[400]),
                          const SizedBox(width: 12),
                          Text(
                            DateFormat('dd MMM yyyy').format(_selectedDueDate),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: InkWell(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                  );
                  if (picked != null) setState(() => _selectedTime = picked);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey[50]
                        : Colors.grey[850],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 18, color: Colors.blue[400]),
                      const SizedBox(width: 8),
                      Text(
                        _selectedTime.format(context),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecurringIntervalDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translate('recurring_interval'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _recurringInterval,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 15,
          ),
          items: [
            DropdownMenuItem(
                value: 'weekly', child: Text(l10n.translate('weekly'))),
            DropdownMenuItem(
                value: 'monthly', child: Text(l10n.translate('monthly'))),
            DropdownMenuItem(
                value: 'yearly', child: Text(l10n.translate('yearly'))),
          ],
          onChanged: (val) => setState(() => _recurringInterval = val!),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.event_repeat_rounded,
                color: Colors.blue[400], size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[50]
                : Colors.grey[850],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        Text(l10n.translate('reminder'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedReminder,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.notifications_active_rounded,
                color: Colors.blue[400], size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[50]
                : Colors.grey[850],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

  Widget _buildSwitchRow(String label, bool value, Function(bool) onChanged,
      {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: Colors.blue[400]),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue,
          activeTrackColor: Colors.blue.withOpacity(0.2),
        ),
      ],
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    final isEditing = widget.billToEdit != null;
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveBill,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          isEditing
              ? l10n.translate('update_bill')
              : l10n.translate('save_bill'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateSection(AppLocalizations l10n) {
    final templates = TemplateService.getPopularTemplates();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            l10n.translate('popular_templates'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final template = templates[index];
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: InkWell(
                  onTap: () => _applyTemplate(template),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 90,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue.withOpacity(0.1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child:
                              Icon(template.icon, color: Colors.blue, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          template.name.split(' (')[0],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                          maxLines: 1,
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
          final currentBills =
              await ref.read(dataServiceProvider).getBills(userId).first;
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

        final combinedDueDate = DateTime(
          _selectedDueDate.year,
          _selectedDueDate.month,
          _selectedDueDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );

        final bill = isEditing
            ? widget.billToEdit!.copyWith(
                title: _titleController.text,
                category: categoryToSave,
                amount: parsedAmount,
                dueDate: combinedDueDate,
                isRecurring: _isRecurring,
                recurringInterval: _recurringInterval,
                notes: _notesController.text,
                icon: _selectedCategory == 'Other'
                    ? _selectedIcon.codePoint.toString()
                    : null,
              )
            : BillModel(
                id: const Uuid().v4(),
                userId: userId,
                title: _titleController.text,
                category: categoryToSave,
                amount: parsedAmount,
                dueDate: combinedDueDate,
                status: 'pending',
                isRecurring: _isRecurring,
                recurringInterval: _recurringInterval,
                notes: _notesController.text,
                icon: _selectedCategory == 'Other'
                    ? _selectedIcon.codePoint.toString()
                    : null,
                createdAt: DateTime.now(),
              );

        if (_syncToCalendar) {
          await _addBillToCalendar(bill);
        }

        // Schedule notification reminder
        await NotificationService.scheduleBillReminder(bill);

        if (isEditing) {
          await ref.read(dataServiceProvider).updateBill(bill);
        } else {
          await ref.read(dataServiceProvider).addBill(bill);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(isEditing
                    ? l10n.translate('success_updated')
                    : l10n.translate('success_saved'))),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _addBillToCalendar(BillModel bill) async {
    Recurrence? recurrence;
    if (bill.isRecurring) {
      Frequency freq;
      switch (bill.recurringInterval) {
        case 'weekly':
          freq = Frequency.weekly;
          break;
        case 'monthly':
          freq = Frequency.monthly;
          break;
        case 'yearly':
          freq = Frequency.yearly;
          break;
        default:
          freq = Frequency.monthly;
      }
      recurrence = Recurrence(
        frequency: freq,
        interval: 1,
      );
    }

    final Event event = Event(
      title: 'Tagihan: ${bill.title}',
      description:
          'Bayar tagihan ${bill.title} sebesar Rp ${bill.amount.toInt()}\nCatatan: ${bill.notes}',
      location: 'TagihanKu App',
      startDate: bill.dueDate,
      endDate: bill.dueDate.add(const Duration(hours: 1)),
      allDay: false,
      recurrence: recurrence,
    );

    try {
      await Add2Calendar.addEvent2Cal(event);
    } catch (e) {
      debugPrint('Error adding to calendar: $e');
    }
  }
}
