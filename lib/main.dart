import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/theme/app_theme.dart';
import 'package:tagihanku/features/dashboard/screens/dashboard_screen.dart';
import 'package:tagihanku/features/auth/screens/login_screen.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';

import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tagihanku/core/providers/providers.dart';
import 'package:tagihanku/data/models/user_model.dart';
import 'package:tagihanku/data/services/notification_service.dart';

import 'package:tagihanku/features/auth/screens/pin_screen.dart';
import 'package:tagihanku/features/splash/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Storage
  final storageService = LocalStorageService();
  await storageService.init();

  // Initialize Notifications
  await NotificationService.init();

  // Create mock user if not exists for local mode
  if (storageService.getCachedUser() == null) {
    final mockUser = UserModel(
      userId: 'guest_user_123',
      name: 'Edho',
      email: 'edho@example.com',
      planType: 'free',
      subscriptionStatus: 'active',
      cloudEnabled: false,
      createdAt: DateTime.now(),
      financialScore: 85,
      level: 1,
      xp: 0,
    );
    await storageService.cacheUser(mockUser);
  }

  final String? savedPin = storageService.getPin();

  runApp(
    ProviderScope(
      child: TagihanKuApp(initialPinSet: savedPin != null),
    ),
  );
}

class TagihanKuApp extends ConsumerWidget {
  final bool initialPinSet;
  const TagihanKuApp({super.key, required this.initialPinSet});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeProvider);
    final isAppLockEnabled = ref.watch(appLockEnabledProvider);

    return MaterialApp(
      title: 'TagihanKu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: SplashScreen(
        initialPinSet: initialPinSet,
        isAppLockEnabled: isAppLockEnabled,
      ),
      locale: currentLocale,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('id', ''),
      ],
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/pin': (context) => const PinScreen(mode: PinMode.verify),
      },
    );
  }
}
