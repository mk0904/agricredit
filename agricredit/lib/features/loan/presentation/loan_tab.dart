import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/loan_model.dart';
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/core/models/farm_model.dart' as models;
import 'package:agricredit/main.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';

class LoanTab extends ConsumerStatefulWidget {
  const LoanTab({super.key});

  @override
  ConsumerState<LoanTab> createState() => _LoanTabState();
}

class _LoanTabState extends ConsumerState<LoanTab> {
  bool _showApplication = false;
  int _applicationStep = 0;
  double _selectedAmount = 100000;
  int _selectedTenure = 12;
  bool _isLoading = true;
  bool _isSubmitting = false;
  TrustScoreModel? _trustScore;
  List<models.FarmModel> _farms = [];
  List<LoanModel> _loans = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final svc = ref.read(supabaseServiceProvider);
    try {
      final results = await Future.wait([svc.getTrustScore(), svc.getFarms(), svc.getLoans()]);
      if (mounted) {
        setState(() {
          _trustScore = results[0] as TrustScoreModel?;
          _farms = results[1] as List<models.FarmModel>;
          _loans = results[2] as List<LoanModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: Color(0xFFF8FBF5), body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: _showApplication ? _buildApplicationFlow() : _buildOverview())),
    );
  }

  Widget _buildOverview() {
    final score = _trustScore?.totalScore ?? 500;
    final clampedScore = score < 0 ? 0 : (score > 1000 ? 1000 : score);
    final displayScore = (clampedScore / 10).round(); // 0–100 for UI
    final maxLoan = (60000 * _farms.length * score / 1000 * 1.3).toInt();
    final minLoan = (60000 * _farms.length * score / 1000 * 0.8).toInt();
    final minRate = score >= 700 ? 8.5 : score >= 400 ? 10.5 : 14.0;
    final maxRate = score >= 700 ? 10.5 : score >= 400 ? 14.0 : 18.0;
    final lang = ref.watch(languageProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 24)),
          const SizedBox(width: 12),
          Text(AppStrings.get('loan_access', lang.code), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 24),

        // Eligibility Banner
        Container(
          width: double.infinity, padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.diamond_rounded, color: Colors.amber, size: 20)),
              const SizedBox(width: 10),
              Text(AppStrings.get('your_eligibility', lang.code), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.verified_rounded, color: Colors.greenAccent, size: 14), const SizedBox(width: 4), Text(AppStrings.get('pre_approved', lang.code), style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 11))])),
            ]),
            const SizedBox(height: 20),
            Text(AppStrings.get('eligible_range', lang.code), style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
            const SizedBox(height: 4),
            Text('₹${_fmt(minLoan)} – ₹${_fmt(maxLoan)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              '${AppStrings.get('based_on_score', lang.code)} $displayScore & ${_farms.length} ${AppStrings.get('farms', lang.code)}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _es(Icons.percent_rounded, '$minRate–$maxRate%', AppStrings.get('interest', lang.code)),
                Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.15)),
                _es(Icons.calendar_month_rounded, score >= 700 ? '6–24mo' : '6–18mo', AppStrings.get('tenure_label', lang.code)),
                Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.15)),
                _es(Icons.speed_rounded, _trustScore?.riskCategory ?? 'Medium', AppStrings.get('risk', lang.code)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: () { setState(() { _showApplication = true; _selectedAmount = minLoan.toDouble().clamp(50000, maxLoan.toDouble()); }); },
          icon: const Icon(Icons.rocket_launch_rounded), label: Text(AppStrings.get('apply_new_loan', lang.code), style: const TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),

        // Existing loan applications
        if (_loans.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(AppStrings.get('your_applications', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          ..._loans.map((loan) => _buildLoanStatusCard(loan)),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildLoanStatusCard(LoanModel loan) {
    final statusColor = loan.status == 'Under Review' ? Colors.amber : loan.status == 'Approved' ? AppTheme.primaryGreen : Colors.red;
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 4)]),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.description_rounded, color: statusColor, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('₹${_fmt(loan.amount.toInt())} · ${loan.tenureMonths}mo', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: statusColor)), const SizedBox(width: 6), Text(loan.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13))]),
        ])),
        if (loan.emi != null) Text('₹${_fmt(loan.emi!.toInt())}/mo', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }

  Widget _buildApplicationFlow() {
    final lang = ref.watch(languageProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          GestureDetector(onTap: () { if (_applicationStep > 0) { setState(() => _applicationStep--); } else { setState(() => _showApplication = false); } },
            child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.arrow_back_rounded, size: 22))),
          const SizedBox(width: 12),
          Text(AppStrings.get('loan_application', lang.code), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 20),
        Row(children: List.generate(4, (i) {
          final isActive = i <= _applicationStep; final isCurrent = i == _applicationStep;
          return Expanded(child: Column(children: [
            Container(height: 5, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(gradient: isActive ? const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF66BB6A)]) : null, color: isActive ? null : Colors.grey[200], borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 6),
            Text([AppStrings.get('amount', lang.code), AppStrings.get('tenure', lang.code), AppStrings.get('review', lang.code), AppStrings.get('submit', lang.code)][i], style: TextStyle(fontSize: 10, fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal, color: isCurrent ? AppTheme.primaryGreen : Colors.grey[400])),
          ]));
        })),
        const SizedBox(height: 28),
        if (_applicationStep == 0) _step1(),
        if (_applicationStep == 1) _step2(),
        if (_applicationStep == 2) _step3(),
        if (_applicationStep == 3) _step4(),
      ],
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
            final svc = ref.read(supabaseServiceProvider);
            await svc.applyLoan(LoanModel(userId: svc.requireUserId, amount: _selectedAmount, tenureMonths: _selectedTenure));
            await _loadData();
            if (mounted) {
              setState(() { _isSubmitting = false; _showApplication = false; _applicationStep = 0; });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.white), const SizedBox(width: 8), Text(AppStrings.get('loan_application_submitted', lang.code))]), backgroundColor: AppTheme.primaryGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
            }
          },
          icon: const Icon(Icons.send_rounded), label: Text(AppStrings.get('submit_application', lang.code), style: const TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),
    ]);
  }

  Widget _nextBtn(VoidCallback onPressed, {required String label}) => SizedBox(width: double.infinity, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(label, style: const TextStyle(fontSize: 16))));
  Widget _rr(String l, String v, Color c) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(color: Colors.grey[600], fontSize: 14)), Text(v, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c))]));
  Widget _es(IconData i, String v, String l) => Column(children: [Icon(i, color: Colors.white70, size: 18), const SizedBox(height: 4), Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)), Text(l, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10))]);
  static String _fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}
