import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/loan_model.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:agricredit/main.dart';

class LoanApplicationScreen extends ConsumerStatefulWidget {
  final double minLoan;
  final double maxLoan;

  const LoanApplicationScreen({
    super.key,
    required this.minLoan,
    required this.maxLoan,
  });

  @override
  ConsumerState<LoanApplicationScreen> createState() => _LoanApplicationScreenState();
}

class _LoanApplicationScreenState extends ConsumerState<LoanApplicationScreen> {
  int _applicationStep = 0;
  double _selectedAmount = 100000;
  int _selectedTenure = 12;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Initialize amount safely
    final safeMax = widget.maxLoan < 50000 ? 50000.0 : widget.maxLoan;
    _selectedAmount = widget.minLoan.clamp(50000, safeMax);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      appBar: AppBar(
        title: Text(AppStrings.get('loan_application', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Progress Indicator
            Row(children: List.generate(4, (i) {
              final isActive = i <= _applicationStep;
              final isCurrent = i == _applicationStep;
              return Expanded(child: Column(children: [
                Container(height: 5, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(gradient: isActive ? const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF66BB6A)]) : null, color: isActive ? null : Colors.grey[200], borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 6),
                Text([
                  AppStrings.get('amount', lang.code),
                  AppStrings.get('tenure', lang.code),
                  AppStrings.get('review', lang.code),
                  AppStrings.get('submit', lang.code),
                ][i], style: TextStyle(fontSize: 10, fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal, color: isCurrent ? AppTheme.primaryGreen : Colors.grey[400])),
              ]));
            })),
            const SizedBox(height: 28),
            
            // Steps
            if (_applicationStep == 0) _step1(),
            if (_applicationStep == 1) _step2(),
            if (_applicationStep == 2) _step3(),
            if (_applicationStep == 3) _step4(),
          ],
        ),
      ),
    );
  }

  Widget _step1() {
    final lang = ref.watch(languageProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(AppStrings.get('select_loan_amount', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 32),
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 28), decoration: BoxDecoration(color: AppTheme.primaryGreen.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.15))),
        child: Center(child: Text('₹${_fmt(_selectedAmount.toInt())}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)))),
      const SizedBox(height: 20),
      SliderTheme(data: SliderTheme.of(context).copyWith(activeTrackColor: AppTheme.primaryGreen, inactiveTrackColor: Colors.grey[200], thumbColor: AppTheme.primaryGreen, trackHeight: 6),
        child: Slider(value: _selectedAmount, min: 50000, max: 500000, divisions: 45, onChanged: (v) => setState(() => _selectedAmount = v))),
      const SizedBox(height: 32),
      _nextBtn(() => setState(() => _applicationStep = 1), label: AppStrings.get('continue', lang.code)),
    ]);
  }

  Widget _step2() {
    final lang = ref.watch(languageProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(AppStrings.get('select_tenure', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 24),
      ...([6, 12, 18, 24].map((months) {
        final isSelected = _selectedTenure == months;
        final emi = (_selectedAmount * 1.095) / months;
        return GestureDetector(
          onTap: () => setState(() => _selectedTenure = months),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200), margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.05) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: isSelected ? AppTheme.primaryGreen : Colors.grey[200]!, width: isSelected ? 2 : 1)),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: (isSelected ? AppTheme.primaryGreen : Colors.grey[400]!).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.calendar_month_rounded, color: isSelected ? AppTheme.primaryGreen : Colors.grey[400], size: 22)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$months ${AppStrings.get('months', lang.code)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isSelected ? AppTheme.primaryGreen : Colors.black87)),
                Text('${AppStrings.get('emi', lang.code)}: ₹${_fmt(emi.toInt())}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ])),
              if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen, size: 24),
            ]),
          ),
        );
      })),
      const SizedBox(height: 20),
      _nextBtn(() => setState(() => _applicationStep = 2), label: AppStrings.get('continue', lang.code)),
    ]);
  }

  Widget _step3() {
    const interest = 9.5;
    final monthlyEmi = (_selectedAmount * (1 + interest / 100)) / _selectedTenure;
    final totalPayable = _selectedAmount * (1 + interest / 100);
    final lang = ref.watch(languageProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(AppStrings.get('review', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          _rr(AppStrings.get('amount', lang.code), '₹${_fmt(_selectedAmount.toInt())}', AppTheme.primaryGreen),
          Divider(color: Colors.grey[100]), _rr(AppStrings.get('tenure', lang.code), '$_selectedTenure ${AppStrings.get('months', lang.code)}', Colors.black87),
          Divider(color: Colors.grey[100]), _rr(AppStrings.get('interest_rate', lang.code), '$interest% p.a.', Colors.black87),
          Divider(color: Colors.grey[100]), _rr(AppStrings.get('monthly_emi', lang.code), '₹${_fmt(monthlyEmi.toInt())}', AppTheme.primaryGreen),
          Divider(color: Colors.grey[100]), _rr(AppStrings.get('total_payable', lang.code), '₹${_fmt(totalPayable.toInt())}', Colors.black87),
        ])),
      const SizedBox(height: 24),
      _nextBtn(() => setState(() => _applicationStep = 3), label: AppStrings.get('proceed_to_submit', lang.code)),
    ]);
  }

  Widget _step4() {
    final lang = ref.watch(languageProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(AppStrings.get('consent_submit', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[200]!)),
        child: Text(AppStrings.get('consent_text', lang.code), style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.black54))),
      const SizedBox(height: 24),
      SizedBox(width: double.infinity, child: _isSubmitting
        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
        : ElevatedButton.icon(
          onPressed: () async {
            setState(() => _isSubmitting = true);
            try {
              final svc = ref.read(supabaseServiceProvider);
              await svc.applyLoan(LoanModel(userId: svc.requireUserId, amount: _selectedAmount, tenureMonths: _selectedTenure));
              
              if (mounted) {
                setState(() => _isSubmitting = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.white), const SizedBox(width: 8), Text(AppStrings.get('loan_application_submitted', lang.code))]), backgroundColor: AppTheme.primaryGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
                Navigator.pop(context, true); // Return true to indicate success
              }
            } catch (e) {
              if (mounted) {
                setState(() => _isSubmitting = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.get('failed_to_submit', lang.code)), backgroundColor: Colors.red));
              }
            }
          },
          icon: const Icon(Icons.send_rounded), label: Text(AppStrings.get('submit_application', lang.code), style: const TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),
    ]);
  }

  Widget _nextBtn(VoidCallback onPressed, {required String label}) => SizedBox(width: double.infinity, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(label, style: const TextStyle(fontSize: 16))));
  Widget _rr(String l, String v, Color c) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(color: Colors.grey[600], fontSize: 14)), Text(v, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c))]));
  static String _fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}
