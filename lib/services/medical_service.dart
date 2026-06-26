import '../../core/network/api_client.dart';
import 'api_constants.dart';

/// MedicalService — خدمة البيانات الطبية
/// تستخدم ApiClient المركزي
class MedicalService {
  static final _api = ApiClient();

  // Fetches all medical records: organs, symptoms, conditions, mappings
  static Future<Map<String, dynamic>?> getMedicalData() async {
    try {
      final response = await _api.get(ApiConstants.medicalDataEndpoint);

      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Get Medical Data error: $e');
      return null;
    }
  }
}
