import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('calendar')),
      ),
      body: Column(
        children: [
          TableCalendar(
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
              // Mock: Listrik PLN on 25th of every month
              if (day.day == 25) {
                return ['Bill'];
              }
              return [];
            },
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: _selectedDay == null 
              ? Center(child: Text(l10n.translate('select_date_to_view'))) 
              : _buildDayBills(_selectedDay!, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildDayBills(DateTime date, AppLocalizations l10n) {
    // Mock logic: Show bill if day is 25
    if (date.day == 25) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.bolt)),
              title: const Text('Listrik PLN'),
              subtitle: Text(l10n.translate('due_today')),
              trailing: Text(
                NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(350000),
                style: const TextStyle(fontWeight: FontWeight.bold)
              ),
            ),
          ),
        ],
      );
    }
    return Center(
      child: Text('${l10n.translate('empty_bills')} - ${DateFormat('dd MMM yyyy').format(date)}'),
    );
  }
}
