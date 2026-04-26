import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/bill_model.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? 'guest_user_123';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('calendar')),
      ),
      body: ref.watch(billsProvider(userId)).when(
        data: (bills) {
          return Column(
            children: [
              TableCalendar<BillModel>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: (day) {
                  return bills.where((bill) => isSameDay(bill.dueDate, day)).toList();
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: _selectedDay == null 
                  ? Center(child: Text(l10n.translate('select_date_to_view'))) 
                  : _buildDayBills(_selectedDay!, bills, l10n),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildDayBills(DateTime date, List<BillModel> bills, AppLocalizations l10n) {
    final dayBills = bills.where((bill) => isSameDay(bill.dueDate, date)).toList();

    if (dayBills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: Theme.of(context).disabledColor.withOpacity(0.3)),
            const SizedBox(height: 12),
            Text(
              '${l10n.translate('empty_bills')} - ${DateFormat('dd MMM yyyy').format(date)}',
              style: TextStyle(color: Theme.of(context).disabledColor),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dayBills.length,
      itemBuilder: (context, index) {
        final bill = dayBills[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: const Icon(Icons.receipt_outlined, color: Colors.blue),
            ),
            title: Text(bill.title),
            subtitle: Text(
              bill.status == 'paid' ? l10n.translate('paid') : l10n.translate('unpaid'),
              style: TextStyle(
                color: bill.status == 'paid' ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            trailing: Text(
              NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(bill.amount),
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
          ),
        );
      },
    );
  }
}
