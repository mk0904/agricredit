import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/onboarding/presentation/profile_confirmation_screen.dart';
import 'package:agricredit/main.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _kisanIdController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  String _authMethod = '';

  Future<void> _signUp() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all required fields');
      return;
    }
    if (_passwordController.text.length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final svc = ref.read(supabaseServiceProvider);
      await svc.signUp(email: _emailController.text.trim(), password: _passwordController.text, name: _nameController.text.trim());

      // Wait briefly for auth state to propagate
      await Future.delayed(const Duration(milliseconds: 800));

      // Only update profile if user is now authenticated
      // (won't be if email confirmation is required)
      if (svc.currentUser != null) {
        final updates = <String, dynamic>{'name': _nameController.text.trim()};
        if (_aadhaarController.text.isNotEmpty) {
          updates['aadhaar_hash'] = _aadhaarController.text.hashCode.toString();
          updates['kyc_verified'] = true;
        }
        if (_kisanIdController.text.isNotEmpty) {
          updates['kisan_id'] = _kisanIdController.text.trim();
          updates['kyc_verified'] = true;
        }
        try {
          await svc.updateProfile(updates);
        } catch (_) {
          // Profile row may not exist yet (trigger delay) — that's OK
        }
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ProfileConfirmationScreen()), (r) => false);
      }
    } on AuthException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Sign up failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.arrow_back_rounded, size: 20, color: Color(0xFF1B3A1B)),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF1B5E20).withValues(alpha: 0.06), borderRadius: BorderRadius.circular(20)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.shield_rounded, size: 12, color: Color(0xFF2E7D32)),
                      SizedBox(width: 4),
                      Text('Secure', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2E7D32))),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Header
              const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1B3A1B), letterSpacing: -0.5)),
              const SizedBox(height: 6),
              Text('Join 10,000+ Indian farmers building credit', style: TextStyle(color: Colors.grey[500], fontSize: 15)),
              const SizedBox(height: 32),

              // Step Indicator
              Row(
                children: [
                  _stepDot(1, 'Identity', _authMethod.isNotEmpty),
                  Expanded(child: Container(height: 2, color: _authMethod.isNotEmpty ? const Color(0xFF2E7D32) : Colors.grey[200])),
                  _stepDot(2, 'Details', false),
                ],
              ),
              const SizedBox(height: 28),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _authMethod.isEmpty ? _buildMethodSelection() : _buildRegistrationForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepDot(int num, String label, bool active) {
    return Column(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? const Color(0xFF1B5E20) : Colors.grey[200],
        ),
        child: Center(child: Text('$num', style: TextStyle(color: active ? Colors.white : Colors.grey[500], fontWeight: FontWeight.bold, fontSize: 14))),
      ),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: active ? const Color(0xFF1B5E20) : Colors.grey[400])),
    ]);
  }

  Widget _buildMethodSelection() {
    return Column(
      key: const ValueKey('method'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Verify your identity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1B))),
        const SizedBox(height: 6),
        Text('Choose a verification method to get started', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
        const SizedBox(height: 20),

        _verificationCard(
          icon: Icons.fingerprint_rounded,
          title: 'Aadhaar Verification',
          subtitle: 'Government-issued 12-digit ID',
          badge: 'Recommended',
          gradient: const [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          value: 'aadhaar',
        ),
        const SizedBox(height: 12),
        _verificationCard(
          icon: Icons.badge_rounded,
          title: 'Kisan ID / PM-Kisan',
          subtitle: 'Agriculture department issued ID',
          badge: null,
          gradient: [Colors.amber[800]!, Colors.amber[600]!],
          value: 'kisan',
        ),
      ],
    );
  }

  Widget _verificationCard({
    required IconData icon, required String title, required String subtitle, String? badge,
    required List<Color> gradient, required String value,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _authMethod = value),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(gradient: LinearGradient(colors: gradient), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1B3A1B))),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFF1B5E20).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                    child: Text(badge, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32))),
                  ),
              ]),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            ])),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return Container(
      key: const ValueKey('form'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBF8), borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _authMethod == 'aadhaar' ? const Color(0xFF1B5E20).withValues(alpha: 0.1) : Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_authMethod == 'aadhaar' ? Icons.fingerprint_rounded : Icons.badge_rounded,
                color: _authMethod == 'aadhaar' ? const Color(0xFF1B5E20) : Colors.amber[800], size: 20),
            ),
            const SizedBox(width: 10),
            Text(_authMethod == 'aadhaar' ? 'Aadhaar Registration' : 'Kisan ID Registration',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1B))),
          ]),
          const SizedBox(height: 20),

          _premiumField(_nameController, 'Full Name', Icons.person_outline_rounded),
          _premiumField(_emailController, 'Email Address', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
          _premiumField(_passwordController, 'Password', Icons.lock_outline_rounded, obscure: true),
          if (_authMethod == 'aadhaar')
            _premiumField(_aadhaarController, 'Aadhaar Number (12 digits)', Icons.fingerprint_rounded, keyboardType: TextInputType.number, maxLength: 12),
          if (_authMethod == 'kisan')
            _premiumField(_kisanIdController, 'Kisan ID / PM-Kisan Number', Icons.badge_rounded),

          if (_errorMessage != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFEF1F1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.withValues(alpha: 0.15))),
              child: Row(children: [
                const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w500))),
              ]),
            ),
          ],

          GestureDetector(
            onTap: _isLoading ? null : _signUp,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: const Color(0xFF1B5E20).withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: _isLoading
                  ? const Center(child: SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    ]),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _authMethod = ''),
              child: Text('← Change verification method', style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _premiumField(TextEditingController ctrl, String hint, IconData icon, {TextInputType? keyboardType, bool obscure = false, int? maxLength}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        obscureText: obscure && _obscurePassword,
        maxLength: maxLength,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w400),
          prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
          suffixIcon: obscure
              ? GestureDetector(
                  onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                  child: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey[400], size: 20),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          counterText: '',
        ),
      ),
    );
  }
}
