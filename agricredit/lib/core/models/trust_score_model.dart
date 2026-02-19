class TrustScoreModel {
  final String? id;
  final String userId;
  final int totalScore;
  final int yieldStability;
  final int cropHealth;
  final int weatherResilience;
  final int financialBehavior;
  final int repaymentHistory;
  final String riskCategory;

  TrustScoreModel({
    this.id,
    required this.userId,
    this.totalScore = 500,
    this.yieldStability = 150,
    this.cropHealth = 100,
    this.weatherResilience = 100,
    this.financialBehavior = 100,
    this.repaymentHistory = 50,
    this.riskCategory = 'Medium',
  });

  factory TrustScoreModel.fromMap(Map<String, dynamic> map) {
    return TrustScoreModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      totalScore: map['total_score'] ?? 500,
      yieldStability: map['yield_stability'] ?? 150,
      cropHealth: map['crop_health'] ?? 100,
      weatherResilience: map['weather_resilience'] ?? 100,
      financialBehavior: map['financial_behavior'] ?? 100,
      repaymentHistory: map['repayment_history'] ?? 50,
      riskCategory: map['risk_category'] ?? 'Medium',
    );
  }

  int get maxScore => 1000;
  String get ratingLabel {
    if (totalScore >= 700) return 'Excellent';
    if (totalScore >= 400) return 'Good';
    return 'Needs Improvement';
  }
}
