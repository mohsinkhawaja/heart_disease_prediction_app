import 'package:frontend/features/doctor_dashboard/patient_list/presentation/viewmodels/doctor_patient_list_viewmodel.dart';
import 'package:get/get.dart';

class DoctorPatientListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorPatientListViewModel>(() => DoctorPatientListViewModel());
  }
}
