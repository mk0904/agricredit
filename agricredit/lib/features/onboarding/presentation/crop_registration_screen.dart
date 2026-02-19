import 'package:flutter/material.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/home/presentation/main_shell.dart';

class CropRegistrationScreen extends StatefulWidget {
  const CropRegistrationScreen({super.key});

  @override
  State<CropRegistrationScreen> createState() => _CropRegistrationScreenState();
}

class _CropRegistrationScreenState extends State<CropRegistrationScreen> {
  String? _selectedCrop;
  String? _irrigationType;
  DateTime? _sowingDate;
  DateTime? _expectedHarvest;
  final _yieldController = TextEditingController();

  final List<String> _crops = [
    'Wheat', 'Rice', 'Maize', 'Cotton', 'Sugarcane',
    'Soybean', 'Mustard', 'Potato', 'Tomato', 'Onion',
  ];

  Future<void> _pickDate(bool isSowing) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      setState(() {
        if (isSowing) {
          _sowingDate = date;
        } else {
          _expectedHarvest = date;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Registration'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Register Your Current Crop",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              "This creates your first Crop Cycle Record",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 24),

            // Crop Dropdown
            DropdownButtonFormField<String>(
              value: _selectedCrop,
              decoration: InputDecoration(
                labelText: 'Current Crop',
                prefixIcon: const Icon(Icons.grass),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: _crops.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _selectedCrop = v),
            ),
            const SizedBox(height: 16),

            // Sowing Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today, color: AppTheme.primaryGreen),
              title: Text(_sowingDate != null
                  ? 'Sowing Date: ${_sowingDate!.day}/${_sowingDate!.month}/${_sowingDate!.year}'
                  : 'Select Sowing Date'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () => _pickDate(true),
            ),
            const SizedBox(height: 16),

            // Expected Harvest
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event, color: AppTheme.earthBrown),
              title: Text(_expectedHarvest != null
                  ? 'Expected Harvest: ${_expectedHarvest!.day}/${_expectedHarvest!.month}/${_expectedHarvest!.year}'
                  : 'Select Expected Harvest Date'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () => _pickDate(false),
            ),
            const SizedBox(height: 16),

            // Irrigation Type
            DropdownButtonFormField<String>(
              value: _irrigationType,
              decoration: InputDecoration(
                labelText: 'Irrigation Type',
                prefixIcon: const Icon(Icons.water_drop),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: const [
                DropdownMenuItem(value: 'Rainfed', child: Text('Rainfed')),
                DropdownMenuItem(value: 'Canal', child: Text('Canal')),
                DropdownMenuItem(value: 'Borewell', child: Text('Borewell')),
                DropdownMenuItem(value: 'Drip', child: Text('Drip Irrigation')),
              ],
              onChanged: (v) => setState(() => _irrigationType = v),
            ),
            const SizedBox(height: 16),

            // Estimated Yield
            TextField(
              controller: _yieldController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Estimated Yield (Quintals)',
                prefixIcon: const Icon(Icons.scale),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: () {
                // Navigate to Main Dashboard
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainShell()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.check_circle),
              label: const Text("Register Crop & Go to Dashboard"),
            ),
          ],
        ),
      ),
    );
  }
}
