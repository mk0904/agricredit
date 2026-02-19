class LoanModel {
  final String? id;
  final String userId;
  final double amount;
  final int tenureMonths;
  final double interestRate;
  final double? emi;
  final String status;
  final DateTime? appliedAt;

  LoanModel({
    this.id,
    required this.userId,
    required this.amount,
    required this.tenureMonths,
    this.interestRate = 9.5,
    this.emi,
    this.status = 'Under Review',
    this.appliedAt,
  });

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      tenureMonths: map['tenure_months'] ?? 12,
      interestRate: (map['interest_rate'] ?? 9.5).toDouble(),
      emi: map['emi']?.toDouble(),
      status: map['status'] ?? 'Under Review',
      appliedAt: map['applied_at'] != null ? DateTime.parse(map['applied_at']) : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    final calculatedEmi = (amount * (1 + interestRate / 100)) / tenureMonths;
    return {
      'user_id': userId,
      'amount': amount,
      'tenure_months': tenureMonths,
      'interest_rate': interestRate,
      'emi': calculatedEmi,
      'status': status,
    };
  }
}
