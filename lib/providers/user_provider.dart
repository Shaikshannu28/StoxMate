import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  // Initialize user provider
  UserProvider();

  void _loadSampleUser() {
    // Load sample admin user with premium data
    _user = UserModel(
      id: 'admin_001',
      name: 'Rajesh Kumar',
      email: 'admin@stoxmate.com',
      phone: '+91 98765 43210',
      city: 'Mumbai',
      age: 32,
      riskProfile: 'Moderate',
      monthlyIncome: 150000.0,
      monthlyExpenses: 85000.0,
      linkedBrokers: ['Zerodha', 'Upstox'],
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      isVerified: true,
    );
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      // For demo purposes, accept admin credentials
      if (email.toLowerCase() == 'admin' && password == 'admin') {
        _loadSampleUser();
        
        // Save login state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', email);
      } else {
        _error = 'Invalid credentials';
      }

      // In real app, call API service
      final apiService = ApiService.instance;
      final userData = await apiService.login(email, password);
      _user = UserModel.fromJson(userData);
      
      // Save login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', email);
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _user = null;
    _error = null;
    
    // Clear login state
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');
    
    notifyListeners();
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    _setLoading(true);
    _error = null;

    try {
      // In real app, call API service
      final apiService = ApiService.instance;
      final userData = await apiService.updateProfile(updatedUser.toJson());
      _user = UserModel.fromJson(userData);
    } catch (e) {
      _error = e.toString();
      // For demo, just update locally
      _user = updatedUser;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> linkBroker(String brokerName) async {
    if (_user == null) return;

    _setLoading(true);
    try {
      final updatedBrokers = List<String>.from(_user!.linkedBrokers);
      if (!updatedBrokers.contains(brokerName)) {
        updatedBrokers.add(brokerName);
        _user = _user!.copyWith(linkedBrokers: updatedBrokers);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> unlinkBroker(String brokerName) async {
    if (_user == null) return;

    _setLoading(true);
    try {
      final updatedBrokers = List<String>.from(_user!.linkedBrokers);
      updatedBrokers.remove(brokerName);
      _user = _user!.copyWith(linkedBrokers: updatedBrokers);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Helper methods for business logic
  bool get hasBrokerLinked => _user?.linkedBrokers.isNotEmpty ?? false;
  
  double get savingsCapacity => _user?.savingsCapacity ?? 0;
  
  String get riskProfile => _user?.riskProfile ?? 'Moderate';
  
  List<String> get linkedBrokers => _user?.linkedBrokers ?? [];

  // Sample broker options
  List<Map<String, String>> get availableBrokers => [
    {
      'name': 'Zerodha',
      'description': 'India\'s largest retail stockbroker',
      'logo': 'assets/images/zerodha_logo.png',
    },
    {
      'name': 'Upstox',
      'description': 'Modern trading platform',
      'logo': 'assets/images/upstox_logo.png',
    },
    {
      'name': 'Angel One',
      'description': 'Smart investment platform',
      'logo': 'assets/images/angel_logo.png',
    },
    {
      'name': 'ICICI Direct',
      'description': 'Bank-backed trading platform',
      'logo': 'assets/images/icici_logo.png',
    },
  ];
} 