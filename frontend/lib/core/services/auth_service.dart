import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/session_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:frontend/core/services/logger_service.dart';

class AuthService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();
  final SessionService _sessionService = Get.find<SessionService>();
  final LoggerService _logger = Get.find<LoggerService>();
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoggedIn = false.obs;
  final RxBool _isLoading = false.obs;

  User? get currentUser => _currentUser.value;
  bool get isLoggedIn => _isLoggedIn.value;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    // Load user from local storage first
    _loadStoredUser();
  }

  Future<void> _loadStoredUser() async {
    try {
      final storedUser = await _sessionService.getCurrentUser();
      if (storedUser != null) {
        _currentUser.value = storedUser;
        _isLoggedIn.value = true;
      }
    } catch (e, st) {
      _logger.e(
        'Error loading stored user',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
    }
  }

  Future<bool> isAuthenticated() async {
    if (isLoggedIn) return true;

    try {
      _isLoading.value = true;
      final token = await _sessionService.getAccessToken();
      if (token != null) {
        final user = await getCurrentUser();
        if (user != null) {
          _currentUser.value = user;
          _isLoggedIn.value = true;
          return true;
        }
      }
      return false;
    } catch (e, st) {
      _logger.e(
        'Authentication check failed',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> initializeSession() async {
    _isLoading.value = true;
    try {
      final token = await _sessionService.getAccessToken();
      if (token != null) {
        await getCurrentUser();
      }
    } catch (e, st) {
      _logger.e(
        'Session initialization failed',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      await logout();
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _isLoading.value = true;
      _logger.d(
        'AuthService.login: Starting login for $email',
        tag: 'AuthService',
      );

      final response = await _apiService.login(email, password);
      _logger.d(
        'AuthService.login: Response received: ${response.keys}',
        tag: 'AuthService',
      );

      if (response['access_token'] != null) {
        _logger.d(
          'AuthService.login: Access token found, storing tokens',
          tag: 'AuthService',
        );

        await _sessionService.storeTokens(
          accessToken: response['access_token'],
          refreshToken: response['refresh_token'],
        );

        _logger.d(
          'AuthService.login: Parsing user data: ${response['user']}',
          tag: 'AuthService',
        );
        final user = User.fromJson(response['user']);

        _logger.d(
          'AuthService.login: User parsed - type: ${user.userType}, approved: ${user.isApproved}',
          tag: 'AuthService',
        );

        _currentUser.value = user;
        await _sessionService.storeUser(user);
        _isLoggedIn.value = true;

        _logger.d(
          'AuthService.login: Login successful, returning true',
          tag: 'AuthService',
        );
        return true;
      }

      _logger.w(
        'AuthService.login: No access token in response',
        tag: 'AuthService',
      );
      return false;
    } on ApiException catch (e, st) {
      _logger.e(
        'Login failed (ApiException)',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e, st) {
      _logger.e(
        'Login failed (generic)',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      Get.snackbar(
        AppStrings.error,
        AppStrings.loginFailed,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
      _logger.d(
        'AuthService.login: isLoading set to false',
        tag: 'AuthService',
      );
    }
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    try {
      _isLoading.value = true;
      final response = await _apiService.register(userData);

      if (response['id'] != null) {
        Get.snackbar(
          AppStrings.success,
          AppStrings.registrationSuccessful,
          snackPosition: SnackPosition.BOTTOM,
        );
        if (userData['user_type'] == 'doctor') {
          Get.snackbar(
            AppStrings.info,
            'Your doctor account is pending approval. You will be notified once approved.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 5),
          );
        }
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.registrationFailed,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      // First check if we have a stored user
      final storedUser = await _sessionService.getCurrentUser();
      if (storedUser != null) {
        _currentUser.value = storedUser;
        _isLoggedIn.value = true;
      }

      // Then try to get updated user info from API
      final response = await _apiService.getCurrentUser();
      if (response['id'] != null) {
        final user = User.fromJson(response);
        _currentUser.value = user;
        await _sessionService.storeUser(user);
        _isLoggedIn.value = true;
        return user;
      }

      // If API call fails but we have stored user, return that
      if (storedUser != null) {
        return storedUser;
      }

      // Otherwise, clear session and return null
      await _sessionService.clearSession();
      _currentUser.value = null;
      _isLoggedIn.value = false;
      return null;
    } catch (e, st) {
      _logger.e(
        'Get current user failed',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      // If we have a stored user, return that even if API call fails
      final fallbackUser = await _sessionService.getCurrentUser();
      if (fallbackUser != null) {
        _currentUser.value = fallbackUser;
        _isLoggedIn.value = true;
        return fallbackUser;
      }
      return null;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      _isLoading.value = true;
      final response = await _apiService.updateProfile(data);
      if (response['id'] != null) {
        final user = User.fromJson(response);
        _currentUser.value = user;
        await _sessionService.storeUser(user);
        Get.snackbar(
          AppStrings.success,
          AppStrings.profileUpdated,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> uploadProfilePicture(XFile file) async {
    try {
      _isLoading.value = true;
      final response = await _apiService.uploadProfilePicture(file);
      if (response['id'] != null) {
        final user = User.fromJson(response);
        _currentUser.value = user;
        await _sessionService.storeUser(user);
        Get.snackbar(
          AppStrings.success,
          'Profile picture updated',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> updatePreferences(Map<String, dynamic> data) async {
    try {
      _isLoading.value = true;
      final response = await _apiService.updatePreferences(data);
      if (response['id'] != null) {
        final user = User.fromJson(response);
        _currentUser.value = user;
        await _sessionService.storeUser(user);
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _isLoading.value = true;
      await _apiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      Get.snackbar(
        AppStrings.success,
        AppStrings.passwordChanged,
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await _sessionService.getRefreshToken();
      if (refreshToken == null) {
        await logout();
        return false;
      }
      final response = await _apiService.refreshToken(refreshToken);
      if (response['access_token'] != null) {
        await _sessionService.storeTokens(
          accessToken: response['access_token'],
          refreshToken: response['refresh_token'],
        );
        return true;
      }
      await logout();
      return false;
    } catch (e, st) {
      _logger.e(
        'Token refresh failed',
        tag: 'AuthService',
        error: e,
        stackTrace: st,
      );
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      _isLoading.value = true;
      await _sessionService.clearSession();
      _currentUser.value = null;
      _isLoggedIn.value = false;
      Get.offAllNamed(AppRoutes.userTypeSelection);
    } catch (e, st) {
      _logger.e('Logout error', tag: 'AuthService', error: e, stackTrace: st);
    } finally {
      _isLoading.value = false;
    }
  }

  bool hasRole(String role) => _currentUser.value?.userType == role;

  bool get isPatient {
    return hasRole('patient');
  }

  bool get isDoctor {
    return hasRole('doctor');
  }

  bool get isAdmin {
    return hasRole('admin');
  }

  bool get isDoctorApproved {
    return hasRole('doctor') && (_currentUser.value?.isApproved ?? false);
  }

  // These are the new methods for the password recovery flow
  Future<bool> sendOTP(String email) async {
    try {
      final response = await _apiService.sendOTP(email);
      if (response['message'] != null) {
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> verifyOTP(String email, String otp) async {
    try {
      await _apiService.verifyOTP(email, otp);
      return true;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      final response = await _apiService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      if (response['message'] != null) {
        return true;
      }
      return false;
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  String getHomeRoute() {
    _logger.d('getHomeRoute: isLoggedIn = $isLoggedIn', tag: 'AuthService');
    if (!isLoggedIn) return AppRoutes.userTypeSelection;

    final userType = _currentUser.value?.userType;
    _logger.d('getHomeRoute: userType = $userType', tag: 'AuthService');

    switch (userType) {
      case 'patient':
        _logger.d('Routing to patient home', tag: 'AuthService');
        return AppRoutes.patientHome;
      case 'doctor':
        final approved = isDoctorApproved;
        _logger.d(
          'Routing to doctor ${approved ? "dashboard" : "pending"}',
          tag: 'AuthService',
        );
        return approved ? AppRoutes.doctorDashboard : AppRoutes.doctorPending;
      case 'admin':
        _logger.d('Routing to admin dashboard', tag: 'AuthService');
        return AppRoutes.adminDashboard;
      default:
        _logger.w(
          'No valid user type found, routing to user type selection',
          tag: 'AuthService',
        );
        return AppRoutes.userTypeSelection;
    }
  }

  bool isPasswordStrong(String password) {
    if (password.length < 8) return false;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    bool hasSpecialCharacters = password.contains(
      RegExp(r'[!@#$%^&*(),.?":{}|<>]'),
    );
    return hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters;
  }

  String getPasswordStrengthText(String password) {
    if (password.isEmpty) return '';
    if (password.length < 8) return 'Password must be at least 8 characters';
    int strength = 0;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[a-z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;
    switch (strength) {
      case 1:
        return 'Weak password';
      case 2:
        return 'Fair password';
      case 3:
        return 'Good password';
      case 4:
        return 'Strong password';
      default:
        return 'Invalid password';
    }
  }
}
