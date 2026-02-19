import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/profile_model.dart';
import 'package:agricredit/core/models/farm_model.dart' as models;
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:agricredit/main.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  ProfileModel? _profile;
  TrustScoreModel? _trustScore;
  List<models.FarmModel> _farms = [];
  int _cropCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final svc = ref.read(supabaseServiceProvider);
    try {
      final results = await Future.wait([
        svc.getProfile(),
        svc.getTrustScore(),
        svc.getFarms(),
        svc.getCrops(),
      ]);
      if (mounted) {
        setState(() {
          _profile = results[0] as ProfileModel?;
          _trustScore = results[1] as TrustScoreModel?;
          _farms = results[2] as List<models.FarmModel>;
          _cropCount = (results[3] as List).length;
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
      return const Scaffold(
        backgroundColor: Color(0xFFF8FBF5),
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)),
      );
    }

    final totalAcres = _farms.fold<double>(0, (sum, f) => sum + f.acres);
    final rawScore = _trustScore?.totalScore ?? 500;
    final clampedScore = rawScore < 0 ? 0 : (rawScore > 1000 ? 1000 : rawScore);
    final displayScore = (clampedScore / 10).round(); // 0–100 scale for UI
    final lang = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: RefreshIndicator(
          onRefresh: _loadData,
          color: AppTheme.primaryGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Language Selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppTheme.primaryGreen.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.spa_rounded, color: AppTheme.primaryGreen, size: 20),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'AgriCredit',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))],
                      ),
                      child: Consumer(
                        builder: (context, ref, _) {
                          final currentLang = ref.watch(languageProvider);
                          return DropdownButtonHideUnderline(
                            child: DropdownButton<AppLanguage>(
                              value: currentLang,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Colors.grey),
                              isDense: true,
                              style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600),
                              onChanged: (AppLanguage? newValue) {
                                if (newValue != null) {
                                  ref.read(languageProvider.notifier).setLanguage(newValue);
                                }
                              },
                              items: AppLanguage.values.map<DropdownMenuItem<AppLanguage>>((AppLanguage lang) {
                                return DropdownMenuItem<AppLanguage>(
                                  value: lang,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(lang.code == 'en' ? '🇺🇸' : lang.code == 'hi' ? '🇮🇳' : '🇮🇳', style: const TextStyle(fontSize: 16)),
                                      const SizedBox(width: 8),
                                      Text(lang.displayName),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Greeting
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(AppStrings.get('good_morning', lang.code), style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                                const SizedBox(height: 4),
                            Text('${_profile?.name ?? 'Farmer'} 🌾', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 8),
                            if (_profile?.kycVerified == true)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_rounded, color: Colors.greenAccent, size: 14),
                                    const SizedBox(width: 4),
                                    Text(AppStrings.get('kyc_verified', lang.code), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2)),
                        child: CircleAvatar(radius: 26, backgroundColor: Colors.white.withValues(alpha: 0.2), child: const Icon(Icons.person_rounded, color: Colors.white, size: 28)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Stats
                Row(
                  children: [
                    _QuickStat(icon: Icons.landscape_rounded, value: '${_farms.length}', label: AppStrings.get('my_farms', lang.code), gradient: const [Color(0xFF43A047), Color(0xFF66BB6A)]),
                    const SizedBox(width: 10),
                    _QuickStat(icon: Icons.crop_square_rounded, value: totalAcres.toStringAsFixed(1), label: AppStrings.get('acres', lang.code), gradient: const [Color(0xFF00897B), Color(0xFF26A69A)]),
                    const SizedBox(width: 10),
                    _QuickStat(icon: Icons.grass_rounded, value: '$_cropCount', label: AppStrings.get('crops', lang.code), gradient: const [Color(0xFF795548), Color(0xFFA1887F)]),
                  ],
                ),
                const SizedBox(height: 20),

                // Weather Card
                _WeatherCard(lang: lang),
                const SizedBox(height: 14),

                // Trust Score Card
                _TrustScoreCard(score: displayScore, ratingLabel: _trustScore?.ratingLabel ?? 'Good', lang: lang),
                const SizedBox(height: 14),

                // Loan Eligibility Card
                _LoanEligibilityCard(score: rawScore, farmCount: _farms.length, lang: lang),
                const SizedBox(height: 20),

                // Schemes Section
                _SchemesCard(profile: _profile, score: displayScore, lang: lang),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final IconData icon; final String value; final String label; final List<Color> gradient;
  const _QuickStat({required this.icon, required this.value, required this.label, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 6)]),
        child: Column(
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: LinearGradient(colors: gradient), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.white, size: 20)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: gradient.first)),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final AppLanguage lang;
  const _WeatherCard({required this.lang});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF64B5F6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: const Color(0xFF1565C0).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 22)),
              const SizedBox(width: 10),
              Expanded(child: Text(AppStrings.get('weather_today', lang.code), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('28°C', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)), Text(AppStrings.get('sunny', lang.code), style: const TextStyle(color: Colors.white70, fontSize: 12))]),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _wm(Icons.water_drop_rounded, '68%', AppStrings.get('humidity', lang.code)),
                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                _wm(Icons.air_rounded, '12 km/h', AppStrings.get('wind', lang.code)),
                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                _wm(Icons.umbrella_rounded, '0%', AppStrings.get('rain', lang.code)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  static Widget _wm(IconData icon, String v, String l) => Column(children: [Icon(icon, color: Colors.white70, size: 18), const SizedBox(height: 4), Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)), Text(l, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10))]);
}

class _TrustScoreCard extends StatelessWidget {
  final int score; final String ratingLabel; final AppLanguage lang;
  const _TrustScoreCard({required this.score, required this.ratingLabel, required this.lang});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.06), blurRadius: 8)]),
      child: Row(
        children: [
          SizedBox(
            height: 90,
            width: 90,
            child: CustomPaint(
              painter: _MiniGaugePainter(score / 100), // 0–100 normalized
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const Text(
                      '/100',
                      style: TextStyle(fontSize: 9, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(AppStrings.get('your_trust_score', lang.code), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: AppTheme.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star_rounded, color: Colors.amber, size: 14), const SizedBox(width: 4), Text(ratingLabel, style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12))])),
          ])),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }
}

class _SchemesCard extends StatelessWidget {
  final ProfileModel? profile;
  final int score;
  final AppLanguage lang;

  const _SchemesCard({required this.profile, required this.score, required this.lang});

  List<String> _buildSchemes() {
    final schemes = <String>[
      'PM-KISAN Income Support',
      'PM Fasal Bima Yojana',
      'Kisan Credit Card (KCC)',
    ];
    final state = (profile?.state ?? '').toLowerCase();
    if (state.contains('maharashtra')) schemes.add('MahaDBT Farmer Subsidy');
    if (state.contains('uttar pradesh')) schemes.add('UP Kisan Samman Nidhi');
    if (state.contains('tamil')) schemes.add('TN Farmers\' Welfare Scheme');
    if (score < 60) schemes.add('Soil Health Card & Training');
    return schemes.toSet().take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildSchemes();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: const Color(0xFF4A148C).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                AppStrings.get('schemes_for_you', lang.code),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.get('smart_scheme_suggestions', lang.code),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, color: Colors.amberAccent, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          s,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _MiniGaugePainter extends CustomPainter {
  final double progress;
  _MiniGaugePainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0.75 * pi, 1.5 * pi, false, Paint()..color = Colors.grey[200]!..style = PaintingStyle.stroke..strokeWidth = 8..strokeCap = StrokeCap.round);
    if (progress > 0.001) {
      final gradient = SweepGradient(startAngle: 0.75 * pi, endAngle: 0.75 * pi + 1.5 * pi * progress, colors: const [Color(0xFFA5D6A7), Color(0xFF1B5E20)]);
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0.75 * pi, 1.5 * pi * progress, false, Paint()..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))..style = PaintingStyle.stroke..strokeWidth = 8..strokeCap = StrokeCap.round);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LoanEligibilityCard extends StatelessWidget {
  final int score; final int farmCount; final AppLanguage lang;
  const _LoanEligibilityCard({required this.score, required this.farmCount, required this.lang});
  @override
  Widget build(BuildContext context) {
    final maxLoan = (60000 * farmCount * score / 1000 * 1.3).toInt();
    final minLoan = (60000 * farmCount * score / 1000 * 0.8).toInt();
    final minRate = score >= 700 ? 8.5 : score >= 400 ? 10.5 : 14.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 22)),
              const SizedBox(width: 10),
              Expanded(child: Text(AppStrings.get('loan_eligibility', lang.code), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 14), const SizedBox(width: 4), Text(AppStrings.get('eligible', lang.code), style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 11))])),
            ],
          ),
          const SizedBox(height: 16),
          Text('₹${_fmt(minLoan)} – ₹${_fmt(maxLoan)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('${AppStrings.get('based_on_score', lang.code)} $farmCount ${AppStrings.get('registered_farms', lang.code)}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            children: [
              _ls('$minRate%', AppStrings.get('min_rate', lang.code)),
              const SizedBox(width: 12),
                _ls(score >= 700 ? '24 mo' : '18 mo', AppStrings.get('max_tenure', lang.code)),
              const SizedBox(width: 12),
              _ls(score >= 700 ? AppStrings.get('low', lang.code) : AppStrings.get('medium', lang.code), AppStrings.get('risk', lang.code)),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _ls(String v, String l) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Column(children: [Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 2), Text(l, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10))])));
  static String _fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}
