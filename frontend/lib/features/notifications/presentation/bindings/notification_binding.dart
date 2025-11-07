// frontend/lib/features/notifications/presentation/bindings/notification_binding.dart

import 'package:get/get.dart';
import 'package:frontend/features/notifications/presentation/viewmodels/notification_viewmodel.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationViewModel>(() => NotificationViewModel());
  }
}
