import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/ecg_record.dart';

/// Repository abstraction for ECG related operations.
class EcgRepository extends GetxService {
  final ApiService _api = Get.find<ApiService>();

  Future<ECGRecord> uploadAndAnalyze({
    required dynamic file,
    String? symptoms,
    String? patientNotes,
    String priorityLevel = 'normal',
  }) async {
    final upload = await _api.uploadEcg(
      file,
      symptoms: symptoms,
      patientNotes: patientNotes,
      priorityLevel: priorityLevel,
    );
    final id = upload['id'];
    await _api.analyzeEcg(id);
    final record = await _api.getEcgRecord(id);
    return ECGRecord.fromJson(record);
  }

  Future<ECGRecord> fetchRecord(int id) async {
    final json = await _api.getEcgRecord(id);
    return ECGRecord.fromJson(json);
  }

  Future<void> generateReport(int id) async {
    await _api.generateEcgReport(id);
  }
}
