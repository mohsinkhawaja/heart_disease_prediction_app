import 'package:flutter/material.dart';
import 'package:frontend/features/doctor_dashboard/document_upload/view/doctor_document_view.dart';
import 'package:frontend/features/doctor_dashboard/dashboard/presentation/view/doctor_dashboard_view.dart';
import 'package:frontend/features/doctor_dashboard/dashboard/presentation/bindings/doctor_dashboard_binding.dart';
import 'package:frontend/features/doctor_dashboard/patient_list/presentation/view/doctor_patient_list_view.dart';
import 'package:frontend/features/doctor_dashboard/patient_list/presentation/bindings/doctor_patient_list_binding.dart';
import 'package:frontend/features/doctor_dashboard/ecg_review/presentation/view/ecg_review_view.dart';
import 'package:frontend/features/doctor_dashboard/ecg_review/presentation/bindings/ecg_review_binding.dart';
import 'package:frontend/features/doctor_dashboard/create_prescription/presentation/view/create_prescription_view.dart';
import 'package:frontend/features/doctor_dashboard/create_prescription/presentation/bindings/create_prescription_binding.dart';
import 'package:frontend/features/doctor_dashboard/doctor_profile/presentation/view/doctor_profile_view.dart';
import 'package:frontend/features/doctor_dashboard/doctor_profile/presentation/bindings/doctor_profile_binding.dart';
import 'package:frontend/features/doctor_dashboard/pending_reviews/presentation/view/pending_reviews_view.dart';
import 'package:frontend/features/doctor_dashboard/pending_reviews/presentation/bindings/pending_reviews_binding.dart';
import 'package:frontend/features/doctor_dashboard/doctor_complaint/presentation/view/doctor_complaint_view.dart';
import 'package:frontend/features/doctor_dashboard/doctor_complaint/presentation/bindings/doctor_complaint_binding.dart';
import 'package:frontend/features/doctor_dashboard/doctor_feedback/presentation/view/doctor_feedback_view.dart';
import 'package:frontend/features/doctor_dashboard/doctor_feedback/presentation/bindings/doctor_feedback_binding.dart';
import 'package:frontend/features/admin_dashboard/doctor_approval/presentation/bindings/doctor_approval_binding.dart';
import 'package:frontend/core/middleware/route_guard.dart';
import 'package:frontend/features/admin_dashboard/doctor_approval/presentation/view/doctor_approval_view.dart';
import 'package:frontend/features/admin_dashboard/dashboard/presentation/bindings/admin_dashboard_binding.dart';
import 'package:frontend/features/admin_dashboard/dashboard/presentation/view/admin_dashboard_view.dart';
import 'package:frontend/features/admin_dashboard/user_management/presentation/bindings/user_management_binding.dart';
import 'package:frontend/features/admin_dashboard/user_management/presentation/view/user_management_view.dart';
import 'package:frontend/features/auth/admin_auth/presentation/bindings/admin_login_binding.dart';
import 'package:frontend/features/auth/admin_auth/presentation/view/admin_login_view.dart';
import 'package:frontend/features/auth/auth_common_features/bindings/forgot_password_binding.dart';
import 'package:frontend/features/auth/auth_common_features/bindings/user_type_selection_binding.dart';
import 'package:frontend/features/auth/auth_common_features/view/forgot_password_view.dart';
import 'package:frontend/features/auth/auth_common_features/view/user_type_selection_view.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/bindings/doctor_login_binding.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/bindings/doctor_register_binding.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/view/doctor_login_view.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/view/doctor_register_view.dart';
import 'package:frontend/features/auth/patient_auth/presentation/bindings/patient_login_binding.dart';
import 'package:frontend/features/auth/patient_auth/presentation/bindings/patient_register_binding.dart';
import 'package:frontend/features/auth/patient_auth/presentation/view/patient_login_view.dart';
import 'package:frontend/features/auth/patient_auth/presentation/view/patient_register_view.dart';
import 'package:frontend/features/splash/splash_view.dart';
import 'package:frontend/features/splash/splash_binding.dart';
import 'package:get/get.dart';
import '../features/patient_dashboard/dashboard/presentation/view/patient_dashboard_view.dart';
import '../features/patient_dashboard/dashboard/presentation/view/patient_home_view.dart';
import '../features/patient_dashboard/dashboard/presentation/bindings/patient_dashboard_binding.dart';
import '../features/patient_dashboard/dashboard/presentation/bindings/patient_home_binding.dart';

import '../features/patient_dashboard/patient_profile/presentation/view/patient_profile_view.dart';
import '../features/patient_dashboard/patient_profile/presentation/bindings/patient_profile_binding.dart';

import '../features/ecg_analysis/presentation/view/ecg_upload_view.dart';
import '../features/ecg_analysis/presentation/view/ecg_results_view.dart';
import '../features/ecg_analysis/presentation/bindings/ecg_analysis_binding.dart';

// Multi-modal AI Analysis
import '../features/ecg_analysis/presentation/view/multi_modal_upload_view.dart';
import '../features/ecg_analysis/presentation/bindings/multi_modal_upload_binding.dart';
import '../features/ecg_analysis/presentation/view/enhanced_results_view.dart';
import '../features/ecg_analysis/presentation/bindings/enhanced_results_binding.dart';

// Notifications
import '../features/notifications/presentation/view/notification_view.dart';
import '../features/notifications/presentation/bindings/notification_binding.dart';

// Consultation History
import '../features/patient_dashboard/consultation_history/presentation/view/consultation_history_view.dart';
import '../features/patient_dashboard/consultation_history/presentation/bindings/consultation_history_binding.dart';

import '../features/admin_dashboard/complaint_management/presentation/view/complaint_management_view.dart';
import '../features/admin_dashboard/complaint_management/presentation/bindings/complaint_management_binding.dart';

import '../features/admin_dashboard/feedback_management/presentation/view/feedback_management_view.dart';
import '../features/admin_dashboard/feedback_management/presentation/bindings/feedback_management_binding.dart';
import '../features/patient_dashboard/submit_complaint/presentation/view/submit_complaint_view.dart';
import '../features/patient_dashboard/submit_complaint/presentation/bindings/submit_complaint_binding.dart';
import '../features/patient_dashboard/provide_feedback/presentation/view/provide_feedback_view.dart';
import '../features/patient_dashboard/provide_feedback/presentation/bindings/provide_feedback_binding.dart';

import 'app_routes.dart';

class AppPages {
  static const String initial = AppRoutes.splash;

  static final routes = [
    // Splash and Authentication
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.userTypeSelection,
      page: () => const UserTypeSelectionView(),
      binding: UserTypeSelectionBinding(),
    ),

    // Patient Authentication
    GetPage(
      name: AppRoutes.patientLogin,
      page: () => const PatientLoginView(),
      binding: PatientLoginBinding(),
    ),
    GetPage(
      name: AppRoutes.patientRegister,
      page: () => const PatientRegisterView(),
      binding: PatientRegisterBinding(),
    ),

    // Doctor Authentication
    GetPage(
      name: AppRoutes.doctorLogin,
      page: () => const DoctorLoginView(),
      binding: DoctorLoginBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorRegister,
      page: () => const DoctorRegisterView(),
      binding: DoctorRegisterBinding(),
    ),
    // Forgot password
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    // Patient Dashboard
    GetPage(
      name: AppRoutes.patientHome,
      page: () => const PatientHomeView(),
      binding: PatientHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.patientDashboard,
      page: () => const PatientDashboardView(),
      binding: PatientDashboardBinding(),
    ),

    // Patient Profile
    GetPage(
      name: AppRoutes.patientProfile,
      page: () => const PatientProfileView(),
      binding: PatientProfileBinding(),
    ),

    // ECG Analysis
    GetPage(
      name: AppRoutes.ecgUpload,
      page: () => const ECGUploadView(),
      binding: ECGAnalysisBinding(),
    ),

    GetPage(
      name: AppRoutes.ecgResults,
      page: () => const ECGResultsView(),
      binding: ECGAnalysisBinding(),
    ),

    // Multi-Modal AI Analysis
    GetPage(
      name: AppRoutes.multiModalUpload,
      page: () => const MultiModalUploadView(),
      binding: MultiModalUploadBinding(),
    ),

    GetPage(
      name: AppRoutes.enhancedResults,
      page: () => const EnhancedResultsView(),
      binding: EnhancedResultsBinding(),
    ),

    // Notifications
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),

    // Consultation History
    GetPage(
      name: AppRoutes.consultationHistory,
      page: () => const ConsultationHistoryView(),
      binding: ConsultationHistoryBinding(),
    ),

    // Patient Complaint and Feedback
    GetPage(
      name: AppRoutes.submitComplaint,
      page: () => const SubmitComplaintView(),
      binding: SubmitComplaintBinding(),
    ),
    GetPage(
      name: AppRoutes.provideFeedback,
      page: () => const ProvideFeedbackView(),
      binding: ProvideFeedbackBinding(),
    ),

    // Doctor Dashboard
    GetPage(
      name: AppRoutes.doctorDashboard,
      page: () => const DoctorDashboardView(),
      binding: DoctorDashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorDocuments,
      page: () => const DoctorDocumentView(),
    ),
    GetPage(
      name: AppRoutes.patientList,
      page: () => const DoctorPatientListView(),
      binding: DoctorPatientListBinding(),
    ),
    GetPage(
      name: AppRoutes.ecgReview,
      page: () => const EcgReviewView(),
      binding: ECGReviewBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorPrescriptions,
      page: () => const CreatePrescriptionView(),
      binding: CreatePrescriptionBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorProfile,
      page: () => const DoctorProfileView(),
      binding: DoctorProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.pendingReviews,
      page: () => const PendingReviewsView(),
      binding: PendingReviewsBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorComplaint,
      page: () => const DoctorComplaintView(),
      binding: DoctorComplaintBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorFeedback,
      page: () => const DoctorFeedbackView(),
      binding: DoctorFeedbackBinding(),
    ),

    // Admin Dashboard
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardView(),
      binding: AdminDashboardBinding(),
      middlewares: [RouteGuard()],
    ),
    GetPage(
      name: AppRoutes.adminLogin,
      page: () => const AdminLoginView(),
      binding: AdminLoginBinding(),
    ),
    GetPage(
      name: AppRoutes.userManagement,
      page: () => const UserManagementView(),
      binding: UserManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorApproval,
      page: () => const DoctorApprovalView(),
      binding: DoctorApprovalBinding(),
    ),
    GetPage(
      name: AppRoutes.complaintManagement,
      page: () => const ComplaintManagementView(),
      binding: ComplaintManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.feedbackManagement,
      page: () => const FeedbackManagementView(),
      binding: FeedbackManagementBinding(),
    ),
    // System Reports and Settings - Placeholder views for now
    GetPage(
      name: AppRoutes.systemReports,
      page:
          () => const Scaffold(
            body: Center(child: Text('System Reports - Coming Soon')),
          ),
    ),
    GetPage(
      name: AppRoutes.settings,
      page:
          () => const Scaffold(
            body: Center(child: Text('Settings - Coming Soon')),
          ),
    ),
    // ECG Reports Management (different from System Reports)
    GetPage(
      name: '/admin-ecg-reports',
      page:
          () => Scaffold(
            appBar: AppBar(title: const Text('ECG Reports Management')),
            body: const Center(
              child: Text('ECG Reports Management - Coming Soon'),
            ),
          ),
    ),
  ];
}
