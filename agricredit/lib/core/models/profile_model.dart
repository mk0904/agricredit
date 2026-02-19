class ProfileModel {
  final String id;
  final String name;
  final String? phone;
  final String? dob;
  final String? address;
  final String? district;
  final String? state;
  final String? village;
  final double landholdingAcres;
  final String? irrigationType;
  final int yearsFarming;
  final String? aadhaarHash;
  final String? kisanId;
  final bool kycVerified;
  final String? photoUrl;

  ProfileModel({
    required this.id,
    required this.name,
    this.phone,
    this.dob,
    this.address,
    this.district,
    this.state,
    this.village,
    this.landholdingAcres = 0,
    this.irrigationType,
    this.yearsFarming = 0,
    this.aadhaarHash,
    this.kisanId,
    this.kycVerified = false,
    this.photoUrl,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'],
      dob: map['dob'],
      address: map['address'],
      district: map['district'],
      state: map['state'],
      village: map['village'],
      landholdingAcres: (map['landholding_acres'] ?? 0).toDouble(),
      irrigationType: map['irrigation_type'],
      yearsFarming: map['years_farming'] ?? 0,
      aadhaarHash: map['aadhaar_hash'],
      kisanId: map['kisan_id'],
      kycVerified: map['kyc_verified'] ?? false,
      photoUrl: map['photo_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'dob': dob,
      'address': address,
      'district': district,
      'state': state,
      'village': village,
      'landholding_acres': landholdingAcres,
      'irrigation_type': irrigationType,
      'years_farming': yearsFarming,
      'aadhaar_hash': aadhaarHash,
      'kisan_id': kisanId,
      'kyc_verified': kycVerified,
      'photo_url': photoUrl,
    };
  }

  ProfileModel copyWith({
    String? name,
    String? phone,
    String? dob,
    String? address,
    String? district,
    String? state,
    String? village,
    double? landholdingAcres,
    String? irrigationType,
    int? yearsFarming,
    String? aadhaarHash,
    String? kisanId,
    bool? kycVerified,
    String? photoUrl,
  }) {
    return ProfileModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      address: address ?? this.address,
      district: district ?? this.district,
      state: state ?? this.state,
      village: village ?? this.village,
      landholdingAcres: landholdingAcres ?? this.landholdingAcres,
      irrigationType: irrigationType ?? this.irrigationType,
      yearsFarming: yearsFarming ?? this.yearsFarming,
      aadhaarHash: aadhaarHash ?? this.aadhaarHash,
      kisanId: kisanId ?? this.kisanId,
      kycVerified: kycVerified ?? this.kycVerified,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
