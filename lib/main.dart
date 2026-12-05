import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/layout/app_scaffold.dart';
import 'core/services/hive_init.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/navigation/presentation/controllers/navigation_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables (e.g. GEMINI_API_KEY) safely
  try {
    await dotenv.load(fileName: 'assets/app.env');
    print(
      '[BUODO] assets/app.env loaded OK, GEMINI_API_KEY=${(dotenv.env['GEMINI_API_KEY'] ?? '').isNotEmpty ? 'PRESENT' : 'MISSING'}',
    );
  } catch (_) {
    try {
      await dotenv.load(fileName: '.env');
      print(
        '[BUODO] .env loaded OK, GEMINI_API_KEY=${(dotenv.env['GEMINI_API_KEY'] ?? '').isNotEmpty ? 'PRESENT' : 'MISSING'}',
      );
    } catch (e) {
      print('[BUODO] env FAILED to load: $e');
    }
  }

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  //Initialize Supabse
  await Supabase.initialize(
    url: 'https://rxuwtelwsolvsqbvzcna.supabase.co',
    publishableKey: 'sb_publishable_Q9bjkdewb1d9FP1--S-2UQ_tbTnzthh',
  );

  // Initialize Local Database (Hive) and open boxes
  await HiveInitService.init();

  runApp(const ProviderScope(child: BuodoApp()));
}

class BuodoApp extends StatelessWidget {
  const BuodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'BUØDO',
      debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
      home: ThemedScaffoldWrapper(),
    );
  }
}

class ThemedScaffoldWrapper extends ConsumerWidget {
  const ThemedScaffoldWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(navigationControllerProvider);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );

    return Theme(
      data: AppTheme.darkTheme(activeAccent: currentTab.accentColor),
      child: isAuthenticated ? const AppScaffold() : const AuthScreen(),
    );
  }
}
