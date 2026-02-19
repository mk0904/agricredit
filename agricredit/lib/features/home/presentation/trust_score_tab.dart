import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/main.dart';

class TrustScoreTab extends ConsumerStatefulWidget {
  const TrustScoreTab({super.key});

  @override
  ConsumerState<TrustScoreTab> createState() => _TrustScoreTabState();
}

class _TrustScoreTabState extends ConsumerState<TrustScoreTab> with TickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnimation;
  TrustScoreModel? _trustScore;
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
      final score = await svc.getTrustScore();
      if (mounted) {
        setState(() { _trustScore = score; _isLoading = false; });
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

    final ts = _trustScore ?? TrustScoreModel(userId: '', totalScore: 500);
    final rawScore = ts.totalScore;
    final clampedScore = rawScore < 0 ? 0 : (rawScore > 1000 ? 1000 : rawScore);
    final displayScore = (clampedScore / 10).round(); // 0–100 for UI

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async { _gaugeController.reset(); await _loadData(); },
          color: AppTheme.primaryGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.speed_rounded, color: Colors.white, size: 24)),
                  const SizedBox(width: 12),
                  Text('Agri-Trust Score', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 28),

                // Main Score Card
                Container(
                  width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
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
                          height: 200,
                          width: 200,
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
                                      fontSize: 52,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Text(
                                    '/ 100',
                                    style: TextStyle(fontSize: 16, color: Colors.white54),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(24)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 20), const SizedBox(width: 6), Text(ts.ratingLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))])),
                  ]),
                ),
                const SizedBox(height: 24),

                const Align(alignment: Alignment.centerLeft, child: Text('Score Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                const SizedBox(height: 14),

                _ScoreComponent(title: 'Yield Stability', score: ts.yieldStability, maxScore: 300, weight: '30%', icon: Icons.trending_up_rounded, gradient: const [Color(0xFF43A047), Color(0xFF66BB6A)], tips: const ['Add harvest data regularly', 'Upload mandi sale receipts']),
                _ScoreComponent(title: 'Crop Health', score: ts.cropHealth, maxScore: 200, weight: '20%', icon: Icons.eco_rounded, gradient: const [Color(0xFF00897B), Color(0xFF26A69A)], tips: const ['Satellite data auto-updates', 'Upload crop photos']),
                _ScoreComponent(title: 'Weather Resilience', score: ts.weatherResilience, maxScore: 200, weight: '20%', icon: Icons.thunderstorm_rounded, gradient: const [Color(0xFF1565C0), Color(0xFF42A5F5)], tips: const ['Consider crop insurance', 'Drip irrigation helps']),
                _ScoreComponent(title: 'Financial Behavior', score: ts.financialBehavior, maxScore: 200, weight: '20%', icon: Icons.account_balance_rounded, gradient: const [Color(0xFFEF6C00), Color(0xFFFFA726)], tips: const ['Link bank account', 'Record expenses']),
                _ScoreComponent(title: 'Repayment History', score: ts.repaymentHistory, maxScore: 100, weight: '10%', icon: Icons.verified_rounded, gradient: const [Color(0xFF6A1B9A), Color(0xFFAB47BC)], tips: const ['Pay on time', 'Maintain streak']),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _expanded ? widget.gradient.first.withValues(alpha: 0.4) : Colors.grey[100]!),
          boxShadow: [BoxShadow(color: _expanded ? widget.gradient.first.withValues(alpha: 0.08) : Colors.grey.withValues(alpha: 0.05), blurRadius: _expanded ? 12 : 4, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: LinearGradient(colors: widget.gradient), borderRadius: BorderRadius.circular(12)), child: Icon(widget.icon, color: Colors.white, size: 22)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Flexible(child: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))), const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(6)), child: Text(widget.weight, style: TextStyle(fontSize: 10, color: Colors.grey[600], fontWeight: FontWeight.bold)))]),
              const SizedBox(height: 8),
              Stack(children: [Container(height: 8, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))), FractionallySizedBox(widthFactor: pct, child: Container(height: 8, decoration: BoxDecoration(gradient: LinearGradient(colors: widget.gradient), borderRadius: BorderRadius.circular(4))))]),
            ])),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${widget.score}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: widget.gradient.first)), Text('/${widget.maxScore}', style: TextStyle(fontSize: 12, color: Colors.grey[400]))]),
            const SizedBox(width: 4),
            AnimatedRotation(turns: _expanded ? 0.5 : 0, duration: const Duration(milliseconds: 300), child: Icon(Icons.expand_more, color: Colors.grey[400])),
          ]),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Column(children: [
              const SizedBox(height: 14), Container(height: 1, color: Colors.grey[100]), const SizedBox(height: 14),
              const Align(alignment: Alignment.centerLeft, child: Text('How to improve:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54))),
              const SizedBox(height: 8),
              ...widget.tips.map((tip) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(margin: const EdgeInsets.only(top: 2), padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: widget.gradient.first.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(Icons.lightbulb_outline_rounded, size: 14, color: widget.gradient.first)),
                const SizedBox(width: 10),
                Expanded(child: Text(tip, style: const TextStyle(fontSize: 13, height: 1.4))),
              ]))),
            ]),
          ),
        ]),
      ),
    );
  }
}
