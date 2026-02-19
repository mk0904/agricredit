import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/profile_model.dart';
import 'package:agricredit/core/models/farm_model.dart' as models;
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/features/auth/presentation/login_screen.dart';
import 'package:agricredit/features/agent/presentation/voice_agent_screen.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:agricredit/main.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  ProfileModel? _profile;
  TrustScoreModel? _trustScore;
  List<models.FarmModel> _farms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final svc = ref.read(supabaseServiceProvider);
    try {
      final results = await Future.wait([svc.getProfile(), svc.getTrustScore(), svc.getFarms()]);
      if (mounted) {
        setState(() {
          _profile = results[0] as ProfileModel?;
          _trustScore = results[1] as TrustScoreModel?;
          _farms = results[2] as List<models.FarmModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLanguageSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final current = ref.watch(languageProvider);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppStrings.get('select_language', current.code), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...AppLanguage.values.map((lang) => ListTile(
                  leading: Text(lang.code == 'en' ? '🇺🇸' : lang.code == 'hi' ? '🇮🇳' : '🇮🇳', style: const TextStyle(fontSize: 24)),
                  title: Text(lang.displayName, style: TextStyle(fontWeight: current == lang ? FontWeight.bold : FontWeight.normal, color: current == lang ? AppTheme.primaryGreen : Colors.black87)),
                  trailing: current == lang ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen) : null,
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(lang);
                    Navigator.pop(context);
                  },
                )),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showHelpSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final lang = ref.watch(languageProvider);
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.get('help_support', lang.code), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(AppStrings.get('help_support', lang.code), style: TextStyle(color: Colors.grey[700], fontSize: 13)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.chat_rounded, color: AppTheme.primaryGreen),
                title: const Text('Chat with AgriBot'),
                subtitle: const Text('Ask questions about loans, crops and your score'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VoiceAgentScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: Color(0xFFF8FBF5), body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)));
    }

    final p = _profile;
    final totalAcres = _farms.fold<double>(0, (s, f) => s + f.acres);
    final lang = ref.watch(languageProvider);
    final rawScore = _trustScore?.totalScore ?? 0;
    final clampedScore = rawScore < 0 ? 0 : (rawScore > 1000 ? 1000 : rawScore);
    final displayScore = (clampedScore / 10).round(); // 0–100 for UI

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: RefreshIndicator(
          onRefresh: _loadData,
          color: AppTheme.primaryGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
            child: Column(children: [
              const SizedBox(height: 10),

              // Header Card
              Container(
                width: double.infinity, padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Column(children: [
                  Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 3)),
                    child: CircleAvatar(radius: 42, backgroundColor: Colors.white.withValues(alpha: 0.2), child: const Icon(Icons.person_rounded, size: 48, color: Colors.white))),
                  const SizedBox(height: 14),
                  Text(p?.name ?? AppStrings.get('farmer_label', lang.code), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('${p?.village ?? ''}, ${p?.district ?? ''}, ${p?.state ?? ''}', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _stat('${_farms.length}', AppStrings.get('farms', lang.code)),
                      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.15)),
                      _stat(totalAcres.toStringAsFixed(1), AppStrings.get('acres', lang.code)),
                      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.15)),
                      _stat('$displayScore', AppStrings.get('score', lang.code)),
                      Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.15)),
                      _stat('${p?.yearsFarming ?? 0}+', AppStrings.get('years', lang.code)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),

              // Verification
              Row(children: [
                Expanded(child: _verCard(Icons.fingerprint_rounded, AppStrings.get('aadhaar', lang.code), p?.aadhaarHash != null ? AppStrings.get('kyc_verified_label', lang.code) : AppStrings.get('not_linked', lang.code), AppTheme.primaryGreen, p?.aadhaarHash != null)),
                const SizedBox(width: 12),
                Expanded(child: _verCard(Icons.agriculture_rounded, AppStrings.get('kisan_id', lang.code), p?.kisanId != null ? AppStrings.get('active', lang.code) : AppStrings.get('not_linked', lang.code), Colors.amber[700]!, p?.kisanId != null)),
              ]),
              const SizedBox(height: 20),

              // Sections
              _section(Icons.landscape_rounded, AppStrings.get('my_farms', lang.code), const [Color(0xFF43A047), Color(0xFF66BB6A)], [
                _item(Icons.crop_square, AppStrings.get('total_acres', lang.code), '${totalAcres.toStringAsFixed(1)} ${AppStrings.get('acres', lang.code)} (${_farms.length} ${AppStrings.get('farms', lang.code).toLowerCase()})'),
                _item(Icons.location_on, AppStrings.get('location', lang.code), '${p?.district ?? '—'}, ${p?.state ?? '—'}'),
                _item(Icons.water_drop, 'Irrigation', p?.irrigationType ?? '—'),
              ]),
              const SizedBox(height: 14),
              _section(Icons.account_balance_rounded, AppStrings.get('bank_account', lang.code), const [Color(0xFF1565C0), Color(0xFF42A5F5)], [
                _item(Icons.business, AppStrings.get('bank', lang.code), 'State Bank of India'),
                _item(Icons.credit_card, AppStrings.get('account', lang.code), '••••••4521'),
                _item(Icons.check_circle, AppStrings.get('status', lang.code), AppStrings.get('verified', lang.code)),
              ]),
              const SizedBox(height: 14),

              // Settings
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 4)]),
                child: Consumer(
                  builder: (context, ref, _) {
                    final lang = ref.watch(languageProvider);
                    return Column(children: [
                      _tile(Icons.language_rounded, AppStrings.get('language', lang.code), lang.displayName, () => _showLanguageSelector(context)),
                      Divider(color: Colors.grey[100]),
                      _tile(Icons.help_outline_rounded, AppStrings.get('help_support', lang.code), '', () => _showHelpSupport(context)),
                      Divider(color: Colors.grey[100]),
                      _tile(Icons.info_outline_rounded, AppStrings.get('about_agricredit', lang.code), 'v1.0.0', () {}),
                    ]);
                  },
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: () async {
                  final svc = ref.read(supabaseServiceProvider);
                  await svc.signOut();
                  if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: Text(AppStrings.get('logout', ref.watch(languageProvider).code), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red, width: 1.5), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              )),
              const SizedBox(height: 20),
            ]),
          ),
        ),
    );
  }

  static Widget _stat(String v, String l) => Column(children: [Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 2), Text(l, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11))]);

  Widget _verCard(IconData icon, String title, String sub, Color color, bool verified) => Container(
    padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 4)]),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 22)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Row(children: [if (verified) Icon(Icons.check_circle_rounded, color: color, size: 14), if (verified) const SizedBox(width: 4), Flexible(child: Text(sub, style: TextStyle(color: Colors.grey[600], fontSize: 11), overflow: TextOverflow.ellipsis))]),
      ])),
    ]),
  );

  Widget _section(IconData icon, String title, List<Color> gradient, List<Widget> items) => Container(
    padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 4)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: LinearGradient(colors: gradient), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.white, size: 20)), const SizedBox(width: 12), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))]),
      const SizedBox(height: 16),
      ...items,
    ]),
  );

  Widget _item(IconData icon, String l, String v) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Icon(icon, size: 18, color: Colors.grey[400]), const SizedBox(width: 12), Expanded(child: Text(l, style: TextStyle(color: Colors.grey[600], fontSize: 14))), Flexible(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), textAlign: TextAlign.end))]));

  Widget _tile(IconData icon, String l, String t, VoidCallback onTap) => InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [Icon(icon, color: AppTheme.primaryGreen, size: 22), const SizedBox(width: 14), Expanded(child: Text(l, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15))), if (t.isNotEmpty) Text(t, style: TextStyle(color: Colors.grey[500], fontSize: 13)), const SizedBox(width: 4), Icon(Icons.chevron_right_rounded, color: Colors.grey[400], size: 20)])));
}
