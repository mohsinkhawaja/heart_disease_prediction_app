import 'package:get/get.dart';
import '../viewmodel/user_type_selection_viewmodel.dart';

class UserTypeSelectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserTypeSelectionViewModel>(
      () => UserTypeSelectionViewModel(),
      fenix: true,
    );
  }
}
