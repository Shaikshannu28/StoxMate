import 'package:flutter/material.dart';
import '../models/portfolio_model.dart';
import '../services/api_service.dart';

class PortfolioProvider with ChangeNotifier {
  PortfolioModel? _portfolio;
  bool _isLoading = false;
  String? _error;
  List<Investment> _watchlist = [];

  PortfolioModel? get portfolio => _portfolio;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Investment> get watchlist => _watchlist;

  // Initialize with sample portfolio data
  PortfolioProvider() {
    _loadSamplePortfolio();
  }

  void _loadSamplePortfolio() {
    // Create sample investments
    final sampleInvestments = [
      Investment(
        id: 'inv_001',
        name: 'HDFC Balanced Advantage Fund',
        type: 'equity',
        investedAmount: 50000.0,
        currentValue: 56750.0,
        returns: 6750.0,
        returnPercentage: 13.5,
        symbol: 'HDFCBAF',
        purchaseDate: DateTime.now().subtract(const Duration(days: 180)),
        quantity: 2250,
      ),
      Investment(
        id: 'inv_002',
        name: 'SBI Gold ETF',
        type: 'gold',
        investedAmount: 25000.0,
        currentValue: 27125.0,
        returns: 2125.0,
        returnPercentage: 8.5,
        symbol: 'SBIGOLD',
        purchaseDate: DateTime.now().subtract(const Duration(days: 120)),
        quantity: 500,
      ),
      Investment(
        id: 'inv_003',
        name: 'ICICI Prudential Bond Fund',
        type: 'bonds',
        investedAmount: 30000.0,
        currentValue: 31200.0,
        returns: 1200.0,
        returnPercentage: 4.0,
        symbol: 'ICICIBOND',
        purchaseDate: DateTime.now().subtract(const Duration(days: 90)),
        quantity: 3000,
      ),
      Investment(
        id: 'inv_004',
        name: 'Reliance Large Cap Fund',
        type: 'equity',
        investedAmount: 40000.0,
        currentValue: 44800.0,
        returns: 4800.0,
        returnPercentage: 12.0,
        symbol: 'RELLC',
        purchaseDate: DateTime.now().subtract(const Duration(days: 150)),
        quantity: 1600,
      ),
    ];

    // Create sample SIP plans
    final sampleSIPPlans = [
      SIPPlan(
        id: 'sip_001',
        name: 'Balanced Growth SIP',
        monthlyAmount: 5000.0,
        totalInvested: 45000.0,
        currentValue: 48375.0,
        startDate: DateTime.now().subtract(const Duration(days: 270)),
        isActive: true,
        frequency: 'monthly',
        assetAllocation: ['60% Equity', '30% Gold', '10% Bonds'],
      ),
      SIPPlan(
        id: 'sip_002',
        name: 'Conservative SIP',
        monthlyAmount: 3000.0,
        totalInvested: 18000.0,
        currentValue: 18720.0,
        startDate: DateTime.now().subtract(const Duration(days: 180)),
        isActive: true,
        frequency: 'monthly',
        assetAllocation: ['40% Equity', '30% Bonds', '30% Gold'],
      ),
    ];

    _portfolio = PortfolioModel(
      id: 'portfolio_001',
      userId: 'admin_001',
      totalInvested: 145000.0,
      currentValue: 159875.0,
      totalReturns: 1485.0,
      returnPercentage: 10.26,
      investments: sampleInvestments,
      sipPlans: sampleSIPPlans,
      lastUpdated: DateTime.now(),
    );

    _loadSampleWatchlist();
    notifyListeners();
  }

  void _loadSampleWatchlist() {
    _watchlist = [
      Investment(
        id: 'watch_001',
        name: 'Axis Bluechip Fund',
        type: 'equity',
        investedAmount: 0,
        currentValue: 0,
        returns: 0,
        returnPercentage: 15.2,
        symbol: 'AXISBCF',
        purchaseDate: DateTime.now(),
        quantity: 0,
      ),
      Investment(
        id: 'watch_002',
        name: 'Mirae Asset Gold ETF',
        type: 'gold',
        investedAmount: 0,
        currentValue: 0,
        returns: 0,
        returnPercentage: 9.8,
        symbol: 'MIRAEGOLD',
        purchaseDate: DateTime.now(),
        quantity: 0,
      ),
      Investment(
        id: 'watch_003',
        name: 'UTI Treasury Advantage Fund',
        type: 'bonds',
        investedAmount: 0,
        currentValue: 0,
        returns: 0,
        returnPercentage: 5.5,
        symbol: 'UTITAF',
        purchaseDate: DateTime.now(),
        quantity: 0,
      ),
    ];
  }

  Future<void> loadPortfolio(String userId) async {
    _setLoading(true);
    _error = null;

    try {
      final apiService = ApiService.instance;
      final portfolioData = await apiService.getPortfolio(userId);
      _portfolio = PortfolioModel.fromJson(portfolioData);
    } catch (e) {
      _error = e.toString();
      // Keep sample data for demo
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addInvestment(Investment investment) async {
    if (_portfolio == null) return;

    _setLoading(true);
    try {
      final updatedInvestments = List<Investment>.from(_portfolio!.investments);
      updatedInvestments.add(investment);
      
      // Recalculate totals
      final totalInvested = updatedInvestments.fold<double>(
        0, (sum, inv) => sum + inv.investedAmount);
      final currentValue = updatedInvestments.fold<double>(
        0, (sum, inv) => sum + inv.currentValue);
      final totalReturns = currentValue - totalInvested;
      final returnPercentage = totalInvested > 0 ? (totalReturns / totalInvested) * 100 : 0.0;

      _portfolio = PortfolioModel(
        id: _portfolio!.id,
        userId: _portfolio!.userId,
        totalInvested: totalInvested,
        currentValue: currentValue,
        totalReturns: totalReturns,
        returnPercentage: returnPercentage.toDouble(),
        investments: updatedInvestments,
        sipPlans: _portfolio!.sipPlans,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> startSIP(SIPPlan sipPlan) async {
    if (_portfolio == null) return;

    _setLoading(true);
    try {
      final updatedSIPPlans = List<SIPPlan>.from(_portfolio!.sipPlans);
      updatedSIPPlans.add(sipPlan);
      
      _portfolio = PortfolioModel(
        id: _portfolio!.id,
        userId: _portfolio!.userId,
        totalInvested: _portfolio!.totalInvested,
        currentValue: _portfolio!.currentValue,
        totalReturns: _portfolio!.totalReturns,
        returnPercentage: _portfolio!.returnPercentage,
        investments: _portfolio!.investments,
        sipPlans: updatedSIPPlans,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> stopSIP(String sipId) async {
    if (_portfolio == null) return;

    _setLoading(true);
    try {
      final updatedSIPPlans = _portfolio!.sipPlans.map((sip) {
        if (sip.id == sipId) {
          return SIPPlan(
            id: sip.id,
            name: sip.name,
            monthlyAmount: sip.monthlyAmount,
            totalInvested: sip.totalInvested,
            currentValue: sip.currentValue,
            startDate: sip.startDate,
            endDate: DateTime.now(),
            isActive: false,
            frequency: sip.frequency,
            assetAllocation: sip.assetAllocation,
          );
        }
        return sip;
      }).toList();
      
      _portfolio = PortfolioModel(
        id: _portfolio!.id,
        userId: _portfolio!.userId,
        totalInvested: _portfolio!.totalInvested,
        currentValue: _portfolio!.currentValue,
        totalReturns: _portfolio!.totalReturns,
        returnPercentage: _portfolio!.returnPercentage,
        investments: _portfolio!.investments,
        sipPlans: updatedSIPPlans,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void addToWatchlist(Investment investment) {
    if (!_watchlist.any((item) => item.id == investment.id)) {
      _watchlist.add(investment);
      notifyListeners();
    }
  }

  void removeFromWatchlist(String investmentId) {
    _watchlist.removeWhere((item) => item.id == investmentId);
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Helper methods
  double get totalInvested => _portfolio?.totalInvested ?? 0;
  double get currentValue => _portfolio?.currentValue ?? 0;
  double get totalReturns => _portfolio?.totalReturns ?? 0;
  double get returnPercentage => _portfolio?.returnPercentage ?? 0;
  bool get isProfit => totalReturns >= 0;
  
  List<Investment> get equityInvestments => 
      _portfolio?.investments.where((inv) => inv.type == 'equity').toList() ?? [];
  
  List<Investment> get goldInvestments => 
      _portfolio?.investments.where((inv) => inv.type == 'gold').toList() ?? [];
  
  List<Investment> get bondInvestments => 
      _portfolio?.investments.where((inv) => inv.type == 'bonds').toList() ?? [];
  
  List<SIPPlan> get activeSIPs => 
      _portfolio?.sipPlans.where((sip) => sip.isActive).toList() ?? [];

  Map<String, double> get assetAllocation {
    if (_portfolio == null) return {};
    
    double equityValue = equityInvestments.fold(0, (sum, inv) => sum + inv.currentValue);
    double goldValue = goldInvestments.fold(0, (sum, inv) => sum + inv.currentValue);
    double bondValue = bondInvestments.fold(0, (sum, inv) => sum + inv.currentValue);
    
    double total = equityValue + goldValue + bondValue;
    if (total == 0) return {};
    
    return {
      'Equity': (equityValue / total) * 100,
      'Gold': (goldValue / total) * 100,
      'Bonds': (bondValue / total) * 100,
    };
  }
} 