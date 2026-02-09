class ApiConfig {
  // Base URL for the Flask backend
  // Backend developers should update this with their server URL
  static const String baseUrl = 'http://localhost:5000/api'; // Local development
  // static const String baseUrl = 'https://your-domain.com/api'; // Production
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String verifyEmailEndpoint = '/auth/verify-email';
  
  // User endpoints
  static const String userProfileEndpoint = '/user/profile';
  static const String updateProfileEndpoint = '/user/profile';
  static const String changePasswordEndpoint = '/user/change-password';
  
  // Portfolio endpoints
  static const String portfolioEndpoint = '/portfolio';
  static const String investmentsEndpoint = '/portfolio/investments';
  static const String sipPlansEndpoint = '/portfolio/sip-plans';
  
  // Market data endpoints
  static const String marketDataEndpoint = '/market/data';
  static const String stockPricesEndpoint = '/market/stocks';
  static const String mutualFundsEndpoint = '/market/mutual-funds';
  
  // Chat/AI endpoints
  static const String chatEndpoint = '/chat/message';
  static const String recommendationsEndpoint = '/ai/recommendations';
  
  // OAuth endpoints
  static const String googleAuthEndpoint = '/auth/google';
  static const String appleAuthEndpoint = '/auth/apple';
  
  // Request headers
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Get headers with authentication token
  static Map<String, String> getAuthHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
  
  // Request timeout duration
  static const Duration requestTimeout = Duration(seconds: 30);
  
  // Demo mode flag - set to false when connecting to real backend
  static const bool isDemoMode = true;
  
  // Demo credentials
  static const String demoUsername = 'admin';
  static const String demoPassword = 'admin';
} 