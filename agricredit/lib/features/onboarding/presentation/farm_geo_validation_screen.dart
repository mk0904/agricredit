import 'package:flutter/material.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/onboarding/presentation/crop_registration_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class FarmGeoValidationScreen extends StatefulWidget {
  const FarmGeoValidationScreen({super.key});

  @override
  State<FarmGeoValidationScreen> createState() => _FarmGeoValidationScreenState();
}

class _FarmGeoValidationScreenState extends State<FarmGeoValidationScreen> {
  String _selectedMethod = '';
  bool _isValidating = false;
  bool _isValidated = false;
  final LatLng _farmCenter = const LatLng(31.1048, 77.1734); // Shimla area

  void _validateFarm() async {
    setState(() => _isValidating = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isValidating = false;
      _isValidated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Location'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Google Map
            SizedBox(
              height: 260,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _farmCenter,
                  zoom: 14,
                ),
                mapType: MapType.hybrid,
                markers: {
                  Marker(
                    markerId: const MarkerId('farm_center'),
                    position: _farmCenter,
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                    infoWindow: const InfoWindow(title: 'Your Farm'),
                  ),
                },
                polygons: {
                  Polygon(
                    polygonId: const PolygonId('farm_boundary'),
                    points: [
                      LatLng(_farmCenter.latitude + 0.003, _farmCenter.longitude - 0.004),
                      LatLng(_farmCenter.latitude + 0.004, _farmCenter.longitude + 0.003),
                      LatLng(_farmCenter.latitude - 0.002, _farmCenter.longitude + 0.005),
                      LatLng(_farmCenter.latitude - 0.003, _farmCenter.longitude - 0.002),
                    ],
                    fillColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
                    strokeColor: AppTheme.primaryGreen,
                    strokeWidth: 3,
                  ),
                },
                myLocationEnabled: false,
                zoomControlsEnabled: false,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Confirm Your Farm Location",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Choose how to mark your farm boundary",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 20),

                  _buildOptionTile(
                    icon: Icons.file_download_rounded,
                    title: 'Auto-Import Land Records',
                    subtitle: 'Import boundary from government records',
                    value: 'auto_import',
                  ),
                  _buildOptionTile(
                    icon: Icons.draw_rounded,
                    title: 'Draw Farm Manually',
                    subtitle: 'Draw boundary on map above',
                    value: 'draw',
                  ),
                  _buildOptionTile(
                    icon: Icons.gps_fixed_rounded,
                    title: 'GPS Auto-Detect',
                    subtitle: 'Walk around your farm to mark boundary',
                    value: 'gps',
                  ),

                  if (_isValidated) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.lightGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Farm Validated Successfully', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                                Text('Area: 2.5 Acres • No overlaps detected', style: TextStyle(fontSize: 12, color: Colors.black54)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  if (_isValidating)
                    const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
                  else if (!_isValidated)
                    ElevatedButton.icon(
                      onPressed: _selectedMethod.isEmpty ? null : _validateFarm,
                      icon: const Icon(Icons.verified_rounded),
                      label: const Text("Validate Location"),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CropRegistrationScreen()),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text("Continue to Crop Registration"),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    final isSelected = _selectedMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? AppTheme.lightGreen.withValues(alpha: 0.1) : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isSelected ? AppTheme.primaryGreen : Colors.grey[400]!).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: isSelected ? AppTheme.primaryGreen : Colors.grey[600], size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.primaryGreen : Colors.black87)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen),
          ],
        ),
      ),
    );
  }
}
