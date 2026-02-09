class ChatMessage {
  final String id;
  final String message;
  final bool isUser;
  final DateTime timestamp;
  final MessageType type;
  final Map<String, dynamic>? actionData;

  ChatMessage({
    required this.id,
    required this.message,
    required this.isUser,
    required this.timestamp,
    this.type = MessageType.text,
    this.actionData,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      message: json['message'] ?? '',
      isUser: json['isUser'] ?? false,
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => MessageType.text,
      ),
      actionData: json['actionData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString().split('.').last,
      'actionData': actionData,
    };
  }
}

enum MessageType {
  text,
  recommendation,
  investment,
  expense,
  education,
  action,
}

class ChatSession {
  final String id;
  final String userId;
  final List<ChatMessage> messages;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final bool isActive;

  ChatSession({
    required this.id,
    required this.userId,
    required this.messages,
    required this.createdAt,
    required this.lastMessageAt,
    this.isActive = true,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      messages: (json['messages'] as List<dynamic>?)
          ?.map((e) => ChatMessage.fromJson(e))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastMessageAt: DateTime.parse(json['lastMessageAt'] ?? DateTime.now().toIso8601String()),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'messages': messages.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'isActive': isActive,
    };
  }
}

class InvestmentRecommendation {
  final String id;
  final String title;
  final String description;
  final double recommendedAmount;
  final Map<String, double> assetAllocation; // {'equity': 60, 'gold': 30, 'bonds': 10}
  final double expectedReturn;
  final String riskLevel;
  final List<String> reasons;
  final DateTime createdAt;

  InvestmentRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.recommendedAmount,
    required this.assetAllocation,
    required this.expectedReturn,
    required this.riskLevel,
    required this.reasons,
    required this.createdAt,
  });

  factory InvestmentRecommendation.fromJson(Map<String, dynamic> json) {
    return InvestmentRecommendation(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      recommendedAmount: (json['recommendedAmount'] ?? 0).toDouble(),
      assetAllocation: Map<String, double>.from(json['assetAllocation'] ?? {}),
      expectedReturn: (json['expectedReturn'] ?? 0).toDouble(),
      riskLevel: json['riskLevel'] ?? 'Medium',
      reasons: List<String>.from(json['reasons'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'recommendedAmount': recommendedAmount,
      'assetAllocation': assetAllocation,
      'expectedReturn': expectedReturn,
      'riskLevel': riskLevel,
      'reasons': reasons,
      'createdAt': createdAt.toIso8601String(),
    };
  }
} 