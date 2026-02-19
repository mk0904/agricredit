import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agricredit/core/models/profile_model.dart';
import 'package:agricredit/core/models/farm_model.dart';
import 'package:agricredit/core/models/crop_model.dart';
import 'package:agricredit/core/models/trust_score_model.dart';
import 'package:agricredit/core/models/loan_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ── Auth ──────────────────────────────────────────────
  User? get currentUser => _client.auth.currentUser;
  String? get userId => currentUser?.id;

  /// Throws if user not logged in — call this to guard DB operations
  String get requireUserId {
    final uid = userId;
    if (uid == null) throw Exception('Not authenticated');
    return uid;
  }

  Future<AuthResponse> signUp({required String email, required String password, required String name}) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
  }

  Future<AuthResponse> signIn({required String email, required String password}) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  // ── Profile ───────────────────────────────────────────
  Future<ProfileModel?> getProfile() async {
    final uid = userId;
    if (uid == null) return null;
    final data = await _client.from('profiles').select().eq('id', uid).maybeSingle();
    if (data == null) return null;
    return ProfileModel.fromMap(data);
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    updates['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('profiles').update(updates).eq('id', requireUserId);
  }

  // ── Farms ─────────────────────────────────────────────
  Future<List<FarmModel>> getFarms() async {
    final uid = userId;
    if (uid == null) return [];
    final data = await _client.from('farms').select().eq('user_id', uid).order('created_at');
    return (data as List).map((e) => FarmModel.fromMap(e)).toList();
  }

  Future<FarmModel> addFarm(FarmModel farm) async {
    final data = await _client.from('farms').insert(farm.toInsertMap()).select().single();
    return FarmModel.fromMap(data);
  }

  Future<void> updateFarm(String farmId, Map<String, dynamic> updates) async {
    updates['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('farms').update(updates).eq('id', farmId);
  }

  Future<void> deleteFarm(String farmId) async {
    await _client.from('farms').delete().eq('id', farmId);
  }

  // ── Crops ─────────────────────────────────────────────
  Future<List<CropModel>> getCrops() async {
    final uid = userId;
    if (uid == null) return [];
    final data = await _client.from('crops').select().eq('user_id', uid).order('created_at', ascending: false);
    return (data as List).map((e) => CropModel.fromMap(e)).toList();
  }

  Future<List<CropModel>> getCropsForFarm(String farmId) async {
    final data = await _client.from('crops').select().eq('farm_id', farmId).order('created_at', ascending: false);
    return (data as List).map((e) => CropModel.fromMap(e)).toList();
  }

  Future<CropModel> addCrop(CropModel crop) async {
    final data = await _client.from('crops').insert(crop.toInsertMap()).select().single();
    return CropModel.fromMap(data);
  }

  // ── Trust Score ───────────────────────────────────────
  Future<TrustScoreModel?> getTrustScore() async {
    final uid = userId;
    if (uid == null) return null;
    final data = await _client.from('trust_scores').select().eq('user_id', uid).maybeSingle();
    if (data == null) return null;
    return TrustScoreModel.fromMap(data);
  }

  // ── Loans ─────────────────────────────────────────────
  Future<List<LoanModel>> getLoans() async {
    final uid = userId;
    if (uid == null) return [];
    final data = await _client.from('loans').select().eq('user_id', uid).order('applied_at', ascending: false);
    return (data as List).map((e) => LoanModel.fromMap(e)).toList();
  }

  Future<LoanModel> applyLoan(LoanModel loan) async {
    final data = await _client.from('loans').insert(loan.toInsertMap()).select().single();
    return LoanModel.fromMap(data);
  }

  // ── Aggregates ────────────────────────────────────────
  Future<double> getTotalAcres() async {
    final farms = await getFarms();
    return farms.fold<double>(0, (sum, f) => sum + f.acres);
  }
}
