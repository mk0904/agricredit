class FarmModel {
  final String? id;
  final String userId;
  final String name;
  final double acres;
  final double? latitude;
  final double? longitude;
  final String? irrigationType;
  final String? soilType;
  final String status;
  final DateTime? createdAt;

  FarmModel({
    this.id,
    required this.userId,
    required this.name,
    required this.acres,
    this.latitude,
    this.longitude,
    this.irrigationType,
    this.soilType,
    this.status = 'Active',
    this.createdAt,
  });

  factory FarmModel.fromMap(Map<String, dynamic> map) {
    return FarmModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      name: map['name'] ?? '',
      acres: (map['acres'] ?? 0).toDouble(),
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      irrigationType: map['irrigation_type'],
      soilType: map['soil_type'],
      status: map['status'] ?? 'Active',
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'name': name,
      'acres': acres,
      'latitude': latitude,
      'longitude': longitude,
      'irrigation_type': irrigationType,
      'soil_type': soilType,
      'status': status,
    };
  }
}
