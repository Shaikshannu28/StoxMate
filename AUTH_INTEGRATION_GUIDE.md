# StoxMate Authentication Integration Guide

This guide explains how to integrate the StoxMate Flutter app authentication system with your Flask backend.

## Overview

The authentication system has been designed with easy backend integration in mind. It includes:

- **Login Screen** with demo credentials banner
- **Signup Screen** with comprehensive form validation
- **API Service** with structured request/response handling
- **Demo Mode** for testing without backend
- **JWT Token Management** with automatic storage and refresh

## Demo Credentials

For testing purposes, the app includes demo credentials:
- **Username**: `admin`
- **Password**: `admin`

These credentials bypass the backend and use the existing demo user in the UserProvider.

## Backend Integration Steps

### 1. Update API Configuration

Edit `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Update with your Flask server URL
  static const String baseUrl = 'https://your-domain.com/api'; // Production
  // static const String baseUrl = 'http://localhost:5000/api'; // Local development
  
  // Set to false when connecting to real backend
  static const bool isDemoMode = false;
}
```

### 2. Expected API Endpoints

Your Flask backend should implement these endpoints:

#### Authentication Endpoints

**POST /api/auth/login**
```json
// Request
{
  "email": "user@example.com",
  "password": "password123"
}

// Response (Success)
{
  "success": true,
  "message": "Login successful",
  "user": {
    "id": "user_123",
    "name": "John Doe",
    "email": "user@example.com",
    "phone": "+1234567890",
    "city": "New York",
    "age": 30,
    "riskProfile": "Moderate",
    "monthlyIncome": 5000.0,
    "monthlyExpenses": 3000.0,
    "linkedBrokers": ["Broker1"],
    "createdAt": "2024-01-01T00:00:00Z",
    "isVerified": true
  },
  "access_token": "jwt_token_here",
  "refresh_token": "refresh_token_here",
  "expires_in": 86400
}

// Response (Error)
{
  "success": false,
  "message": "Invalid credentials",
  "status_code": 401
}
```

**POST /api/auth/register**
```json
// Request
{
  "name": "John Doe",
  "email": "user@example.com",
  "phone": "+1234567890",
  "password": "password123",
  "subscribe_newsletter": true
}

// Response (Success)
{
  "success": true,
  "message": "Registration successful",
  "user": { /* same as login response */ },
  "access_token": "jwt_token_here",
  "requires_verification": true
}
```

**POST /api/auth/refresh**
```json
// Request
{
  "refresh_token": "refresh_token_here"
}

// Response
{
  "success": true,
  "access_token": "new_jwt_token",
  "expires_in": 86400
}
```

**POST /api/auth/logout**
```json
// Request Headers
Authorization: Bearer jwt_token_here

// Response
{
  "success": true,
  "message": "Logged out successfully"
}
```

#### OAuth Endpoints

**POST /api/auth/google**
```json
// Request
{
  "id_token": "google_id_token",
  "access_token": "google_access_token"
}

// Response - same format as login
```

### 3. Authentication Headers

Protected endpoints should expect:
```
Authorization: Bearer jwt_token_here
Content-Type: application/json
```

### 4. Error Response Format

All endpoints should return errors in this format:
```json
{
  "success": false,
  "message": "Error description",
  "status_code": 400,
  "errors": {
    "field_name": ["Error message"]
  }
}
```

## Frontend Implementation Details

### Login Screen Features

- **Demo credentials banner** prominently displayed
- **Form validation** with email/username and password
- **Remember me** functionality
- **Forgot password** dialog
- **Google Sign-In** placeholder
- **Backend integration** ready (commented code provided)

### Signup Screen Features

- **Comprehensive form** with validation
- **Password strength** requirements
- **Terms & conditions** acceptance
- **Newsletter subscription** option
- **Email verification** support
- **Success dialog** with redirect to login

### API Service Features

- **Singleton pattern** for consistent usage
- **JWT token management** with automatic storage
- **Request/response** error handling
- **Demo mode** for testing
- **Token refresh** logic
- **Comprehensive CRUD** operations

## Enabling Backend Integration

To connect to your Flask backend:

1. **Update API Config**:
   ```dart
   static const bool isDemoMode = false;
   static const String baseUrl = 'https://your-domain.com/api';
   ```

2. **Uncomment API calls** in login_screen.dart:
   ```dart
   // Uncomment this block in _handleLogin method
   final apiService = ApiService.instance;
   final response = await apiService.login(
     _emailController.text,
     _passwordController.text,
   );
   
   if (response['success'] == true) {
     await userProvider.login(_emailController.text, _passwordController.text);
     _showSuccessMessage('Login successful!');
   }
   ```

3. **Update UserProvider** to handle backend responses:
   ```dart
   // In user_provider.dart login method
   final apiService = ApiService();
   final userData = await apiService.login(email, password);
   _user = UserModel.fromJson(userData['user']);
   ```

## Testing

### Demo Mode Testing
- Use credentials: `admin` / `admin`
- All API calls return demo data
- No backend required

### Backend Testing
- Set `isDemoMode = false`
- Update `baseUrl` to your server
- Implement required endpoints
- Test with real credentials

## Security Considerations

1. **HTTPS Only**: Use HTTPS in production
2. **JWT Security**: Implement proper JWT validation
3. **Token Expiry**: Handle token refresh automatically
4. **Input Validation**: Validate all inputs on backend
5. **Rate Limiting**: Implement login attempt limits
6. **Password Security**: Use proper hashing (bcrypt, scrypt)

## Additional Features

The system supports:
- **Social Authentication** (Google, Apple)
- **Password Reset** flow
- **Email Verification**
- **Profile Updates**
- **Multi-device Sessions**

## Troubleshooting

### Common Issues

1. **CORS Errors**: Configure Flask-CORS properly
2. **Token Issues**: Check JWT secret and expiry
3. **Network Errors**: Verify API URLs and connectivity
4. **Validation Errors**: Ensure consistent field names

### Debug Mode

Enable debug logging in ApiService:
```dart
// Add logging to _makeRequest method
print('Request: $method $endpoint');
print('Body: $body');
print('Response: ${response.body}');
```

## Support

For integration support or questions, refer to:
- API Service implementation: `lib/services/api_service.dart`
- Configuration file: `lib/config/api_config.dart`
- User models: `lib/models/user_model.dart`
- Provider logic: `lib/providers/user_provider.dart` 