import 'package:frontend/core/services/session_service.dart';
import 'package:get/get.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../routes/app_routes.dart';
import '../../../../core/services/logger_service.dart';

class UserTypeSelectionViewModel extends GetxController {
  // Dependencies
  final SessionService _sessionService = Get.find<SessionService>();
  final LoggerService _logger = Get.find<LoggerService>();

  // Reactive variables
  final RxBool _isLoading = false.obs;
  final RxString _selectedUserType = ''.obs;
  final Map<String, String> _temporaryData = <String, String>{};

  // Getters
  bool get isLoading => _isLoading.value;
  String get selectedUserType => _selectedUserType.value;

  @override
  void onInit() {
    super.onInit();
    _initializeView();
  }

  /// Initialize the view and check for existing sessions
  void _initializeView() {
    _checkExistingSession();
    _logViewAccess();
  }

  /// Check if user has an existing valid session
  void _checkExistingSession() async {
    try {
      final isLoggedIn = await _sessionService.isLoggedIn();
      if (isLoggedIn) {
        final currentUser = await _sessionService.getCurrentUser();
        final userRole = currentUser?.userType;

        // Auto-navigate based on existing session
        switch (userRole?.toLowerCase()) {
          case 'patient':
            _navigateWithDelay(AppRoutes.patientDashboard);
            break;
          case 'doctor':
            _navigateWithDelay(AppRoutes.doctorDashboard);
            break;
          case 'admin':
            _navigateWithDelay(AppRoutes.adminDashboard);
            break;
          default:
            // Invalid session, clear it
            await _sessionService.clearSession();
        }
      }
    } catch (e) {
      _logError('UserTypeSelection', 'Session check failed: $e');
      await _sessionService.clearSession();
    }
  }

  /// Navigate to patient login with proper state management
  void navigateToPatientLogin() {
    _selectUserTypeAndNavigate('patient', AppRoutes.patientLogin);
  }

  /// Navigate to doctor login with proper state management
  void navigateToDoctorLogin() {
    _selectUserTypeAndNavigate('doctor', AppRoutes.doctorLogin);
  }

  /// Navigate to admin login with enhanced security
  void navigateToAdminLogin() {
    _selectUserTypeAndNavigate('admin', AppRoutes.adminLogin);
  }

  /// Generic method to handle user type selection and navigation
  void _selectUserTypeAndNavigate(String userType, String route) {
    try {
      _isLoading.value = true;
      _selectedUserType.value = userType;

      // Store selected user type for potential use in login screens
      setTemporaryData('selected_user_type', userType);

      // Log user type selection for analytics
      _logEvent('user_type_selected', {'type': userType});

      // Navigate with a slight delay for better UX
      _navigateWithDelay(route);
    } catch (e) {
      _logError('UserTypeSelection', 'Navigation failed: $e');
      _showErrorMessage('Navigation failed. Please try again.');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Navigate with delay for smooth transition
  void _navigateWithDelay(String route) {
    Future.delayed(const Duration(milliseconds: 300), () {
      Get.toNamed(route);
    });
  }

  /// Show error message to user
  void _showErrorMessage(String message) {
    AppUtils.showError(message);
  }

  /// Log view access for analytics
  void _logViewAccess() {
    _logEvent('user_type_selection_viewed', {
      'timestamp': DateTime.now().toIso8601String(),
      'has_existing_session': 'checking',
    });
  }

  /// Log events (custom implementation since AppUtils doesn't have it)
  void _logEvent(String eventName, Map<String, dynamic> parameters) {
    // For now, just print to console
    // Later you can integrate with Firebase Analytics, Crashlytics, etc.
    _logger.d(
      'Event: $eventName, Parameters: $parameters',
      tag: 'UserTypeSelection',
    );
  }

  /// Log errors (custom implementation since AppUtils doesn't have it)
  void _logError(String tag, String message) {
    // For now, just print to console
    // Later you can integrate with Firebase Crashlytics, Sentry, etc.
    _logger.e('Error [$tag]: $message', tag: 'UserTypeSelection');
  }

  /// Set temporary data (custom implementation)
  void setTemporaryData(String key, String value) {
    _temporaryData[key] = value;
  }

  /// Get temporary data
  String? getTemporaryData(String key) {
    return _temporaryData[key];
  }

  /// Remove temporary data
  void removeTemporaryData(String key) {
    _temporaryData.remove(key);
  }

  /// Check if admin access should be shown (for security)
  bool shouldShowAdminAccess() {
    // You can implement additional logic here
    // For example, only show in debug mode or for specific builds
    return true; // For now, always show but can be configured
  }

  /// Handle back button press
  bool handleBackPress() {
    if (_isLoading.value) {
      return false; // Prevent back navigation during loading
    }

    // Exit app confirmation
    AppUtils.showConfirmDialog(
      title: 'Exit App',
      message: 'Are you sure you want to exit the app?',
      confirmText: 'Exit',
      cancelText: 'Cancel',
    ).then((confirmed) {
      if (confirmed) {
        _exitApp();
      }
    });

    return false;
  }

  /// Exit the app
  void _exitApp() {
    // For now, just close the current route
    // You can implement proper app exit logic here
    Get.back();
  }

  @override
  void onClose() {
    // Clean up any temporary data
    _temporaryData.clear();
    super.onClose();
  }
}
