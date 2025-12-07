import 'package:get/get.dart';
import '../viewmodels/pending_reviews_viewmodel.dart';

class PendingReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PendingReviewsViewModel>(() => PendingReviewsViewModel());
  }
}
