import 'package:flutter/material.dart';
import 'package:tagihanku/features/bills/screens/bills_list_screen.dart';
import 'package:tagihanku/features/calendar/screens/calendar_screen.dart';
import 'package:tagihanku/features/statistics/screens/statistics_screen.dart';
import 'package:tagihanku/features/profile/screens/profile_screen.dart';
import 'package:tagihanku/features/dashboard/widgets/home_view.dart';
import 'package:tagihanku/features/bills/screens/add_bill_screen.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeView(onSeeAllBills: () => _changeTab(1)),
      const BillsListScreen(),
      const CalendarScreen(),
      const StatisticsScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _changeTab,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: AppLocalizations.of(context).translate('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            activeIcon: const Icon(Icons.receipt_long),
            label: AppLocalizations.of(context).translate('bills'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            activeIcon: const Icon(Icons.calendar_month),
            label: AppLocalizations.of(context).translate('calendar'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart_outlined),
            activeIcon: const Icon(Icons.bar_chart),
            label: AppLocalizations.of(context).translate('statistics'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: AppLocalizations.of(context).translate('profile'),
          ),
        ],
      ),
      floatingActionButton: (_currentIndex == 0 || _currentIndex == 1)
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddBillScreen()),
                );
              },
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(AppLocalizations.of(context).translate('add_bill')),
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            )
          : null,
    );
  }
}
