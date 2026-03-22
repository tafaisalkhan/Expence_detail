class ChildInfo {
  final String? id;
  final String userId;
  final String name;
  final String schoolName;
  final double annualFee;
  final DateTime? feePaymentDate;
  final String? grade;
  final String? notes;

  ChildInfo({
    this.id,
    required this.userId,
    required this.name,
    required this.schoolName,
    required this.annualFee,
    this.feePaymentDate,
    this.grade,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'schoolName': schoolName,
      'annualFee': annualFee,
      'feePaymentDate': feePaymentDate?.millisecondsSinceEpoch,
      'grade': grade,
      'notes': notes,
    };
  }

  factory ChildInfo.fromMap(Map<String, dynamic> map, String id) {
    return ChildInfo(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      schoolName: map['schoolName'] ?? '',
      annualFee: (map['annualFee'] ?? 0.0).toDouble(),
      feePaymentDate: map['feePaymentDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['feePaymentDate'])
          : null,
      grade: map['grade'],
      notes: map['notes'],
    );
  }

  ChildInfo copyWith({
    String? id,
    String? userId,
    String? name,
    String? schoolName,
    double? annualFee,
    DateTime? feePaymentDate,
    String? grade,
    String? notes,
  }) {
    return ChildInfo(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      schoolName: schoolName ?? this.schoolName,
      annualFee: annualFee ?? this.annualFee,
      feePaymentDate: feePaymentDate ?? this.feePaymentDate,
      grade: grade ?? this.grade,
      notes: notes ?? this.notes,
    );
  }
}
