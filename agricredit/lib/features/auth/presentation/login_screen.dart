import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/auth/presentation/signup_screen.dart';
import 'package:agricredit/features/auth/presentation/signin_screen.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() { _fadeController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),

                // Premium Logo
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF1B5E20).withValues(alpha: 0.3), blurRadius: 32, offset: const Offset(0, 12)),
                        BoxShadow(color: const Color(0xFF43A047).withValues(alpha: 0.15), blurRadius: 60, spreadRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.agriculture_rounded, size: 52, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 28),

                // Title
                const Text('AgriCredit', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFF1B5E20), letterSpacing: -0.5)),
                const SizedBox(height: 8),
                Text(AppStrings.get('login_tagline', lang.code), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500], fontSize: 15, fontWeight: FontWeight.w400, letterSpacing: 0.2)),
                const SizedBox(height: 10),

                // Tag line
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1B5E20).withValues(alpha: 0.12)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 14, color: Color(0xFF2E7D32)),
                        const SizedBox(width: 6),
                        Text(AppStrings.get('login_security_tag', lang.code), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2E7D32), letterSpacing: 0.3)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 50),

                // Login Button → opens SignInScreen
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: const Color(0xFF1B5E20).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.login_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: 10),
                        Text(AppStrings.get('login_to_account', lang.code), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Sign Up Button → opens SignUpScreen
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1B5E20).withValues(alpha: 0.25), width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 12)],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_add_rounded, color: Color(0xFF1B5E20), size: 22),
                        const SizedBox(width: 10),
                        Text(AppStrings.get('create_new_account', lang.code), style: const TextStyle(color: Color(0xFF1B5E20), fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                // Bottom trust indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _trustBadge(Icons.shield_rounded, AppStrings.get('secure', lang.code)),
                    Container(width: 1, height: 20, color: Colors.grey[200], margin: const EdgeInsets.symmetric(horizontal: 16)),
                    _trustBadge(Icons.speed_rounded, AppStrings.get('instant', lang.code)),
                    Container(width: 1, height: 20, color: Colors.grey[200], margin: const EdgeInsets.symmetric(horizontal: 16)),
                    _trustBadge(Icons.account_balance_rounded, AppStrings.get('bank_ready', lang.code)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trustBadge(IconData icon, String label) {
    return Row(children: [
      Icon(icon, size: 16, color: Colors.grey[400]),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[500])),
    ]);
  }
}
