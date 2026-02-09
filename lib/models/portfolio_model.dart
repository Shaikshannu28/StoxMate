class PortfolioModel {
  final String id;
  final String userId;
  final double totalInvested;
  final double currentValue;
  final double totalReturns;
  final double returnPercentage;
  final List<Investment> investments;
  final List<SIPPlan> sipPlans;
  final DateTime lastUpdated;

  PortfolioModel({
    required this.id,
    required this.userId,
    required this.totalInvested,
    required this.currentValue,
    required this.totalReturns,
    required this.returnPercentage,
    required this.investments,
    required this.sipPlans,
    required this.lastUpdated,
  });

  factory PortfolioModel.fromJson(Map<String, dynamic> json) {
    return PortfolioModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      totalInvested: (json['totalInvested'] ?? 0).toDouble(),
      currentValue: (json['currentValue'] ?? 0).toDouble(),
      totalReturns: (json['totalReturns'] ?? 0).toDouble(),
      returnPercentage: (json['returnPercentage'] ?? 0).toDouble(),
      investments: (json['investments'] as List<dynamic>?)
          ?.map((e) => Investment.fromJson(e))
          .toList() ?? [],
      sipPlans: (json['sipPlans'] as List<dynamic>?)
          ?.map((e) => SIPPlan.fromJson(e))
          .toList() ?? [],
      lastUpdated: DateTime.parse(json['lastUpdated'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'totalInvested': totalInvested,
      'currentValue': currentValue,
      'totalReturns': totalReturns,
      'returnPercentage': returnPercentage,
      'investments': investments.map((e) => e.toJson()).toList(),
      'sipPlans': sipPlans.map((e) => e.toJson()).toList(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  bool get isProfit => totalReturns >= 0;
  String get performanceStatus {
    if (returnPercentage >= 15) return 'Excellent';
    if (returnPercentage >= 10) return 'Good';
    if (returnPercentage >= 5) return 'Average';
    if (returnPercentage >= 0) return 'Below Average';
    return 'Loss';
  }

  // Generate holdings for portfolio chart
  List<PortfolioHolding> get holdings {
    if (investments.isEmpty) return [];
    
    Map<String, double> assetTypeValues = {};
    
    for (var investment in investments) {
      assetTypeValues[investment.name] = (assetTypeValues[investment.name] ?? 0) + investment.currentValue;
    }
    
    return assetTypeValues.entries.map((entry) {
      double percentage = (entry.value / currentValue) * 100;
      return PortfolioHolding(
        instrumentName: entry.key,
        percentage: percentage,
        value: entry.value,
      );
    }).toList();
  }
}

class PortfolioHolding {
  final String instrumentName;
  final double percentage;
  final double value;

  PortfolioHolding({
    required this.instrumentName,
    required this.percentage,
    required this.value,
  });
}

class Investment {
  final String id;
  final String name;
  final String type; // 'equity', 'gold', 'bonds', 'crypto'
  final double investedAmount;
  final double currentValue;
  final double returns;
  final double returnPercentage;
  final String symbol;
  final DateTime purchaseDate;
  final int quantity;

  Investment({
    required this.id,
    required this.name,
    required this.type,
    required this.investedAmount,
    required this.currentValue,
    required this.returns,
    required this.returnPercentage,
    required this.symbol,
    required this.purchaseDate,
    required this.quantity,
  });

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      investedAmount: (json['investedAmount'] ?? 0).toDouble(),
      currentValue: (json['currentValue'] ?? 0).toDouble(),
      returns: (json['returns'] ?? 0).toDouble(),
      returnPercentage: (json['returnPercentage'] ?? 0).toDouble(),
      symbol: json['symbol'] ?? '',
      purchaseDate: DateTime.parse(json['purchaseDate'] ?? DateTime.now().toIso8601String()),
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'investedAmount': investedAmount,
      'currentValue': currentValue,
      'returns': returns,
      'returnPercentage': returnPercentage,
      'symbol': symbol,
      'purchaseDate': purchaseDate.toIso8601String(),
      'quantity': quantity,
    };
  }

  bool get isProfit => returns >= 0;
}

class SIPPlan {
  final String id;
  final String name;
  final double monthlyAmount;
  final double totalInvested;
  final double currentValue;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final String frequency; // 'monthly', 'weekly', 'daily'
  final List<String> assetAllocation; // ['60% Equity', '30% Gold', '10% Bonds']

  SIPPlan({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.totalInvested,
    required this.currentValue,
    required this.startDate,
    this.endDate,
    required this.isActive,
    required this.frequency,
    required this.assetAllocation,
  });

  factory SIPPlan.fromJson(Map<String, dynamic> json) {
    return SIPPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      monthlyAmount: (json['monthlyAmount'] ?? 0).toDouble(),
      totalInvested: (json['totalInvested'] ?? 0).toDouble(),
      currentValue: (json['currentValue'] ?? 0).toDouble(),
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      isActive: json['isActive'] ?? false,
      frequency: json['frequency'] ?? 'monthly',
      assetAllocation: List<String>.from(json['assetAllocation'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'monthlyAmount': monthlyAmount,
      'totalInvested': totalInvested,
      'currentValue': currentValue,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isActive': isActive,
      'frequency': frequency,
      'assetAllocation': assetAllocation,
    };
  }

  double get returns => currentValue - totalInvested;
  double get returnPercentage => totalInvested > 0 ? (returns / totalInvested) * 100 : 0;
  bool get isProfit => returns >= 0;
} 