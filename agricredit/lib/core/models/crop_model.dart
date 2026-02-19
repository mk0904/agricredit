class CropModel {
  final String? id;
  final String farmId;
  final String userId;
  final String cropName;
  final String? season;
  final DateTime? sowingDate;
  final DateTime? expectedHarvest;
  final DateTime? actualHarvest;
  final String? irrigationType;
  final double? estimatedYield;
  final double? actualYield;
  final bool isCurrent;

  CropModel({
    this.id,
    required this.farmId,
    required this.userId,
    required this.cropName,
    this.season,
    this.sowingDate,
    this.expectedHarvest,
    this.actualHarvest,
    this.irrigationType,
    this.estimatedYield,
    this.actualYield,
    this.isCurrent = true,
  });

  factory CropModel.fromMap(Map<String, dynamic> map) {
    return CropModel(
      id: map['id'],
      farmId: map['farm_id'] ?? '',
      userId: map['user_id'] ?? '',
      cropName: map['crop_name'] ?? '',
      season: map['season'],
      sowingDate: map['sowing_date'] != null ? DateTime.parse(map['sowing_date']) : null,
      expectedHarvest: map['expected_harvest'] != null ? DateTime.parse(map['expected_harvest']) : null,
      actualHarvest: map['actual_harvest'] != null ? DateTime.parse(map['actual_harvest']) : null,
      irrigationType: map['irrigation_type'],
      estimatedYield: map['estimated_yield']?.toDouble(),
      actualYield: map['actual_yield']?.toDouble(),
      isCurrent: map['is_current'] ?? true,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'farm_id': farmId,
      'user_id': userId,
      'crop_name': cropName,
      'season': season,
      'sowing_date': sowingDate?.toIso8601String().split('T').first,
      'expected_harvest': expectedHarvest?.toIso8601String().split('T').first,
      'irrigation_type': irrigationType,
      'estimated_yield': estimatedYield,
      'is_current': isCurrent,
    };
  }
}
