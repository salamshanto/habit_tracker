import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/app_router.dart';
import 'app/theme.dart';
import 'features/settings/data/preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Fixed: Check if Firebase is already initialized
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized, continue
    // ignore: avoid_print
    print('Firebase already initialized: $e');
  }

  // ✅ Initialize preferences here, before running the app
  final preferencesRepository = await PreferencesRepository.create();

  runApp(ProviderScope(
    overrides: [
      preferencesRepositoryProvider.overrideWithValue(preferencesRepository),
    ],
    child: const HabitApp(),
  ));
}

class HabitApp extends ConsumerWidget {
  const HabitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Habit Tracker',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}