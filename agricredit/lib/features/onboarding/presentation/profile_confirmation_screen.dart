import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/profile_model.dart';
import 'package:agricredit/features/onboarding/presentation/farm_geo_validation_screen.dart';
import 'package:agricredit/main.dart';

class ProfileConfirmationScreen extends ConsumerStatefulWidget {
  const ProfileConfirmationScreen({super.key});

  @override
  ConsumerState<ProfileConfirmationScreen> createState() => _ProfileConfirmationScreenState();
}

class _ProfileConfirmationScreenState extends ConsumerState<ProfileConfirmationScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  String _irrigationType = 'Borewell';
  int _yearsFarming = 5;
  bool _isLoading = true;
  bool _isSaving = false;
  ProfileModel? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final svc = ref.read(supabaseServiceProvider);
    final profile = await svc.getProfile();
    if (profile != null && mounted) {
      setState(() {
        _profile = profile;
        _nameCtrl.text = profile.name;
        _phoneCtrl.text = profile.phone ?? '';
        _addressCtrl.text = profile.address ?? '';
        _districtCtrl.text = profile.district ?? '';
        _stateCtrl.text = profile.state ?? '';
        _villageCtrl.text = profile.village ?? '';
        _irrigationType = profile.irrigationType ?? 'Borewell';
        _yearsFarming = profile.yearsFarming;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);
    final svc = ref.read(supabaseServiceProvider);

    try {
      await svc.updateProfile({
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'district': _districtCtrl.text.trim(),
        'state': _stateCtrl.text.trim(),
        'village': _villageCtrl.text.trim(),
        'irrigation_type': _irrigationType,
        'years_farming': _yearsFarming,
      });
    } catch (e) {
      // If user not authenticated yet, silently continue
      debugPrint('Profile update failed: $e');
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.push(context, MaterialPageRoute(builder: (_) => const FarmGeoValidationScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Your Profile'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_rounded, color: AppTheme.primaryGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Your information was imported from KYC. Review and update if needed.',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildField('Full Name', _nameCtrl, Icons.person_rounded),
            _buildField('Phone Number', _phoneCtrl, Icons.phone_rounded, keyboardType: TextInputType.phone),
            _buildField('Address', _addressCtrl, Icons.home_rounded),
            _buildField('Village', _villageCtrl, Icons.location_city_rounded),
            _buildField('District', _districtCtrl, Icons.map_rounded),
            _buildField('State', _stateCtrl, Icons.flag_rounded),

            const SizedBox(height: 14),
            const Text('Irrigation Type', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Rainfed', 'Borewell', 'Canal', 'Drip'].map((type) {
                final isSelected = _irrigationType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: isSelected,
                  selectedColor: AppTheme.lightGreen,
                  onSelected: (_) => setState(() => _irrigationType = type),
                );
              }).toList(),
            ),

            const SizedBox(height: 14),
            const Text('Years of Farming', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _yearsFarming.toDouble(),
                    min: 0,
                    max: 50,
                    divisions: 50,
                    activeColor: AppTheme.primaryGreen,
                    label: '$_yearsFarming years',
                    onChanged: (v) => setState(() => _yearsFarming = v.toInt()),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$_yearsFarming yrs', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                ),
              ],
            ),

            const SizedBox(height: 24),
            _isSaving
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
                : ElevatedButton.icon(
                    onPressed: _saveAndContinue,
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text('Confirm & Continue'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
