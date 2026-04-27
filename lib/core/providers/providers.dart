import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/data/services/auth_service.dart';
import 'package:tagihanku/data/services/data_service.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/models/bill_model.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';

import 'package:flutter/material.dart';

// Service Providers
final localStorageServiceProvider =
    Provider<LocalStorageService>((ref) => LocalStorageService());
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final dataServiceProvider = Provider<DataService>((ref) => DataService());

// Locale Provider
final localeProvider = StateProvider<Locale>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  final code = storage.getLocale();
  return Locale(code);
});

// Theme Provider
final themeProvider = StateProvider<ThemeMode>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  final mode = storage.getThemeMode();
  return mode == 'dark' ? ThemeMode.dark : ThemeMode.light;
});

// Hide Amount Provider
final hideAmountProvider = StateProvider<bool>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return storage.getHideAmount();
});

// App Lock Provider
final appLockEnabledProvider = StateProvider<bool>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return storage.isAppLockEnabled();
});

// Auth State Provider
final authStateProvider = StreamProvider((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// User Provider
final userStreamProvider =
    StreamProvider.family<UserModel?, String>((ref, String userId) {
  return ref.watch(dataServiceProvider).getUserStream(userId);
});

// Bills Provider
final billsProvider = StreamProvider.family((ref, String userId) {
  return ref.watch(dataServiceProvider).getBills(userId);
});

// Search & Filter Providers for Bills
final billSearchQueryProvider = StateProvider<String>((ref) => '');
final billCategoryFilterProvider = StateProvider<String>((ref) => 'All');

final filteredBillsProvider =
    Provider.family<List<BillModel>, String>((ref, String userId) {
  final billsAsync = ref.watch(billsProvider(userId));
  final searchQuery = ref.watch(billSearchQueryProvider).toLowerCase();
  final categoryFilter = ref.watch(billCategoryFilterProvider);

  return billsAsync.when(
    data: (bills) {
      return bills.where((bill) {
        final matchesSearch = bill.title.toLowerCase().contains(searchQuery);
        final matchesCategory =
            categoryFilter == 'All' || bill.category == categoryFilter;
        return matchesSearch && matchesCategory;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
