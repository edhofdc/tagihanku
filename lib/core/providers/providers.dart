import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/data/services/auth_service.dart';
import 'package:tagihanku/data/services/data_service.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';

import 'package:flutter/material.dart';

// Locale Provider
final localeProvider = StateProvider<Locale>((ref) {
  return const Locale('en');
});

// Theme Provider
final themeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.light;
});

// Hide Amount Provider
final hideAmountProvider = StateProvider<bool>((ref) {
  return false;
});

// Service Providers
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final dataServiceProvider = Provider<DataService>((ref) => DataService());
final localStorageServiceProvider = Provider<LocalStorageService>((ref) => LocalStorageService());

// Auth State Provider
final authStateProvider = StreamProvider((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// User Provider
final userStreamProvider = StreamProvider.family<UserModel?, String>((ref, String userId) {
  return ref.watch(dataServiceProvider).getUserStream(userId);
});

// Bills Provider
final billsProvider = StreamProvider.family((ref, String userId) {
  return ref.watch(dataServiceProvider).getBills(userId);
});
