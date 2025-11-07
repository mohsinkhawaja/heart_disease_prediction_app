import 'package:get/get.dart';
import 'logger_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/session_service.dart';
import 'package:frontend/core/services/auth_service.dart';

class GoogleAuthService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();
  final SessionService _sessionService = Get.find<SessionService>();
  late final AuthService _authService;

  late GoogleSignIn _googleSignIn;
  final RxBool _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    _initializeGoogleSignIn();
    // Get auth service after initialization
    _authService = Get.find<AuthService>();
  }

  void _initializeGoogleSignIn() {
    _googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      // Add your Google OAuth client ID here
      // This should be obtained from Google Cloud Console
      // clientId: 'YOUR_GOOGLE_CLIENT_ID',
    );
  }

  /// Sign in with Google for new user registration
  Future<bool> signUpWithGoogle({
    required String userType,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      _isLoading.value = true;

      // Perform Google Sign-In
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        // User cancelled the sign-in
        return false;
      }

      // Get authentication details
      final GoogleSignInAuthentication googleAuth =
          await googleAccount.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        Get.snackbar(
          AppStrings.error,
          'Failed to get Google authentication tokens',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      // Prepare registration data
      final registrationData = {
        'email': googleAccount.email,
        'full_name': googleAccount.displayName ?? 'Google User',
        'user_type': userType,
        'auth_provider': 'google',
        'google_id': googleAccount.id,
        'google_access_token': googleAuth.accessToken,
        'google_id_token': googleAuth.idToken,
        'profile_picture_url': googleAccount.photoUrl,
        'is_email_verified': true, // Google accounts are pre-verified
        ...?additionalData,
      };

      // Send registration request to backend
      final response = await _apiService.registerWithGoogle(registrationData);

      if (response['access_token'] != null) {
        // Store authentication tokens
        await _sessionService.storeTokens(
          accessToken: response['access_token'],
          refreshToken: response['refresh_token'],
        );

        // Create and store user
        final user = User.fromJson(response['user']);
        await _sessionService.storeUser(user);

        Get.snackbar(
          AppStrings.success,
          'Successfully registered with Google!',
          snackPosition: SnackPosition.BOTTOM,
        );

        if (userType == 'doctor') {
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
      Get.find<LoggerService>().e(
        'Google registration ApiException',
        tag: 'GoogleAuth',
        error: e,
      );

      // Handle specific error cases
      if (e.message.toLowerCase().contains('already exists') ||
          e.message.toLowerCase().contains('email is already registered')) {
        Get.snackbar(
          AppStrings.error,
          'This Google account is already registered. Please sign in instead.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          AppStrings.error,
          e.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      return false;
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google registration generic error',
        tag: 'GoogleAuth',
        error: e,
      );
      Get.snackbar(
        AppStrings.error,
        'Failed to register with Google. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
      await _signOutFromGoogle(); // Clear Google session
    }
  }

  /// Sign in with Google for existing users
  Future<bool> signInWithGoogle() async {
    try {
      _isLoading.value = true;

      // Perform Google Sign-In
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        // User cancelled the sign-in
        return false;
      }

      // Get authentication details
      final GoogleSignInAuthentication googleAuth =
          await googleAccount.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        Get.snackbar(
          AppStrings.error,
          'Failed to get Google authentication tokens',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      // Prepare sign-in data
      final signInData = {
        'google_id': googleAccount.id,
        'email': googleAccount.email,
        'google_access_token': googleAuth.accessToken,
        'google_id_token': googleAuth.idToken,
      };

      // Send sign-in request to backend
      final response = await _apiService.signInWithGoogle(signInData);

      if (response['access_token'] != null) {
        // Store authentication tokens
        await _sessionService.storeTokens(
          accessToken: response['access_token'],
          refreshToken: response['refresh_token'],
        );

        // Create and store user - let auth service handle the state updates
        final user = User.fromJson(response['user']);
        await _sessionService.storeUser(user);

        Get.snackbar(
          AppStrings.success,
          'Successfully signed in with Google!',
          snackPosition: SnackPosition.BOTTOM,
        );

        return true;
      }

      return false;
    } on ApiException catch (e) {
      Get.find<LoggerService>().e(
        'Google sign-in ApiException',
        tag: 'GoogleAuth',
        error: e,
      );

      // Handle specific error cases
      if (e.message.toLowerCase().contains('not found') ||
          e.message.toLowerCase().contains('not registered')) {
        Get.snackbar(
          AppStrings.error,
          'No account found with this Google account. Please register first.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
      } else if (e.message.toLowerCase().contains('pending approval')) {
        Get.snackbar(
          AppStrings.info,
          'Your doctor account is still pending approval.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          AppStrings.error,
          e.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      return false;
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google sign-in generic error',
        tag: 'GoogleAuth',
        error: e,
      );
      Get.snackbar(
        AppStrings.error,
        'Failed to sign in with Google. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
      await _signOutFromGoogle(); // Clear Google session
    }
  }

  /// Link existing account with Google
  Future<bool> linkGoogleAccount() async {
    try {
      _isLoading.value = true;

      // Ensure user is authenticated
      if (!_authService.isLoggedIn) {
        Get.snackbar(
          AppStrings.error,
          'Please sign in first to link your Google account',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      // Perform Google Sign-In
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleAccount.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        Get.snackbar(
          AppStrings.error,
          'Failed to get Google authentication tokens',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      // Prepare link data
      final linkData = {
        'google_id': googleAccount.id,
        'google_access_token': googleAuth.accessToken,
        'google_id_token': googleAuth.idToken,
        'profile_picture_url': googleAccount.photoUrl,
      };

      // Send link request to backend
      final response = await _apiService.linkGoogleAccount(linkData);

      if (response['success'] == true) {
        // Update user data
        final updatedUser = User.fromJson(response['user']);
        await _sessionService.storeUser(updatedUser);

        Get.snackbar(
          AppStrings.success,
          'Google account linked successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );

        return true;
      }

      return false;
    } on ApiException catch (e) {
      Get.find<LoggerService>().e(
        'Google link ApiException',
        tag: 'GoogleAuth',
        error: e,
      );

      if (e.message.toLowerCase().contains('already linked')) {
        Get.snackbar(
          AppStrings.error,
          'This Google account is already linked to another user.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          AppStrings.error,
          e.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      return false;
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google link generic error',
        tag: 'GoogleAuth',
        error: e,
      );
      Get.snackbar(
        AppStrings.error,
        'Failed to link Google account. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
      await _signOutFromGoogle();
    }
  }

  /// Unlink Google account from current user
  Future<bool> unlinkGoogleAccount() async {
    try {
      _isLoading.value = true;

      if (!_authService.isLoggedIn) {
        return false;
      }

      final response = await _apiService.unlinkGoogleAccount();

      if (response['success'] == true) {
        // Update user data
        final updatedUser = User.fromJson(response['user']);
        await _sessionService.storeUser(updatedUser);

        Get.snackbar(
          AppStrings.success,
          'Google account unlinked successfully!',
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
      Get.find<LoggerService>().e(
        'Google unlink generic error',
        tag: 'GoogleAuth',
        error: e,
      );
      Get.snackbar(
        AppStrings.error,
        'Failed to unlink Google account. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Check if current user has Google account linked
  bool get hasGoogleAccountLinked {
    return _authService.currentUser?.googleId != null;
  }

  /// Get Google profile picture URL if available
  String? get googleProfilePictureUrl {
    return _authService.currentUser?.profilePictureUrl;
  }

  /// Sign out from Google (local only)
  Future<void> _signOutFromGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google signOut error',
        tag: 'GoogleAuth',
        error: e,
      );
    }
  }

  /// Get current Google sign-in status
  Future<bool> isSignedInToGoogle() async {
    try {
      final account = await _googleSignIn.signInSilently();
      return account != null;
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google status error',
        tag: 'GoogleAuth',
        error: e,
      );
      return false;
    }
  }

  /// Clear all Google authentication data
  Future<void> clearGoogleAuth() async {
    try {
      await _googleSignIn.disconnect();
      await _googleSignIn.signOut();
    } catch (e) {
      Get.find<LoggerService>().e(
        'Google clear auth error',
        tag: 'GoogleAuth',
        error: e,
      );
    }
  }

  @override
  void onClose() {
    clearGoogleAuth();
    super.onClose();
  }
}
