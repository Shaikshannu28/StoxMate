import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/api_service.dart';

class ChatProvider with ChangeNotifier {
  List<ChatMessage> _messages = [];
  final bool _isLoading = false;
  bool _isTyping = false;
  String? _error;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  String? get error => _error;

  ChatProvider() {
    _initializeChat();
  }

  void _initializeChat() {
    _messages = [
      ChatMessage(
        id: 'welcome_001',
        message: "Hi! I'm Artha-AI, your personal wealth management assistant. 🤖✨\n\nI can help you with:\n• Investment recommendations\n• Expense optimization\n• Financial education\n• Portfolio analysis\n\nHow can I assist you today?",
        isUser: false,
        timestamp: DateTime.now(),
        type: MessageType.text,
      ),
    ];
    notifyListeners();
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      message: message,
      isUser: true,
      timestamp: DateTime.now(),
      type: MessageType.text,
    );

    _messages.add(userMessage);
    notifyListeners();

    // Show typing indicator
    _isTyping = true;
    notifyListeners();

    // Simulate AI response delay
    await Future.delayed(const Duration(seconds: 2));

    // Generate AI response based on user input
    final aiResponse = _generateAIResponse(message);
    
    _messages.add(aiResponse);
    _isTyping = false;
    notifyListeners();
  }

  ChatMessage _generateAIResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    String response;
    MessageType type = MessageType.text;
    Map<String, dynamic>? actionData;

    if (lowerMessage.contains('invest') || lowerMessage.contains('investment')) {
      response = "Great! I see you're interested in investing. 📈\n\nBased on your profile:\n• Monthly Income: ₹1,50,000\n• Monthly Expenses: ₹85,000\n• Available for investment: ₹65,000\n\nI recommend starting with a balanced portfolio:\n• 60% Equity funds (₹39,000/month)\n• 30% Gold ETF (₹19,500/month)\n• 10% Bonds (₹6,500/month)\n\nExpected return: 12-15% annually\n\nWould you like me to set up a SIP for you?";
      type = MessageType.recommendation;
      actionData = {
        'action': 'invest',
        'amount': 65000,
        'allocation': {'equity': 60, 'gold': 30, 'bonds': 10}
      };
    } else if (lowerMessage.contains('expense') || lowerMessage.contains('spending')) {
      response = "Let me analyze your expenses! 💰\n\nCurrent monthly breakdown:\n• Housing: ₹35,000 (41%)\n• Food & Dining: ₹15,000 (18%)\n• Transportation: ₹8,000 (9%)\n• Shopping: ₹12,000 (14%)\n• Entertainment: ₹7,000 (8%)\n• Others: ₹8,000 (10%)\n\n💡 Optimization suggestions:\n• Reduce shopping by 20% = Save ₹2,400/month\n• Use public transport 2 days/week = Save ₹1,200/month\n\nTotal potential savings: ₹3,600/month!";
      type = MessageType.expense;
    } else if (lowerMessage.contains('sip') || lowerMessage.contains('systematic')) {
      response = "SIP is a fantastic way to build wealth! 🎯\n\nHere's why SIPs work:\n• Rupee cost averaging\n• Disciplined investing\n• Power of compounding\n\nBased on your savings capacity of ₹65,000/month, I recommend:\n\n🌟 Premium SIP Plan:\n• Amount: ₹10,000/month\n• Duration: 5+ years\n• Expected corpus: ₹8.5 lakhs (at 12% return)\n\nWould you like to start a SIP today?";
      type = MessageType.investment;
      actionData = {
        'action': 'start_sip',
        'amount': 10000,
        'duration': 60
      };
    } else if (lowerMessage.contains('portfolio') || lowerMessage.contains('performance')) {
      response = "Your portfolio is performing excellently! 🎉\n\nCurrent status:\n• Total invested: ₹1,45,000\n• Current value: ₹1,59,875\n• Returns: ₹14,875 (10.26%)\n• Performance: Good 👍\n\nTop performers:\n• HDFC Balanced Fund: +13.5%\n• Reliance Large Cap: +12.0%\n• SBI Gold ETF: +8.5%\n\nRecommendation: Consider adding more equity exposure for higher returns!";
      type = MessageType.recommendation;
    } else if (lowerMessage.contains('risk') || lowerMessage.contains('profile')) {
      response = "Your risk profile is 'Moderate' 📊\n\nThis means:\n• Balanced approach to risk and returns\n• Mix of equity and debt investments\n• Medium volatility tolerance\n\nRecommended allocation:\n• Equity: 60-70%\n• Debt/Bonds: 20-25%\n• Gold: 10-15%\n\nWant to reassess your risk profile?";
      type = MessageType.education;
    } else if (lowerMessage.contains('broker') || lowerMessage.contains('zerodha') || lowerMessage.contains('upstox')) {
      response = "You have linked accounts with Zerodha and Upstox! ✅\n\nBroker benefits:\n• Zerodha: Low brokerage, great research\n• Upstox: Modern UI, quick execution\n\nFor new investments, I recommend using Zerodha for mutual funds (zero brokerage) and Upstox for equity trading.\n\nNeed help with any broker-specific features?";
      type = MessageType.action;
    } else if (lowerMessage.contains('goal') || lowerMessage.contains('target')) {
      response = "Let's plan your financial goals! 🎯\n\nCommon investment goals:\n• Emergency fund: 6 months expenses (₹5,10,000)\n• House down payment: ₹20-30 lakhs\n• Child education: ₹15-25 lakhs\n• Retirement: ₹2-3 crores\n\nWith your current savings rate, you can achieve:\n• Emergency fund: 8 months\n• House down payment: 3-4 years\n• Retirement corpus: 15-20 years\n\nWhich goal would you like to prioritize?";
      type = MessageType.recommendation;
    } else if (lowerMessage.contains('mutual fund') || lowerMessage.contains('fund')) {
      response = "Mutual funds are perfect for beginners! 📚\n\nTypes of funds:\n• Large cap: Stable, lower risk\n• Mid cap: Higher growth potential\n• Small cap: High risk, high returns\n• Hybrid: Mix of equity and debt\n\nTop recommendations for you:\n• HDFC Balanced Advantage (Currently owned ✅)\n• Axis Bluechip Fund\n• Mirae Asset Large Cap\n\nWant detailed analysis of any fund?";
      type = MessageType.education;
    } else if (lowerMessage.contains('gold') || lowerMessage.contains('commodity')) {
      response = "Gold is a great portfolio diversifier! ✨\n\nWhy invest in gold:\n• Hedge against inflation\n• Portfolio diversification\n• Safe haven asset\n\nBest ways to invest:\n• Gold ETFs (recommended)\n• Digital gold\n• Gold mutual funds\n\nCurrent allocation: 17% (ideal: 10-15%)\nConsider rebalancing to equity for better returns!";
      type = MessageType.education;
    } else if (lowerMessage.contains('hello') || lowerMessage.contains('hi')) {
      response = "Hello! Great to see you again! 👋\n\nQuick updates:\n• Your portfolio is up +10.26% 📈\n• SIP due date: 5th of next month\n• New investment opportunity: Axis Bluechip Fund\n\nWhat would you like to explore today?";
      type = MessageType.text;
    } else {
      response = "I understand you're asking about financial planning! 🤔\n\nI can help you with:\n• Investment strategies and recommendations\n• Expense tracking and optimization\n• SIP planning and management\n• Portfolio analysis and rebalancing\n• Financial goal planning\n• Market insights and education\n\nCould you be more specific about what you'd like to know? For example:\n• 'How should I invest ₹10,000?'\n• 'Analyze my expenses'\n• 'Show my portfolio performance'";
      type = MessageType.text;
    }

    return ChatMessage(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      message: response,
      isUser: false,
      timestamp: DateTime.now(),
      type: type,
      actionData: actionData,
    );
  }

  Future<void> handleActionButton(String action, Map<String, dynamic>? data) async {
    switch (action) {
      case 'invest':
        _addMessage("I'd like to proceed with the investment recommendation!", true);
        await Future.delayed(const Duration(seconds: 1));
        _addMessage("Perfect! I'm redirecting you to the investment flow. You'll be able to review and confirm your investment plan.\n\n✅ Portfolio allocation set\n✅ SIP amount configured\n✅ Broker accounts ready\n\nLet's make your money work harder for you! 🚀", false);
        break;
      case 'start_sip':
        _addMessage("Yes, I want to start this SIP plan!", true);
        await Future.delayed(const Duration(seconds: 1));
        _addMessage("Excellent choice! Starting a SIP is one of the best investment decisions.\n\nNext steps:\n1. Choose your preferred broker\n2. Select investment date (1st or 15th)\n3. Set up auto-debit\n4. Review and confirm\n\nYour future self will thank you! 💪", false);
        break;
      case 'expense_optimization':
        _addMessage("Show me how to optimize my expenses", true);
        await Future.delayed(const Duration(seconds: 1));
        _addMessage("Here's your personalized expense optimization plan! 💡\n\n📱 Smart Shopping:\n• Use price comparison apps\n• Buy during sales (save 15-20%)\n\n🚗 Transportation:\n• WFH 2 days = ₹1,200 savings\n• Use public transport\n\n🍽️ Food:\n• Cook at home 3 more days/week\n• Bulk meal prep on weekends\n\nTotal monthly savings potential: ₹4,500! 💰", false);
        break;
    }
  }

  void _addMessage(String message, bool isUser) {
    final chatMessage = ChatMessage(
      id: '${isUser ? 'user' : 'ai'}_${DateTime.now().millisecondsSinceEpoch}',
      message: message,
      isUser: isUser,
      timestamp: DateTime.now(),
      type: MessageType.text,
    );
    
    _messages.add(chatMessage);
    notifyListeners();
  }

  void clearMessages() {
    _messages.clear();
    _initializeChat();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> sendActionResponse(String action) async {
    await handleActionButton(action, null);
  }

  // Get quick suggestions based on current context
  List<String> get quickSuggestions => [
    "How should I invest ₹10,000?",
    "Analyze my portfolio performance",
    "Show expense breakdown",
    "Recommend a SIP plan",
    "What's my risk profile?",
    "Best mutual funds for me",
  ];

  // Sample investment recommendations
  List<InvestmentRecommendation> get sampleRecommendations => [
    InvestmentRecommendation(
      id: 'rec_001',
      title: 'Balanced Growth Plan',
      description: 'Perfect mix of growth and stability for moderate risk investors',
      recommendedAmount: 10000,
      assetAllocation: {'equity': 60, 'gold': 25, 'bonds': 15},
      expectedReturn: 12.5,
      riskLevel: 'Moderate',
      reasons: [
        'Matches your risk profile',
        'Diversified across asset classes',
        'Historical returns of 12-15%',
        'Suitable for 3+ year investment'
      ],
      createdAt: DateTime.now(),
    ),
    InvestmentRecommendation(
      id: 'rec_002',
      title: 'Aggressive Growth Plan',
      description: 'High growth potential for long-term wealth creation',
      recommendedAmount: 15000,
      assetAllocation: {'equity': 80, 'gold': 10, 'bonds': 10},
      expectedReturn: 15.0,
      riskLevel: 'High',
      reasons: [
        'Young age advantage',
        'High earning capacity',
        'Long investment horizon',
        'Potential for superior returns'
      ],
      createdAt: DateTime.now(),
    ),
  ];
}