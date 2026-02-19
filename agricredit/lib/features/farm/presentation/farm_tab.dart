import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/core/services/supabase_service.dart';
import 'package:agricredit/core/models/farm_model.dart' as models;
import 'package:agricredit/core/models/crop_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:agricredit/main.dart';

import 'package:agricredit/core/providers/language_provider.dart';
import 'package:agricredit/core/constants/app_strings.dart';
import 'package:agricredit/features/farm/presentation/add_farm_screen.dart';
import 'package:agricredit/features/farm/presentation/edit_farm_screen.dart';

class FarmTab extends ConsumerStatefulWidget {
  const FarmTab({super.key});

  @override
  ConsumerState<FarmTab> createState() => _FarmTabState();
}

class _FarmTabState extends ConsumerState<FarmTab> {
  List<models.FarmModel> _farms = [];
  Map<String, List<CropModel>> _cropsByFarm = {};
  int? _selectedFarmIndex;
  bool _isLoading = true;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final svc = ref.read(supabaseServiceProvider);
    try {
      final farms = await svc.getFarms();
      final cropsMap = <String, List<CropModel>>{};
      for (final farm in farms) {
        if (farm.id != null) {
          cropsMap[farm.id!] = await svc.getCropsForFarm(farm.id!);
        }
      }
      if (mounted) {
        setState(() {
          _farms = farms;
          _cropsByFarm = cropsMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  LatLng _getMapCenter() {
    if (_selectedFarmIndex != null && _farms[_selectedFarmIndex!].latitude != null) {
      return LatLng(_farms[_selectedFarmIndex!].latitude!, _farms[_selectedFarmIndex!].longitude!);
    }
    if (_farms.isNotEmpty && _farms.first.latitude != null) {
      return LatLng(_farms.first.latitude!, _farms.first.longitude!);
    }
    return const LatLng(20.5937, 78.9629); // India center
  }

  Set<Marker> _getMarkers() {
    return _farms.asMap().entries.where((e) => e.value.latitude != null).map((entry) {
      final i = entry.key;
      final farm = entry.value;
      final hue = farm.status == 'Active' ? BitmapDescriptor.hueGreen
          : farm.status == 'Harvested' ? BitmapDescriptor.hueOrange
          : BitmapDescriptor.hueRed;
      return Marker(
        markerId: MarkerId('farm_$i'),
        position: LatLng(farm.latitude!, farm.longitude!),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(title: farm.name, snippet: '${farm.acres} acres'),
        onTap: () {
          setState(() => _selectedFarmIndex = i);
          _mapController?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(farm.latitude!, farm.longitude!), 14));
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FBF5),
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)),
      );
    }

    final totalAcres = _farms.fold<double>(0, (s, f) => s + f.acres);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF5),
      body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.landscape_rounded, color: Colors.white, size: 24)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(AppStrings.get('my_farms', lang.code), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                    Text('${_farms.length} ${AppStrings.get('farms', lang.code).toLowerCase()} • ${totalAcres.toStringAsFixed(1)} ${AppStrings.get('acres', lang.code).toLowerCase()} total', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ])),
                  _buildAddFarmButton(),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Map
            if (_farms.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 200,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _getMapCenter(),
                        zoom: 12,
                      ),
                      onMapCreated: (c) => _mapController = c,
                      markers: _getMarkers(),
                      mapType: MapType.hybrid,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    ),
                  ),
                ),
              ),

            if (_farms.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.landscape_outlined, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(AppStrings.get('no_farms', lang.code), style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(AppStrings.get('add_farm', lang.code), style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                  ],
                ),
              ),

            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadData,
                color: AppTheme.primaryGreen,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: _farms.length,
                  itemBuilder: (context, index) => _buildFarmCard(_farms[index], index, lang),
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildAddFarmButton() {
    return GestureDetector(
      onTap: () => _showAddFarmDialog(),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppTheme.lightGreen.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3))),
        child: const Icon(Icons.add_rounded, color: AppTheme.primaryGreen, size: 24),
      ),
    );
  }

  Widget _buildFarmCard(models.FarmModel farm, int index, AppLanguage lang) {
    final isSelected = _selectedFarmIndex == index;
    final statusColor = farm.status == 'Active' ? AppTheme.primaryGreen : farm.status == 'Harvested' ? AppTheme.earthBrown : Colors.grey;
    final crops = _cropsByFarm[farm.id] ?? [];

    return GestureDetector(
      onTap: () {
        setState(() => _selectedFarmIndex = index);
        if (farm.latitude != null && farm.longitude != null) {
          _mapController?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(farm.latitude!, farm.longitude!), 14));
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppTheme.primaryGreen : Colors.grey[200]!, width: isSelected ? 2 : 1),
          boxShadow: [if (isSelected) BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.landscape_rounded, color: statusColor, size: 28)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(farm.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  if (farm.id != null) Text('ID: ${farm.id!.substring(0, 8)}...', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                ])),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(farm.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.black54),
                    onPressed: () async {
                      if (farm.id == null) return;
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EditFarmScreen(farm: farm)),
                      );
                      if (updated == true) _loadData();
                    },
                  ),
                ]),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _farmDetail(Icons.crop_square, '${farm.acres} ${AppStrings.get('acres', lang.code)}', AppStrings.get('size', lang.code)),
                _farmDetail(Icons.grass, crops.isNotEmpty ? crops.first.cropName : '—', AppStrings.get('crops', lang.code)),
                _farmDetail(Icons.water_drop, farm.irrigationType ?? '—', AppStrings.get('irrigation', lang.code)),
                _farmDetail(Icons.terrain, farm.soilType ?? '—', AppStrings.get('soil', lang.code)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _farmDetail(IconData icon, String value, String label) {
    return Expanded(child: Column(children: [
      Icon(icon, size: 18, color: Colors.grey[600]),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center),
      Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10), textAlign: TextAlign.center),
    ]));
  }

  void _showAddFarmDialog() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFarmScreen()),
    );
    _loadData(); // Refresh list on return
  }
}
