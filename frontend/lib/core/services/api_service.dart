// frontend/lib/core/services/api_service.dart

import 'package:universal_io/io.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_strings.dart';
import 'session_service.dart';

class ApiService extends GetxService {
  // API Base URL Configuration
  // For Android Emulator: use 10.0.2.2 (maps to host machine's localhost)
  // For Physical Device: replace with your computer's local IP (find with: ipconfig on Windows, ifconfig on Mac/Linux)
  // For iOS Simulator: use localhost
  // For Web: use localhost
  static String baseUrl =
      kIsWeb
          ? 'http://127.0.0.1:8000'
          : (kDebugMode
              ? (Platform.isAndroid
                  ? 'http://192.168.100.3:8000' // Physical Device (Local IP)
                  : 'http://localhost:8000') // iOS Simulator
              : 'https://your-production-url.com'); // Production

  late SessionService _sessionService;

  @override
  void onInit() {
    super.onInit();
    _sessionService = Get.find<SessionService>();
  }

  Future<bool> checkConnectivity() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getStoredToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<String?> _getStoredToken() async {
    // Try to get from memory first
    if (_currentToken != null) return _currentToken;

    // Fallback to session service
    _currentToken = await _sessionService.getAccessToken();
    return _currentToken;
  }

  String? _currentToken;

  Future<String?> _getToken() async {
    return _getStoredToken();
  }

  Future<void> _setToken(String? token) async {
    _currentToken = token;
  }

  dynamic _handleResponse(http.Response response) {
    debugPrint('ApiService._handleResponse: Status ${response.statusCode}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty ? json.decode(response.body) : {};
    } else {
      String errorMessage = AppStrings.somethingWentWrong;
      try {
        final errorData = json.decode(response.body);
        debugPrint('ApiService._handleResponse: Error data: $errorData');

        if (errorData['detail'] != null) {
          errorMessage = errorData['detail'].toString();
        } else if (errorData['message'] != null) {
          errorMessage = errorData['message'].toString();
        }
      } catch (e) {
        errorMessage = 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
        debugPrint('ApiService._handleResponse: Failed to parse error: $e');
      }

      debugPrint('ApiService._handleResponse: Error message: $errorMessage');

      if (response.statusCode == 401) {
        _currentToken = null;
        _sessionService.clearSession();
        Get.offAllNamed('/user-type-selection');
      }
      throw ApiException(errorMessage, response.statusCode);
    }
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      String url = '$baseUrl$endpoint';
      if (queryParams != null && queryParams.isNotEmpty) {
        final query = queryParams.entries
            .map((e) => '${e.key}=${e.value}')
            .join('&');
        url += '?$query';
      }
      print('ApiService: GET Request to $url'); // Added debug log
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
      print('ApiService: GET Error - $e'); // Added debug log
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.networkError, 0);
    }
  }

  Future<dynamic> post(String endpoint, {dynamic data}) async {
    try {
      debugPrint('ApiService.post: POST to $baseUrl$endpoint');
      if (data != null) {
        debugPrint('ApiService.post: Request data keys: ${(data as Map).keys}');
      }

      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: data != null ? json.encode(data) : null,
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('ApiService.post: Response status: ${response.statusCode}');

      return _handleResponse(response);
    } on SocketException {
      debugPrint('ApiService.post: SocketException - No internet connection');
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
      debugPrint('ApiService.post: Exception - $e');
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.networkError, 0);
    }
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: data != null ? json.encode(data) : null,
          )
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.networkError, 0);
    }
  }

  Future<dynamic> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(Uri.parse('$baseUrl$endpoint'), headers: headers)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.networkError, 0);
    }
  }

  Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    XFile file, {
    Map<String, String>? fields,
  }) async {
    try {
      final headers = await _getHeaders();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint'),
      );
      if (headers.containsKey('Authorization')) {
        request.headers['Authorization'] = headers['Authorization']!;
      }

      // Use bytes for web compatibility
      final bytes = await file.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );

      if (fields != null) {
        request.fields.addAll(fields);
      }
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.networkError, 0);
    }
  }

  // Authentication endpoints
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? userType,
  }) async {
    try {
      final endpoint =
          userType != null ? '/api/auth/login/$userType' : '/api/auth/login';

      debugPrint('ApiService.login: Attempting login for $email to $endpoint');

      final response = await post(
        endpoint,
        data: {'email': email, 'password': password},
      );

      debugPrint('ApiService.login: Login successful for $email');
      debugPrint('ApiService.login: Response keys: ${response.keys}');

      return response;
    } catch (e) {
      debugPrint('ApiService.login: Login failed for $email - Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final userType = userData['user_type'];
      final endpoint =
          userType != null
              ? '/api/auth/register/$userType'
              : '/api/auth/register';
      final response = await post(endpoint, data: userData);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async =>
      await post('/api/auth/refresh', data: {'refresh_token': refreshToken});
  Future<Map<String, dynamic>> getCurrentUser() async =>
      await get('/api/auth/me');
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async =>
      await put('/api/auth/me', data: data);
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => await post(
    '/api/auth/change-password',
    data: {'current_password': currentPassword, 'new_password': newPassword},
  );

  // Password recovery endpoints
  Future<Map<String, dynamic>> sendOTP(String email) async =>
      await post('/api/auth/send-otp', data: {'email': email});
  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async =>
      await post('/api/auth/verify-otp', data: {'email': email, 'otp': otp});
  Future<Map<String, dynamic>> forgotPassword(String email) async =>
      await post('/api/auth/forgot-password', data: {'email': email});
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async => await post(
    '/api/auth/reset-password',
    data: {'email': email, 'otp': otp, 'new_password': newPassword},
  );

  // Comprehensive authentication testing method
  Future<Map<String, dynamic>> testCompleteAuthFlow() async {
    final results = <String, dynamic>{};

    debugPrint('🔐 Starting comprehensive authentication flow test...');

    try {
      // Test 1: Patient Registration and Login
      results['patient_test'] = await _testPatientRegistrationAndLogin();

      // Test 2: Doctor Registration and Login
      results['doctor_test'] = await _testDoctorRegistrationAndLogin();

      // Test 3: OTP Flow
      results['otp_test'] = await _testOTPFlow();

      // Test 4: Password Recovery
      results['password_recovery_test'] = await _testPasswordRecoveryFlow();

      // Test 5: Admin Login (if admin exists)
      results['admin_test'] = await _testAdminLogin();

      results['overall_success'] = _calculateOverallSuccess(results);
      results['test_timestamp'] = DateTime.now().toIso8601String();
    } catch (e) {
      results['error'] = e.toString();
      results['overall_success'] = false;
    }

    return results;
  }

  Future<Map<String, dynamic>> _testPatientRegistrationAndLogin() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final patientData = {
        'email': 'test.patient.$timestamp@example.com',
        'password': 'TestPassword123!',
        'full_name': 'Test Patient',
        'phone': '+1234567890',
        'role': 'patient',
        'date_of_birth': '1990-01-01',
        'gender': 'male',
        'emergency_contact': '+1234567891',
      };

      // Register patient
      final registerResponse = await register(patientData);

      // Login patient
      final loginResponse = await login(
        patientData['email'] as String,
        patientData['password'] as String,
      );

      // Test authenticated request
      if (loginResponse['access_token'] != null) {
        final oldToken = _currentToken;
        _currentToken = loginResponse['access_token'];

        final userResponse = await getCurrentUser();

        _currentToken = oldToken; // Restore

        return {
          'success': true,
          'registration': registerResponse,
          'login': loginResponse,
          'user_profile': userResponse,
        };
      }

      return {
        'success': false,
        'error': 'No access token received',
        'registration': registerResponse,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testDoctorRegistrationAndLogin() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final doctorData = {
        'email': 'test.doctor.$timestamp@example.com',
        'password': 'TestPassword123!',
        'full_name': 'Dr. Test Doctor',
        'phone': '+1234567892',
        'role': 'doctor',
        'specialization': 'Cardiology',
        'license_number': 'DOC$timestamp',
        'years_experience': 5,
        'education': 'MD from Medical University',
      };

      // Register doctor
      final registerResponse = await register(doctorData);

      // Login doctor
      final loginResponse = await login(
        doctorData['email'] as String,
        doctorData['password'] as String,
      );

      // Test doctor-specific endpoints
      if (loginResponse['access_token'] != null) {
        final oldToken = _currentToken;
        _currentToken = loginResponse['access_token'];

        final userResponse = await getCurrentUser();

        // Test doctor documents endpoint
        Map<String, dynamic> documentsResponse;
        try {
          documentsResponse = {'documents': await getDoctorDocuments()};
        } catch (e) {
          documentsResponse = {'error': e.toString()};
        }

        _currentToken = oldToken; // Restore

        return {
          'success': true,
          'registration': registerResponse,
          'login': loginResponse,
          'user_profile': userResponse,
          'documents_access': documentsResponse,
        };
      }

      return {
        'success': false,
        'error': 'No access token received',
        'registration': registerResponse,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testOTPFlow() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final testEmail = 'test.otp.$timestamp@example.com';

      // Send OTP
      final sendOtpResponse = await sendOTP(testEmail);

      // Try common test OTPs
      final testOtps = ['123456', '000000', '111111'];

      for (final otp in testOtps) {
        try {
          final verifyResponse = await verifyOTP(testEmail, otp);
          return {
            'success': true,
            'send_otp': sendOtpResponse,
            'verify_otp': verifyResponse,
            'working_otp': otp,
          };
        } catch (e) {
          // Continue to next OTP
        }
      }

      return {
        'success': false,
        'send_otp': sendOtpResponse,
        'error': 'No test OTP worked - check email or configure test OTP',
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testPasswordRecoveryFlow() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final testEmail = 'test.recovery.$timestamp@example.com';

      // Register test user first
      final userData = {
        'email': testEmail,
        'password': 'OriginalPassword123!',
        'full_name': 'Test Recovery User',
        'phone': '+1234567893',
        'role': 'patient',
      };

      await register(userData);

      // Request password reset
      final forgotResponse = await forgotPassword(testEmail);

      // Try to reset with test OTPs
      final testOtps = ['123456', '000000', '111111'];
      final newPassword = 'NewPassword123!';

      for (final otp in testOtps) {
        try {
          final resetResponse = await resetPassword(
            email: testEmail,
            otp: otp,
            newPassword: newPassword,
          );

          // Test login with new password
          final newLoginResponse = await login(testEmail, newPassword);

          return {
            'success': true,
            'forgot_password': forgotResponse,
            'reset_password': resetResponse,
            'new_login': newLoginResponse,
            'working_otp': otp,
          };
        } catch (e) {
          // Continue to next OTP
        }
      }

      return {
        'success': false,
        'forgot_password': forgotResponse,
        'error': 'No test OTP worked for password reset',
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testAdminLogin() async {
    try {
      final adminCredentials = [
        {'email': 'admin@heartcare.com', 'password': 'admin123'},
        {'email': 'admin@localhost', 'password': 'admin'},
        {'email': 'admin@test.com', 'password': 'password'},
      ];

      for (final creds in adminCredentials) {
        try {
          final loginResponse = await login(
            creds['email']!,
            creds['password']!,
          );

          if (loginResponse['access_token'] != null &&
              loginResponse['user']?['role'] == 'admin') {
            final oldToken = _currentToken;
            _currentToken = loginResponse['access_token'];

            final userResponse = await getCurrentUser();

            // Test admin endpoints
            Map<String, dynamic> pendingDoctorsResponse;
            try {
              pendingDoctorsResponse = {
                'pending_doctors': await getPendingDoctorVerifications(),
              };
            } catch (e) {
              pendingDoctorsResponse = {'error': e.toString()};
            }

            _currentToken = oldToken; // Restore

            return {
              'success': true,
              'login': loginResponse,
              'user_profile': userResponse,
              'admin_access': pendingDoctorsResponse,
              'admin_email': creds['email'],
            };
          }
        } catch (e) {
          // Try next credentials
        }
      }

      return {
        'success': false,
        'error': 'No admin credentials worked - admin may need to be created',
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  bool _calculateOverallSuccess(Map<String, dynamic> results) {
    final tests = [
      'patient_test',
      'doctor_test',
      'otp_test',
      'password_recovery_test',
      'admin_test',
    ];
    int successCount = 0;

    for (final test in tests) {
      if (results[test]?['success'] == true) {
        successCount++;
      }
    }

    return successCount >= 3; // At least 3 out of 5 tests should pass
  }

  // Enhanced authentication methods for comprehensive flow testing
  Future<Map<String, dynamic>> testAuthFlow() async {
    Map<String, dynamic> testResults = {
      'patient_flow': await _testPatientFlow(),
      'doctor_flow': await _testDoctorFlow(),
      'admin_flow': await _testAdminFlow(),
      'otp_flow': await _testOTPFlow(),
      'password_recovery': await _testPasswordRecovery(),
    };

    return testResults;
  }

  Future<Map<String, dynamic>> _testPatientFlow() async {
    try {
      // Test patient registration
      final patientData = {
        'email':
            'test.patient.${DateTime.now().millisecondsSinceEpoch}@example.com',
        'password': 'TestPassword123!',
        'full_name': 'Test Patient',
        'phone': '+1234567890',
        'role': 'patient',
        'date_of_birth': '1990-01-01',
        'gender': 'male',
        'emergency_contact': '+1234567891',
      };

      final registerResponse = await register(patientData);

      // Test patient login
      final loginResponse = await login(
        patientData['email']!,
        patientData['password']!,
      );

      // Test token validation
      if (loginResponse['access_token'] != null) {
        final oldToken = await _getToken();
        await _setToken(loginResponse['access_token']);
        final userResponse = await getCurrentUser();
        await _setToken(oldToken); // Restore original token

        return {
          'success': true,
          'registration': registerResponse,
          'login': loginResponse,
          'user_data': userResponse,
        };
      }

      return {'success': false, 'error': 'No access token received'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testDoctorFlow() async {
    try {
      // Test doctor registration
      final doctorData = {
        'email':
            'test.doctor.${DateTime.now().millisecondsSinceEpoch}@example.com',
        'password': 'TestPassword123!',
        'full_name': 'Dr. Test Doctor',
        'phone': '+1234567892',
        'role': 'doctor',
        'specialization': 'Cardiology',
        'license_number': 'DOC${DateTime.now().millisecondsSinceEpoch}',
        'years_experience': 5,
        'education': 'MD from Medical University',
      };

      final registerResponse = await register(doctorData);

      // Test doctor login
      final loginResponse = await login(
        doctorData['email']! as String,
        doctorData['password']! as String,
      );

      // Test doctor-specific endpoints
      if (loginResponse['access_token'] != null) {
        final oldToken = await _getToken();
        await _setToken(loginResponse['access_token']);

        final userResponse = await getCurrentUser();
        final documentsResponse = await getDoctorDocuments();

        await _setToken(oldToken);

        return {
          'success': true,
          'registration': registerResponse,
          'login': loginResponse,
          'user_data': userResponse,
          'documents': documentsResponse,
        };
      }

      return {'success': false, 'error': 'No access token received'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testAdminFlow() async {
    try {
      // Test admin login (assume admin exists)
      final adminCredentials = [
        {'email': 'admin@heartcare.com', 'password': 'admin123'},
        {'email': 'admin@localhost', 'password': 'admin'},
      ];

      for (final creds in adminCredentials) {
        try {
          final loginResponse = await login(
            creds['email']!,
            creds['password']!,
          );

          if (loginResponse['access_token'] != null &&
              loginResponse['user']?['role'] == 'admin') {
            final oldToken = await _getToken();
            await _setToken(loginResponse['access_token']);

            final userResponse = await getCurrentUser();
            final pendingDoctorsResponse =
                await getPendingDoctorVerifications();

            await _setToken(oldToken);

            return {
              'success': true,
              'login': loginResponse,
              'user_data': userResponse,
              'pending_doctors': pendingDoctorsResponse,
              'admin_email': creds['email'],
            };
          }
        } catch (e) {
          // Try next credentials
          continue;
        }
      }

      return {'success': false, 'error': 'No admin credentials worked'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _testPasswordRecovery() async {
    try {
      final testEmail =
          'test.recovery.${DateTime.now().millisecondsSinceEpoch}@example.com';

      // First register a test user
      final userData = {
        'email': testEmail,
        'password': 'OriginalPassword123!',
        'full_name': 'Test Recovery User',
        'phone': '+1234567893',
        'role': 'patient',
      };

      await register(userData);

      // Request password reset
      final forgotResponse = await forgotPassword(testEmail);

      // Try to reset with test OTPs
      final testOtps = ['123456', '000000', '111111'];
      final newPassword = 'NewPassword123!';

      for (final otp in testOtps) {
        try {
          final resetResponse = await resetPassword(
            email: testEmail,
            otp: otp,
            newPassword: newPassword,
          );

          if (resetResponse['success'] == true) {
            // Test login with new password
            final loginResponse = await login(testEmail, newPassword);

            return {
              'success': true,
              'forgot_password': forgotResponse,
              'reset_password': resetResponse,
              'new_login': loginResponse,
              'working_otp': otp,
            };
          }
        } catch (e) {
          continue;
        }
      }

      return {
        'success': false,
        'forgot_password': forgotResponse,
        'error': 'No test OTP worked for password reset',
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Google OAuth endpoints
  Future<Map<String, dynamic>> registerWithGoogle(
    Map<String, dynamic> data,
  ) async => await post('/api/auth/google/register', data: data);

  Future<Map<String, dynamic>> signInWithGoogle(
    Map<String, dynamic> data,
  ) async => await post('/api/auth/google/signin', data: data);

  Future<Map<String, dynamic>> linkGoogleAccount(
    Map<String, dynamic> data,
  ) async => await post('/api/auth/google/link', data: data);

  Future<Map<String, dynamic>> unlinkGoogleAccount() async =>
      await post('/api/auth/google/unlink');

  // ECG endpoints
  Future<Map<String, dynamic>> uploadEcg(
    XFile file, {
    String? symptoms,
    String? patientNotes,
    String priorityLevel = 'normal',
  }) async {
    final fields = <String, String>{'priority_level': priorityLevel};
    if (symptoms != null) fields['symptoms'] = symptoms;
    if (patientNotes != null) fields['patient_notes'] = patientNotes;
    return await uploadFile('/api/ecg/upload', file, fields: fields);
  }

  Future<Map<String, dynamic>> analyzeEcg(int recordId) async =>
      await post('/api/ecg/analyze/$recordId');
  Future<Map<String, dynamic>> getEcgRecord(int recordId) async =>
      await get('/api/ecg/records/$recordId');
  Future<Map<String, dynamic>> getEcgRecords({
    int skip = 0,
    int limit = 20,
    String? statusFilter,
    int? patientId,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    if (statusFilter != null) params['status_filter'] = statusFilter;
    if (patientId != null) params['patient_id'] = patientId.toString();
    return await get('/api/ecg/records', queryParams: params);
  }

  Future<Map<String, dynamic>> generateEcgReport(
    int recordId, {
    bool includeAiAnalysis = true,
    bool includeDoctorReview = true,
    bool includeRecommendations = true,
    Map<String, dynamic>? overrides,
    bool enhanced = false,
  }) async => await post(
    '/api/ecg/records/$recordId/generate-report',
    data: {
      'include_ai_analysis': includeAiAnalysis,
      'include_doctor_review': includeDoctorReview,
      'include_recommendations': includeRecommendations,
      'format': 'pdf',
      'enhanced': enhanced,
      if (overrides != null) ...overrides,
    },
  );

  Future<http.Response> downloadEcgReportRaw(int recordId) async {
    final headers = await _getHeaders();
    final url = Uri.parse('$baseUrl/api/ecg/reports/$recordId/download');
    final response = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 200) return response;
    _handleResponse(response); // will throw
    return response; // unreachable but for type completeness
  }

  Future<Map<String, dynamic>> getPatientDashboardStats() async =>
      await get('/api/patient/dashboard/stats');

  // Admin endpoints
  Future<Map<String, dynamic>> getAdminDashboardStats() async =>
      await get('/api/admin/dashboard/stats');
  Future<dynamic> getPendingDoctors() async =>
      await get('/api/admin/doctors/pending');
  Future<dynamic> approveDoctor(int doctorId) async =>
      await put('/api/admin/doctors/$doctorId/approve');
  Future<dynamic> rejectDoctor(int doctorId) async =>
      await put('/api/admin/doctors/$doctorId/reject');

  Future<dynamic> getAllUsers({
    int skip = 0,
    int limit = 100,
    String? userType,
    String? search,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };

    if (userType != null) params['user_type'] = userType;
    if (search != null) params['search'] = search;

    return await get('/api/admin/users', queryParams: params);
  }

  Future<dynamic> deactivateUser(int userId) async {
    return await put('/api/admin/users/$userId/deactivate');
  }

  Future<dynamic> activateUser(int userId) async {
    return await put('/api/admin/users/$userId/activate');
  }

  Future<dynamic> deleteUser(int userId) async {
    return await delete('/api/admin/users/$userId');
  }

  // Doctor document endpoints
  Future<dynamic> uploadDoctorDocument({
    required File file,
    required String documentType,
    bool isPrimary = false,
  }) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('$baseUrl/api/doctor/documents/upload');

    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(headers);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    request.fields['document_type'] = documentType;
    request.fields['is_primary'] = isPrimary.toString();

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      final errorBody = jsonDecode(responseBody);
      throw ApiException(
        errorBody['detail'] ?? 'Upload failed',
        response.statusCode,
      );
    }
  }

  Future<List<dynamic>> getDoctorDocuments() async {
    final response = await get('/api/doctor/documents/');
    return response['documents'] ?? [];
  }

  Future<void> deleteDoctorDocument(int documentId) async =>
      await delete('/api/doctor/documents/$documentId');

  Future<http.Response> downloadDoctorDocument(int documentId) async {
    final headers = await _getHeaders();
    final url = Uri.parse('$baseUrl/api/doctor/documents/$documentId/download');
    final response = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 200) return response;
    _handleResponse(response);
    return response;
  }

  // Admin doctor verification endpoints
  Future<List<dynamic>> getPendingDoctorVerifications() async {
    final response = await get('/api/admin/doctor-verification/pending');
    return response['doctors'] ?? [];
  }

  Future<dynamic> getDoctorVerificationDetails(int doctorId) async =>
      await get('/api/admin/doctor-verification/doctor/$doctorId');

  Future<dynamic> verifyDoctor(
    int doctorId, {
    required String status,
    String? notes,
    String? rejectionReason,
  }) async => await put(
    '/api/admin/doctor-verification/doctor/$doctorId/verify',
    data: {
      'verification_status': status,
      if (notes != null) 'verification_notes': notes,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
    },
  );

  Future<dynamic> verifyDocument(
    int documentId, {
    required String status,
    String? notes,
    bool? isPrimary,
  }) async => await put(
    '/api/admin/doctor-verification/document/$documentId/verify',
    data: {
      'verification_status': status,
      if (notes != null) 'verification_notes': notes,
      if (isPrimary != null) 'is_primary': isPrimary,
    },
  );

  Future<dynamic> getVerificationStatistics() async =>
      await get('/api/admin/doctor-verification/statistics');

  Future<http.Response> adminDownloadDocument(int documentId) async {
    final headers = await _getHeaders();
    final url = Uri.parse(
      '$baseUrl/api/admin/doctor-verification/document/$documentId/download',
    );
    final response = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 200) return response;
    _handleResponse(response);
    return response;
  }

  Future<dynamic> getAllComplaints({
    int skip = 0,
    int limit = 50,
    String? statusFilter,
    String? category,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };

    if (statusFilter != null) params['status_filter'] = statusFilter;
    if (category != null) params['category'] = category;

    return await get('/api/admin/complaints', queryParams: params);
  }

  Future<dynamic> updateComplaint(
    int complaintId, {
    required String status,
    String? adminResponse,
  }) async {
    final data = {'status': status};
    if (adminResponse != null) data['admin_response'] = adminResponse;

    return await put('/api/admin/complaints/$complaintId', data: data);
  }

  Future<dynamic> getAllFeedback({
    int skip = 0,
    int limit = 50,
    bool? approvedOnly,
    String? feedbackType,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };

    if (approvedOnly != null) params['approved_only'] = approvedOnly.toString();
    if (feedbackType != null) params['feedback_type'] = feedbackType;

    return await get('/api/admin/feedback', queryParams: params);
  }

  Future<dynamic> moderateFeedback(
    int feedbackId, {
    required Map<String, dynamic> moderation,
  }) async {
    return await put(
      '/api/admin/feedback/$feedbackId/moderate',
      data: moderation,
    );
  }

  Future<dynamic> getAssignedPatients({int skip = 0, int limit = 50}) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    return await get('/api/doctor/patients', queryParams: params);
  }

  // Doctor Endpoints
  Future<Map<String, dynamic>> reviewEcgRecord(
    int recordId, {
    required Map<String, dynamic> data,
  }) async {
    return await put('/api/doctor/ecg-records/$recordId/review', data: data);
  }

  Future<Map<String, dynamic>> getDoctorDashboardStats() async =>
      await get('/api/doctor/dashboard/stats');

  Future<Map<String, dynamic>> getPendingEcgReviews({
    int skip = 0,
    int limit = 20,
    String? priority,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    if (priority != null) params['priority'] = priority;
    return await get('/api/doctor/ecg-records/pending', queryParams: params);
  }

  Future<Map<String, dynamic>> createPrescription(
    Map<String, dynamic> prescriptionData,
  ) async {
    return await post('/api/doctor/prescriptions', data: prescriptionData);
  }

  // Complaint and Feedback Endpoints (Patient)
  Future<Map<String, dynamic>> submitComplaint(
    Map<String, dynamic> complaintData,
  ) async {
    return await post('/api/patient/complaints', data: complaintData);
  }

  Future<Map<String, dynamic>> getComplaints({
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    return await get('/api/patient/complaints', queryParams: params);
  }

  Future<Map<String, dynamic>> submitFeedback(
    Map<String, dynamic> feedbackData,
  ) async {
    return await post('/api/patient/feedback', data: feedbackData);
  }

  Future<Map<String, dynamic>> getFeedback({
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    return await get('/api/patient/feedback', queryParams: params);
  }

  // Complaint and Feedback Endpoints (Doctor)
  Future<Map<String, dynamic>> submitDoctorComplaint(
    Map<String, dynamic> complaintData,
  ) async {
    return await post('/api/doctor/complaints', data: complaintData);
  }

  Future<Map<String, dynamic>> getDoctorComplaints({
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    return await get('/api/doctor/complaints', queryParams: params);
  }

  Future<Map<String, dynamic>> submitDoctorFeedback(
    Map<String, dynamic> feedbackData,
  ) async {
    return await post('/api/doctor/feedback/submit', data: feedbackData);
  }

  Future<Map<String, dynamic>> getDoctorSubmittedFeedback({
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    return await get('/api/doctor/feedback/submitted', queryParams: params);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
