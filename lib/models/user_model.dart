class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final int age;
  final String riskProfile;
  final double monthlyIncome;
  final double monthlyExpenses;
  final List<String> linkedBrokers;
  final DateTime createdAt;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.age,
    required this.riskProfile,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.linkedBrokers,
    required this.createdAt,
    required this.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      age: json['age'] ?? 0,
      riskProfile: json['riskProfile'] ?? 'Moderate',
      monthlyIncome: (json['monthlyIncome'] ?? 0).toDouble(),
      monthlyExpenses: (json['monthlyExpenses'] ?? 0).toDouble(),
      linkedBrokers: List<String>.from(json['linkedBrokers'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'age': age,
      'riskProfile': riskProfile,
      'monthlyIncome': monthlyIncome,
      'monthlyExpenses': monthlyExpenses,
      'linkedBrokers': linkedBrokers,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    int? age,
    String? riskProfile,
    double? monthlyIncome,
    double? monthlyExpenses,
    List<String>? linkedBrokers,
    DateTime? createdAt,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      age: age ?? this.age,
      riskProfile: riskProfile ?? this.riskProfile,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      linkedBrokers: linkedBrokers ?? this.linkedBrokers,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  double get savingsCapacity => monthlyIncome - monthlyExpenses;
  double get expenseRatio => monthlyIncome > 0 ? monthlyExpenses / monthlyIncome : 0;
  
  String get riskLevel {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return 'Low Risk';
      case 'moderate':
        return 'Medium Risk';
      case 'aggressive':
        return 'High Risk';
      default:
        return 'Medium Risk';
    }
  }
} 