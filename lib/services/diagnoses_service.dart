import '../../core/network/api_client.dart';
import 'api_constants.dart';

/// DiagnosesService — خدمة التشخيصات
/// تستخدم ApiClient المركزي
class DiagnosesService {
  static final _api = ApiClient();

  /// حفظ تشخيص جديد
  static Future<bool> saveDiagnosis(
      int userId, String conditionName, int matchPercentage, String symptoms) async {
    try {
      final response = await _api.post(
        ApiConstants.diagnosesEndpoint,
        data: {
          "user_id": userId,
          "condition_name": conditionName,
          "match_percentage": matchPercentage,
          "symptoms": symptoms,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Save Diagnosis error: $e');
      return false;
    }
  }

  /// جلب سجل التشخيصات للمستخدم الحالي
  static Future<List<dynamic>?> getUserHistory(int userId) async {
    try {
      final response = await _api.get(
        ApiConstants.diagnosesEndpoint,
        queryParameters: {'user_id': userId},
      );

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is List) {
          return response.data;
        } else if (response.data is Map &&
            response.data.containsKey('history')) {
          return response.data['history'];
        }
        return [];
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Get User History error: $e');
      return null;
    }
  }
}
