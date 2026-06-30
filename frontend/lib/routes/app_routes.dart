abstract class AppRoutes {
  // Authentication routes
  static const String splash = '/splash';
  static const String userTypeSelection = '/user-type-selection';
  static const String patientLogin = '/patient-login';
  static const String patientRegister = '/patient-register';
  static const String doctorLogin = '/doctor-login';
  static const String doctorRegister = '/doctor-register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String otpVerification = '/otp-verification';

  // Patient routes
  static const String patientDashboard = '/patient-dashboard';
  static const String patientHome = '/patient-home';
  static const String patientProfile = '/patient-profile';
  static const String ecgUpload = '/ecg-upload';
  static const String ecgResults = '/ecg-results';
  static const String multiModalUpload = '/multi-modal-upload';
  static const String enhancedResults = '/enhanced-results';
  static const String consultationHistory = '/consultation-history';
  static const String submitComplaint = '/submit-complaint';
  static const String provideFeedback = '/provide-feedback';
  static const String findDoctors = '/find-doctors';

  // Doctor routes
  static const String doctorDashboard = '/doctor-dashboard';
  static const String doctorProfile = '/doctor-profile';
  static const String doctorPending = '/doctor-pending';
  static const String doctorDocuments = '/doctor-documents';
  static const String patientList = '/patient-list';
  static const String ecgReview = '/ecg-review';
  static const String pendingReviews = '/pending-reviews';
  static const String createPrescription = '/create-prescription';
  static const String doctorPrescriptions = '/doctor-prescriptions';
  static const String doctorComplaint = '/doctor-complaint';
  static const String doctorFeedback = '/doctor-feedback';

  // Admin routes
  static const String adminLogin = '/admin-login';
  static const String adminDashboard = '/admin-dashboard';
  static const String adminProfile = '/admin-profile';
  static const String userManagement = '/admin-user-management';
  static const String doctorApproval = '/admin-doctor-approval';
  static const String systemReports = '/admin-system-reports';
  static const String complaintManagement = '/admin-complaints';
  static const String feedbackManagement = '/admin-feedback-management';
  static const String settings = '/admin-settings';
  static const String dataBackup = '/admin-data-backup';
  static const String ecgReportsManagement = '/admin-ecg-reports';
  // Common routes

  static const String help = '/help';
  static const String about = '/about';
  static const String termsOfService = '/terms-of-service';
  static const String privacyPolicy = '/privacy-policy';
  static const String notifications = '/notifications';

  // Heart Rate Monitor
  static const String heartRateMonitor = '/heart-rate-monitor';
  static const String heartRateHistory = '/heart-rate-history';

  // Emergency SOS
  static const String emergencySos = '/emergency-sos';

  // Symptom Checker
  static const String symptomChecker = '/symptom-checker';
}
