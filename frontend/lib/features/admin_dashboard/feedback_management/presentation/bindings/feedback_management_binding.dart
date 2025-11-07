import 'package:frontend/features/admin_dashboard/feedback_management/presentation/viewmodels/feedback_management_viewmodel.dart';
import 'package:get/get.dart';

class FeedbackManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FeedbackManagementViewModel>(
      () => FeedbackManagementViewModel(),
    );
  }
}
