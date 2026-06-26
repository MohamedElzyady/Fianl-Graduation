import '../../core/network/api_client.dart';
import 'api_constants.dart';

/// NotificationService — خدمة الإشعارات
/// تستخدم ApiClient المركزي
class NotificationService {
  static final _api = ApiClient();

  /// جلب إشعارات المستخدم الحالي
  static Future<List<dynamic>?> getNotifications(int userId) async {
    try {
      final response = await _api.get(
        ApiConstants.notificationsEndpoint,
        queryParameters: {'user_id': userId},
      );
      if (response.statusCode == 200 && response.data != null) {
        if (response.data is List) {
          return response.data;
        } else if (response.data is Map &&
            response.data.containsKey('notifications')) {
          return response.data['notifications'];
        }
        return [];
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Get Notifications error: $e');
      return null;
    }
  }

  /// تعليم إشعار كمقروء
  static Future<bool> markAsRead(int notificationId) async {
    try {
      final response = await _api.post(
        '${ApiConstants.notificationsEndpoint}?action=mark_read',
        data: {"id": notificationId},
      );

      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Mark Notification Read error: $e');
      return false;
    }
  }
}
