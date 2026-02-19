import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/models/farm_model.dart';
import 'package:agricredit/core/models/crop_model.dart';
import 'package:agricredit/main.dart';
import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';

class AddFarmScreen extends ConsumerStatefulWidget {
  const AddFarmScreen({super.key});

  @override
  ConsumerState<AddFarmScreen> createState() => _AddFarmScreenState();
}

class _AddFarmScreenState extends ConsumerState<AddFarmScreen> {
  GoogleMapController? _mapController;
  LatLng _targetPosition = const LatLng(20.5937, 78.9629); // Default to India center
  bool _isLocationSelected = false;
  bool _isSubmitting = false;

  // Form Controllers
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  String? _selectedSoil;
  String? _selectedIrrigation;
  String? _selectedCrop;
  String? _selectedSeason;
  DateTime? _sowingDate;
  DateTime? _expectedHarvestDate;

  // Options
  final _soilTypes = ['Loamy', 'Sandy', 'Clay', 'Silt', 'Black'];
  final _irrigationTypes = ['Rainfed', 'Canal', 'Borewell', 'Drip'];
  final _cropTypes = ['Wheat', 'Rice', 'Maize', 'Sugarcane', 'Cotton', 'Pulses', 'Soybean', 'Potato'];
  final _seasons = ['Kharif', 'Rabi', 'Zaid', 'Annual'];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _targetPosition = LatLng(pos.latitude, pos.longitude);
      });
      _mapController?.animateCamera(CameraUpdate.newLatLng(_targetPosition));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _targetPosition, zoom: 15),
              onMapCreated: (c) => _mapController = c,
              onCameraMove: (pos) {
                if (!_isLocationSelected) {
                  _targetPosition = pos.target;
                }
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              markers: _isLocationSelected
                  ? {
                      Marker(
                        markerId: const MarkerId('selected_loc'),
                        position: _targetPosition,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                      )
                    }
                  : {},
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withValues(alpha: 0.35), Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppStrings.get('add_farm', lang.code),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            if (!_isLocationSelected) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 30),
                  child: Icon(Icons.location_on, color: AppTheme.primaryGreen, size: 40),
                ),
              ),
              Positioned(
                top: 70,
                right: 20,
                child: FloatingActionButton.small(
                  onPressed: _determinePosition,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.my_location, color: Colors.black87),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 20,
                right: 20,
                child: SafeArea(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _isLocationSelected = true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primaryGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      AppStrings.get('confirm_location', lang.code),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
            if (_isLocationSelected)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FractionallySizedBox(
                  heightFactor: 0.7,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      24,
                      24,
                      MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppStrings.get('farm_details', lang.code),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, color: Colors.grey),
                                  onPressed: () => setState(() => _isLocationSelected = false),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _nameController,
                              decoration: _inputDeco(
                                AppStrings.get('farm_name', lang.code),
                                Icons.edit_location_alt_rounded,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _areaController,
                              keyboardType: TextInputType.number,
                              decoration: _inputDeco(
                                AppStrings.get('area_acres', lang.code),
                                Icons.crop_square_rounded,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              AppStrings.get('soil_type', lang.code),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _soilTypes
                                  .map(
                                    (t) => _iconPill(
                                      t,
                                      _soilIcon(t),
                                      _selectedSoil,
                                      (v) => setState(() => _selectedSoil = v),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              AppStrings.get('irrigation_type', lang.code),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _irrigationTypes
                                  .map(
                                    (t) => _iconPill(
                                      t,
                                      _irrigationIcon(t),
                                      _selectedIrrigation,
                                      (v) => setState(() => _selectedIrrigation = v),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              AppStrings.get('crop', lang.code),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _cropTypes
                                  .map(
                                    (t) => _iconPill(
                                      t,
                                      _cropIcon(t),
                                      _selectedCrop,
                                      (v) => setState(() => _selectedCrop = v),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              AppStrings.get('season', lang.code),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _seasons
                                  .map(
                                    (t) => _iconPill(
                                      t,
                                      _seasonIcon(t),
                                      _selectedSeason,
                                      (v) => setState(() => _selectedSeason = v),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _pickDate(isSowing: true),
                                    child: _dateChip(
                                      AppStrings.get('sowing_date', lang.code),
                                      _sowingDate,
                                      lang,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _pickDate(isSowing: false),
                                    child: _dateChip(
                                      AppStrings.get('expected_harvest', lang.code),
                                      _expectedHarvestDate,
                                      lang,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: _isSubmitting
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: AppTheme.primaryGreen,
                                      ),
                                    )
                                  : ElevatedButton(
                                      onPressed: _submitFarm,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryGreen,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        AppStrings.get('save_farm', lang.code),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _iconPill(String label, IconData icon, String? selectedValue, ValueChanged<String> onSelect) {
    final isSelected = label == selectedValue;
    return GestureDetector(
      onTap: () => onSelect(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.primaryGreen : Colors.grey[300]!),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey[600]),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
        ]),
      ),
    );
  }

  IconData _soilIcon(String value) {
    switch (value) {
      case 'Loamy':
        return Icons.grass;
      case 'Sandy':
        return Icons.waves;
      case 'Clay':
        return Icons.terrain;
      case 'Silt':
        return Icons.blur_on;
      case 'Black':
        return Icons.grain;
      default:
        return Icons.landscape_rounded;
    }
  }

  IconData _irrigationIcon(String value) {
    switch (value) {
      case 'Rainfed':
        return Icons.cloud_queue;
      case 'Canal':
        return Icons.water;
      case 'Borewell':
        return Icons.water_drop;
      case 'Drip':
        return Icons.opacity;
      default:
        return Icons.water_drop_outlined;
    }
  }

  IconData _cropIcon(String value) {
    switch (value) {
      case 'Wheat':
        return Icons.grain;
      case 'Rice':
        return Icons.rice_bowl;
      case 'Maize':
        return Icons.eco_rounded;
      case 'Sugarcane':
        return Icons.grass;
      case 'Cotton':
        return Icons.cloud_queue;
      case 'Pulses':
        return Icons.spa_rounded;
      case 'Soybean':
        return Icons.spa;
      case 'Potato':
        return Icons.set_meal;
      default:
        return Icons.eco_outlined;
    }
  }

  IconData _seasonIcon(String value) {
    switch (value) {
      case 'Kharif':
        return Icons.wb_sunny_rounded;
      case 'Rabi':
        return Icons.ac_unit;
      case 'Zaid':
        return Icons.grain;
      case 'Annual':
        return Icons.all_inclusive;
      default:
        return Icons.calendar_today;
    }
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey[400]),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 1.5)),
    );
  }

  Widget _dateChip(String label, DateTime? value, AppLanguage lang) {
    final text = value != null ? value.toIso8601String().split('T').first : AppStrings.get('select_date', lang.code);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.black54),
              const SizedBox(width: 6),
              Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isSowing}) async {
    final now = DateTime.now();
    final initial = isSowing ? (_sowingDate ?? now) : (_expectedHarvestDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        if (isSowing) {
          _sowingDate = picked;
        } else {
          _expectedHarvestDate = picked;
        }
      });
    }
  }

  Future<void> _submitFarm() async {
    if (_nameController.text.isEmpty || _areaController.text.isEmpty) {
      final lang = ref.read(languageProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.get('please_fill_all_fields', lang.code))));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final svc = ref.read(supabaseServiceProvider);
      final created = await svc.addFarm(FarmModel(
        userId: svc.requireUserId,
        name: _nameController.text,
        acres: double.tryParse(_areaController.text) ?? 0,
        latitude: _targetPosition.latitude,
        longitude: _targetPosition.longitude,
        irrigationType: _selectedIrrigation,
        soilType: _selectedSoil,
      ));
      if (_selectedCrop != null && created.id != null) {
        await svc.addCrop(CropModel(
          farmId: created.id!,
          userId: svc.requireUserId,
          cropName: _selectedCrop!,
          season: _selectedSeason,
          sowingDate: _sowingDate,
          expectedHarvest: _expectedHarvestDate,
        ));
      }
      if (mounted) {
        Navigator.pop(context, true); // Return success
      }
    } catch (e) {
      if (mounted) {
        final lang = ref.read(languageProvider);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.get('failed_to_save_farm', lang.code))));
        setState(() => _isSubmitting = false);
      }
    }
  }
}
