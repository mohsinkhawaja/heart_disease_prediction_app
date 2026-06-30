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
  // To override the base URL at build time, use:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (!kDebugMode) return 'https://your-production-url.com';
    // Debug: Android emulator → 10.0.2.2; physical device → use --dart-define
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://localhost:8000'; // iOS Simulator / macOS
  }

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
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternetConnection, 0);
    } catch (e) {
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
  Future<Map<String, dynamic>> uploadProfilePicture(XFile file) async =>
      await uploadFile('/api/auth/me/avatar', file);
  Future<Map<String, dynamic>> updatePreferences(
    Map<String, dynamic> data,
  ) async => await put('/api/auth/me/preferences', data: data);

  // Password recovery endpoints
  Future<Map<String, dynamic>> sendOTP(String email) async => await post(
    '/api/auth/forgot-password/send-otp',
    data: {'email': email},
  );
  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async =>
      await post(
        '/api/auth/forgot-password/verify-otp',
        data: {'email': email, 'otp_code': otp},
      );
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async => await post(
    '/api/auth/forgot-password/reset-password',
    data: {'email': email, 'new_password': newPassword},
  );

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

  Future<http.Response> downloadRaw(String endpoint) async {
    final headers = await _getHeaders();
    final url = Uri.parse('$baseUrl$endpoint');
    final response = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 200) return response;
    _handleResponse(response); // will throw
    return response; // unreachable but for type completeness
  }

  // Admin data export
  Future<http.Response> exportUsers() async =>
      await downloadRaw('/api/admin/export/users');
  Future<http.Response> exportEcgRecords() async =>
      await downloadRaw('/api/admin/export/ecg-records');
  Future<http.Response> exportComplaintsFeedback() async =>
      await downloadRaw('/api/admin/export/complaints-feedback');
  Future<http.Response> exportFullBackup() async =>
      await downloadRaw('/api/admin/export/full-backup');
  Future<Map<String, dynamic>> updateBackupSchedule(
    Map<String, dynamic> schedule,
  ) async => await put('/api/admin/backup-schedule', data: schedule);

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

  // Emergency SOS
  Future<Map<String, dynamic>> sendEmergencyAlert({
    double? latitude,
    double? longitude,
    String? message,
    int? lastEcgRecordId,
  }) async => await post('/api/patient/emergency-alert', data: {
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (message != null) 'message': message,
        if (lastEcgRecordId != null) 'last_ecg_record_id': lastEcgRecordId,
      });

  // Find Doctors
  Future<dynamic> getAvailableDoctors({
    String? specialization,
    double? minRating,
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
      if (specialization != null) 'specialization': specialization,
      if (minRating != null) 'min_rating': minRating.toString(),
    };
    return await get('/api/patient/doctors', queryParams: params);
  }

  // Consult doctor (lightweight notify-flow)
  Future<Map<String, dynamic>> requestDoctorConsultation({
    int? recordId,
    String? message,
  }) async => await post('/api/patient/consult-doctor', data: {
        if (recordId != null) 'record_id': recordId,
        if (message != null) 'message': message,
      });

  // Heart Rate (PPG camera monitor) endpoints
  Future<Map<String, dynamic>> saveHeartRate(Map<String, dynamic> data) async =>
      await post('/api/heart-rate/save', data: data);

  Future<dynamic> getHeartRateHistory({int skip = 0, int limit = 30}) async =>
      await get('/api/heart-rate/history', queryParams: {
        'skip': skip.toString(),
        'limit': limit.toString(),
      });

  Future<Map<String, dynamic>> getHeartRateStats() async =>
      await get('/api/heart-rate/stats');

  Future<Map<String, dynamic>?> getLatestHeartRate() async {
    try {
      return await get('/api/heart-rate/latest');
    } catch (_) {
      return null;
    }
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
