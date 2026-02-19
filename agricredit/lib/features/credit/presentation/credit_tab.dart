import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/core/models/loan_model.dart';
import 'package:agricredit/core/models/farm_model.dart' as models;
import 'package:agricredit/main.dart';

import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:agricredit/features/credit/presentation/loan_application_screen.dart';

class CreditTab extends ConsumerStatefulWidget {
  const CreditTab({super.key});

  @override
  ConsumerState<CreditTab> createState() => _CreditTabState();
}

class _CreditTabState extends ConsumerState<CreditTab> with TickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnimation;
  TrustScoreModel? _trustScore;
  List<models.FarmModel> _farms = [];
  List<LoanModel> _loans = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _gaugeAnimation = CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic);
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
        _gaugeController.forward();
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() { _gaugeController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: Color(0xFFF8FBF5), body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: RefreshIndicator(
          onRefresh: () async { _gaugeController.reset(); await _loadData(); },
          color: AppTheme.primaryGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
            child: _buildCreditOverview(),
          ),
        ),
    );
  }

  // ═══════════════════════════════════════════════
  // UNIFIED CREDIT OVERVIEW
  // ═══════════════════════════════════════════════
  Widget _buildCreditOverview() {
    final ts = _trustScore ?? TrustScoreModel(userId: '', totalScore: 500);
    final score = ts.totalScore;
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
        // Header
        Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.credit_score_rounded, color: Colors.white, size: 24)),
          const SizedBox(width: 12),
          Text(AppStrings.get('credit_score', lang.code), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 24),

        // ── TRUST SCORE SECTION ─────────────────────
        Container(
          width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(children: [
            AnimatedBuilder(
              animation: _gaugeAnimation,
              builder: (context, child) {
                final animatedScore = (displayScore * _gaugeAnimation.value).toInt();
                return SizedBox(
                  height: 180,
                  width: 180,
                  child: CustomPaint(
                    painter: _PremiumGaugePainter(
                      progress: (displayScore / 100) * _gaugeAnimation.value,
                      animValue: _gaugeAnimation.value,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$animatedScore',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            '/ 100',
                            style: TextStyle(fontSize: 14, color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(22)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 18), const SizedBox(width: 6), Text(ts.ratingLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))])),
          ]),
        ),
        const SizedBox(height: 20),

        // Score Components (compact)
        Text(AppStrings.get('score_breakdown', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 12),
        _ScoreComponent(title: AppStrings.get('yield_stability', lang.code), score: ts.yieldStability, maxScore: 300, weight: '30%', icon: Icons.trending_up_rounded, gradient: const [Color(0xFF43A047), Color(0xFF66BB6A)], tips: const ['Add harvest data regularly', 'Upload mandi sale receipts']),
        _ScoreComponent(title: AppStrings.get('crop_health', lang.code), score: ts.cropHealth, maxScore: 200, weight: '20%', icon: Icons.eco_rounded, gradient: const [Color(0xFF00897B), Color(0xFF26A69A)], tips: const ['Satellite data auto-updates', 'Upload crop photos']),
        _ScoreComponent(title: AppStrings.get('weather_resilience', lang.code), score: ts.weatherResilience, maxScore: 200, weight: '20%', icon: Icons.thunderstorm_rounded, gradient: const [Color(0xFF1565C0), Color(0xFF42A5F5)], tips: const ['Consider crop insurance', 'Drip irrigation helps']),
        _ScoreComponent(title: AppStrings.get('financial_behavior', lang.code), score: ts.financialBehavior, maxScore: 200, weight: '20%', icon: Icons.account_balance_rounded, gradient: const [Color(0xFFEF6C00), Color(0xFFFFA726)], tips: const ['Link bank account', 'Record expenses']),
        _ScoreComponent(title: AppStrings.get('repayment_history', lang.code), score: ts.repaymentHistory, maxScore: 100, weight: '10%', icon: Icons.verified_rounded, gradient: const [Color(0xFF6A1B9A), Color(0xFFAB47BC)], tips: const ['Pay on time', 'Maintain streak']),

        const SizedBox(height: 28),

        // ── LOAN SECTION ────────────────────────────
        Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 24)),
          const SizedBox(width: 12),
          Text(AppStrings.get('loan_eligibility', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        ]),
        const SizedBox(height: 14),

        // Eligibility Banner
        Container(
          width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF1976D2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: const Color(0xFF0D47A1).withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.diamond_rounded, color: Colors.amber, size: 18)),
              const SizedBox(width: 10),
              Text(AppStrings.get('loan_eligibility', lang.code), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.verified_rounded, color: Colors.greenAccent, size: 13), const SizedBox(width: 4), Text(AppStrings.get('eligible', lang.code), style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 10))])),
            ]),
            const SizedBox(height: 16),
            Text(AppStrings.get('eligible_range', lang.code), style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
            const SizedBox(height: 2),
            Text('₹${_fmt(minLoan)} – ₹${_fmt(maxLoan)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.get('based_on_score', lang.code)} $displayScore · ${_farms.length} ${AppStrings.get('farms', lang.code).toLowerCase()}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _es(Icons.percent_rounded, '$minRate–$maxRate%', AppStrings.get('min_rate', lang.code)),
                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                _es(Icons.calendar_month_rounded, score >= 700 ? '6–24mo' : '6–18mo', AppStrings.get('max_tenure', lang.code)),
                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                _es(Icons.speed_rounded, _trustScore?.riskCategory ?? 'Medium', AppStrings.get('risk', lang.code)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: maxLoan < 50000 ? null : () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LoanApplicationScreen(minLoan: minLoan.toDouble(), maxLoan: maxLoan.toDouble())),
            );
            // Refresh data when returning, in case a loan was submitted
            _loadData();
          },
          icon: const Icon(Icons.rocket_launch_rounded),
          label: Text(maxLoan < 50000 ? AppStrings.get('not_eligible_min_50k', lang.code) : AppStrings.get('apply_new_loan', lang.code), style: const TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: maxLoan < 50000 ? Colors.grey : null,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        )),

        // Existing loans
        if (_loans.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(AppStrings.get('active_loans', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 10),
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

  Widget _rr(String l, String v, Color c) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(color: Colors.grey[600], fontSize: 14)), Text(v, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c))]));
  Widget _es(IconData i, String v, String l) => Column(children: [Icon(i, color: Colors.white70, size: 16), const SizedBox(height: 3), Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)), Text(l, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10))]);
  static String _fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}

// ═══════════════════════════════════════════════
// GAUGE PAINTER (from TrustScoreTab)
// ═══════════════════════════════════════════════
class _PremiumGaugePainter extends CustomPainter {
  final double progress; final double animValue;
  _PremiumGaugePainter({required this.progress, required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0.75 * pi, 1.5 * pi, false, Paint()..color = Colors.white.withValues(alpha: 0.08)..style = PaintingStyle.stroke..strokeWidth = 24..strokeCap = StrokeCap.round);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0.75 * pi, 1.5 * pi, false, Paint()..color = Colors.white.withValues(alpha: 0.15)..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round);
    if (progress > 0.001) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final sweepAngle = 1.5 * pi * progress;
      final gradient = SweepGradient(startAngle: 0.75 * pi, endAngle: 0.75 * pi + sweepAngle, colors: const [Color(0xFFA5D6A7), Colors.white]);
      canvas.drawArc(rect, 0.75 * pi, sweepAngle, false, Paint()..shader = gradient.createShader(rect)..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round);
    }
    if (progress > 0) {
      final angle = 0.75 * pi + 1.5 * pi * progress;
      final dotCenter = Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      canvas.drawCircle(dotCenter, 8, Paint()..color = Colors.white);
      canvas.drawCircle(dotCenter, 5, Paint()..color = const Color(0xFFA5D6A7));
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════
// SCORE COMPONENT (from TrustScoreTab)
// ═══════════════════════════════════════════════
class _ScoreComponent extends StatefulWidget {
  final String title; final int score; final int maxScore; final String weight; final IconData icon; final List<Color> gradient; final List<String> tips;
  const _ScoreComponent({required this.title, required this.score, required this.maxScore, required this.weight, required this.icon, required this.gradient, required this.tips});
  @override
  State<_ScoreComponent> createState() => _ScoreComponentState();
}

class _ScoreComponentState extends State<_ScoreComponent> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final pct = widget.score / widget.maxScore;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _expanded ? widget.gradient.first.withValues(alpha: 0.4) : Colors.grey[100]!),
          boxShadow: [BoxShadow(color: _expanded ? widget.gradient.first.withValues(alpha: 0.08) : Colors.grey.withValues(alpha: 0.05), blurRadius: _expanded ? 12 : 4, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: LinearGradient(colors: widget.gradient), borderRadius: BorderRadius.circular(10)), child: Icon(widget.icon, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Flexible(child: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))), const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(5)), child: Text(widget.weight, style: TextStyle(fontSize: 9, color: Colors.grey[600], fontWeight: FontWeight.bold)))]),
              const SizedBox(height: 6),
              Stack(children: [Container(height: 6, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(3))), FractionallySizedBox(widthFactor: pct, child: Container(height: 6, decoration: BoxDecoration(gradient: LinearGradient(colors: widget.gradient), borderRadius: BorderRadius.circular(3))))]),
            ])),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${widget.score}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: widget.gradient.first)), Text('/${widget.maxScore}', style: TextStyle(fontSize: 11, color: Colors.grey[400]))]),
            const SizedBox(width: 4),
            AnimatedRotation(turns: _expanded ? 0.5 : 0, duration: const Duration(milliseconds: 300), child: Icon(Icons.expand_more, size: 20, color: Colors.grey[400])),
          ]),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Column(children: [
              const SizedBox(height: 12), Container(height: 1, color: Colors.grey[100]), const SizedBox(height: 12),
              const Align(alignment: Alignment.centerLeft, child: Text('How to improve:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.black54))),
              const SizedBox(height: 6),
              ...widget.tips.map((tip) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(margin: const EdgeInsets.only(top: 2), padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: widget.gradient.first.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(Icons.lightbulb_outline_rounded, size: 12, color: widget.gradient.first)),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: const TextStyle(fontSize: 12, height: 1.4))),
              ]))),
            ]),
          ),
        ]),
      ),
    );
  }
}
