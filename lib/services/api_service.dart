import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static ApiService? _instance;
  String? _authToken;
  
  ApiService._internal();
  
  static ApiService get instance {
    _instance ??= ApiService._internal();
    return _instance!;
  }
  
  // Initialize service and load stored auth token
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }
  
  // Store authentication token
  Future<void> _storeAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('token_expiry', 
        DateTime.now().add(const Duration(hours: 24)).toIso8601String());
  }
  
  // Clear authentication token
  Future<void> _clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('token_expiry');
  }
  
  // Get headers with or without authentication
  Map<String, String> _getHeaders({bool includeAuth = false}) {
    if (includeAuth && _authToken != null) {
      return ApiConfig.getAuthHeaders(_authToken!);
    }
    return ApiConfig.defaultHeaders;
  }
  
  // Generic HTTP request method with error handling
  Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = false,
    bool isDemo = false,
  }) async {
    try {
      if (ApiConfig.isDemoMode || isDemo) {
        // Return demo data instead of making actual request
        return _getDemoData(endpoint, body);
      }
      
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final headers = _getHeaders(includeAuth: requireAuth);
      
      http.Response response;
      
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers)
              .timeout(ApiConfig.requestTimeout);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(ApiConfig.requestTimeout);
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(ApiConfig.requestTimeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers)
              .timeout(ApiConfig.requestTimeout);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }
      
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }
  
  // Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw ApiException(
        message: data['message'] ?? 'Request failed',
        statusCode: response.statusCode,
        data: data,
      );
    }
  }
  
  // Handle errors
  Exception _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else if (error.toString().contains('TimeoutException')) {
      return ApiException(
        message: 'Request timeout. Please check your internet connection.',
        statusCode: 408,
      );
    } else {
      return ApiException(
        message: 'Network error: ${error.toString()}',
        statusCode: 0,
      );
    }
  }
  
  // Get demo data for testing
  Map<String, dynamic> _getDemoData(String endpoint, Map<String, dynamic>? body) {
    // Return appropriate demo data based on endpoint
    if (endpoint.contains('/auth/login')) {
      return {
        'success': true,
        'message': 'Login successful',
        'user': {
          'id': 'admin_001',
          'name': 'Rajesh Kumar',
          'email': body?['email'] ?? 'admin@stoxmate.com',
          'phone': '+91 98765 43210',
          'city': 'Mumbai',
          'age': 32,
          'riskProfile': 'Moderate',
          'monthlyIncome': 150000.0,
          'monthlyExpenses': 85000.0,
          'linkedBrokers': ['Zerodha', 'Upstox'],
          'createdAt': DateTime.now().subtract(const Duration(days: 365)).toIso8601String(),
          'isVerified': true,
        },
        'access_token': 'demo_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
        'refresh_token': 'demo_refresh_token',
        'expires_in': 86400,
      };
    } else if (endpoint.contains('/auth/register')) {
      return {
        'success': true,
        'message': 'Registration successful',
        'user': {
          'id': 'user_${DateTime.now().millisecondsSinceEpoch}',
          'name': body?['name'] ?? 'New User',
          'email': body?['email'] ?? 'user@example.com',
          'phone': body?['phone'] ?? '',
          'city': '',
          'age': 0,
          'riskProfile': 'Moderate',
          'monthlyIncome': 0.0,
          'monthlyExpenses': 0.0,
          'linkedBrokers': [],
          'createdAt': DateTime.now().toIso8601String(),
          'isVerified': false,
        },
        'access_token': 'demo_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
        'requires_verification': true,
      };
    }
    
    return {'success': true, 'data': {}};
  }

  // Authentication methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await _makeRequest(
      'POST',
      ApiConfig.loginEndpoint,
      body: {
        'email': email,
        'password': password,
      },
      isDemo: email.toLowerCase() == ApiConfig.demoUsername && 
              password == ApiConfig.demoPassword,
    );
    
    // Store auth token if provided
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final result = await _makeRequest(
      'POST',
      ApiConfig.registerEndpoint,
      body: userData,
      isDemo: true, // Always demo for now
    );
    
    // Store auth token if provided
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }

  Future<Map<String, dynamic>> googleAuth() async {
    final result = await _makeRequest(
      'POST',
      ApiConfig.googleAuthEndpoint,
      isDemo: true, // Always demo for now
    );
    
    // Store auth token if provided
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }

  Future<Map<String, dynamic>> refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refresh_token');
    
    if (refreshToken == null) {
      throw ApiException(message: 'No refresh token available', statusCode: 401);
    }
    
    final result = await _makeRequest(
      'POST',
      ApiConfig.refreshTokenEndpoint,
      body: {'refresh_token': refreshToken},
      isDemo: ApiConfig.isDemoMode,
    );
    
    // Store new auth token if provided
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }

  Future<void> logout() async {
    try {
      if (_authToken != null) {
        await _makeRequest(
          'POST',
          ApiConfig.logoutEndpoint,
          requireAuth: true,
          isDemo: ApiConfig.isDemoMode,
        );
      }
    } catch (e) {
      // Ignore logout errors, just clear local data
    } finally {
      await _clearAuthToken();
    }
  }
  
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    return await _makeRequest(
      'POST',
      ApiConfig.forgotPasswordEndpoint,
      body: {'email': email},
      isDemo: ApiConfig.isDemoMode,
    );
  }
  
  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    return await _makeRequest(
      'POST',
      ApiConfig.resetPasswordEndpoint,
      body: {
        'token': token,
        'password': newPassword,
      },
      isDemo: ApiConfig.isDemoMode,
    );
  }
  
  Future<Map<String, dynamic>> verifyEmail(String token) async {
    return await _makeRequest(
      'POST',
      ApiConfig.verifyEmailEndpoint,
      body: {'token': token},
      isDemo: ApiConfig.isDemoMode,
    );
  }

  // User profile methods
  Future<Map<String, dynamic>> getProfile(String userId) async {
    return await _makeRequest(
      'GET',
      '${ApiConfig.userProfileEndpoint}/$userId',
      requireAuth: true,
      isDemo: true,
    );
  }
  
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> userData) async {
    return await _makeRequest(
      'PUT',
      ApiConfig.updateProfileEndpoint,
      body: userData,
      requireAuth: true,
      isDemo: true,
    );
  }
  
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    return await _makeRequest(
      'PUT',
      ApiConfig.changePasswordEndpoint,
      body: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
      requireAuth: true,
    );
  }

  // Portfolio methods
  Future<Map<String, dynamic>> getPortfolio(String userId) async {
    return await _makeRequest(
      'GET',
      '${ApiConfig.portfolioEndpoint}/$userId',
      requireAuth: true,
      isDemo: true,
    );
  }
  
  Future<Map<String, dynamic>> addInvestment(Map<String, dynamic> investmentData) async {
    return await _makeRequest(
      'POST',
      ApiConfig.investmentsEndpoint,
      body: investmentData,
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> updateInvestment(String investmentId, Map<String, dynamic> data) async {
    return await _makeRequest(
      'PUT',
      '${ApiConfig.investmentsEndpoint}/$investmentId',
      body: data,
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> deleteInvestment(String investmentId) async {
    return await _makeRequest(
      'DELETE',
      '${ApiConfig.investmentsEndpoint}/$investmentId',
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> createSIP(Map<String, dynamic> sipData) async {
    return await _makeRequest(
      'POST',
      ApiConfig.sipPlansEndpoint,
      body: sipData,
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> updateSIP(String sipId, Map<String, dynamic> data) async {
    return await _makeRequest(
      'PUT',
      '${ApiConfig.sipPlansEndpoint}/$sipId',
      body: data,
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> deleteSIP(String sipId) async {
    return await _makeRequest(
      'DELETE',
      '${ApiConfig.sipPlansEndpoint}/$sipId',
      requireAuth: true,
    );
  }

  // Market data methods
  Future<Map<String, dynamic>> getMarketData() async {
    return await _makeRequest(
      'GET',
      ApiConfig.marketDataEndpoint,
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> getStockPrices(List<String> symbols) async {
    return await _makeRequest(
      'GET',
      '${ApiConfig.stockPricesEndpoint}?symbols=${symbols.join(',')}',
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> getMutualFunds({String? category}) async {
    String endpoint = ApiConfig.mutualFundsEndpoint;
    if (category != null) {
      endpoint += '?category=$category';
    }
    
    return await _makeRequest(
      'GET',
      endpoint,
      requireAuth: true,
    );
  }

  // Chat/AI methods
  Future<Map<String, dynamic>> sendChatMessage(String message) async {
    return await _makeRequest(
      'POST',
      ApiConfig.chatEndpoint,
      body: {'message': message},
      requireAuth: true,
    );
  }
  
  Future<Map<String, dynamic>> getRecommendations(Map<String, dynamic> userProfile) async {
    return await _makeRequest(
      'POST',
      ApiConfig.recommendationsEndpoint,
      body: userProfile,
      requireAuth: true,
    );
  }

  // OAuth methods (overloaded for different use cases)
  Future<Map<String, dynamic>> googleAuthWithTokens(String idToken, String accessToken) async {
    final result = await _makeRequest(
      'POST',
      ApiConfig.googleAuthEndpoint,
      body: {
        'id_token': idToken,
        'access_token': accessToken,
      },
      isDemo: ApiConfig.isDemoMode,
    );
    
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }
  
  Future<Map<String, dynamic>> appleAuth(String authorizationCode, String identityToken) async {
    final result = await _makeRequest(
      'POST',
      ApiConfig.appleAuthEndpoint,
      body: {
        'authorization_code': authorizationCode,
        'identity_token': identityToken,
      },
    );
    
    if (result['access_token'] != null) {
      await _storeAuthToken(result['access_token']);
    }
    
    return result;
  }

  // Utility methods
  bool get isAuthenticated => _authToken != null;
  
  String? get authToken => _authToken;
  
  Future<bool> isTokenValid() async {
    final prefs = await SharedPreferences.getInstance();
    final expiryString = prefs.getString('token_expiry');
    
    if (expiryString == null) return false;
    
    final expiry = DateTime.parse(expiryString);
    return DateTime.now().isBefore(expiry);
  }
}

// Custom exception class for API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? data;
  
  ApiException({
    required this.message,
    required this.statusCode,
    this.data,
  });
  
  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode)';
  }
} 