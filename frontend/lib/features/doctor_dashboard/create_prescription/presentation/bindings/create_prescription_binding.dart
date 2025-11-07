import 'package:frontend/features/doctor_dashboard/create_prescription/presentation/viewmodels/create_prescription_viewmodel.dart';
import 'package:get/get.dart';

class CreatePrescriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreatePrescriptionViewModel>(
      () => CreatePrescriptionViewModel(),
    );
  }
}
