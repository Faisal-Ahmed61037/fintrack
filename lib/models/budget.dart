class Budget {
  int? id;
  double monthlyLimit;
  int month; // 1-12
  int year;

  Budget({this.id, required this.monthlyLimit, required this.month, required this.year});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monthlyLimit': monthlyLimit,
      'month': month,
      'year': year,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      monthlyLimit: map['monthlyLimit'],
      month: map['month'],
      year: map['year'],
    );
  }
}