import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/auth/presentation/login_screen.dart';
import 'package:agricredit/features/home/presentation/main_shell.dart';
import 'package:agricredit/core/services/supabase_service.dart';

final supabaseServiceProvider = Provider((ref) => SupabaseService());

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vjdtdphhvwwebfbbutqy.supabase.co',
    anonKey: 'sb_publishable_AJiUxWSD-4k5fgQTMup32Q_AJ4Ry5bv',
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const ProviderScope(child: AgriCreditApp()));
}

class AgriCreditApp extends StatelessWidget {
  const AgriCreditApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    final user = Supabase.instance.client.auth.currentUser;
    final isLoggedIn = session != null && user != null;

    return MaterialApp(
      title: 'AgriCredit',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const MainShell() : const LoginScreen(),
    );
  }
}
