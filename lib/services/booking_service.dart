import '../../core/network/api_client.dart';
import 'api_constants.dart';

/// BookingService — خدمة الحجوزات
/// تستخدم ApiClient المركزي — الـ user_id يُضاف تلقائياً من AuthInterceptor
/// كل مستخدم يرى حجوزاته فقط
class BookingService {
  static final _api = ApiClient();

  /// جلب حجوزات المستخدم الحالي
  /// الـ user_id يُضاف تلقائياً من الـ interceptor
  static Future<List<dynamic>?> getUserBookings(int userId) async {
    try {
      final response = await _api.get(
        ApiConstants.bookingsEndpoint,
        queryParameters: {'user_id': userId},
      );

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is List) {
          return response.data;
        } else if (response.data is Map &&
            response.data.containsKey('bookings')) {
          return response.data['bookings'];
        }
        return [];
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Get User Bookings error: $e');
      return null;
    }
  }

  /// إنشاء حجز جديد — user_id يُضاف تلقائياً
  static Future<bool> createBooking(int userId, Map<String, dynamic> doctor,
      String date, String time, String note) async {
    try {
      final response = await _api.post(
        ApiConstants.bookingsEndpoint,
        data: {
          "user_id": userId,
          "doctor": doctor,
          "bookedDate": date,
          "bookedTime": time,
          "note": note,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Create Booking error: $e');
      return false;
    }
  }

  /// تحديث حالة الحجز
  static Future<bool> updateBookingStatus(int bookingId, String status,
      {String? alternativeTime}) async {
    try {
      final data = <String, dynamic>{
        "booking_id": bookingId,
        "status": status,
      };
      if (alternativeTime != null) {
        data["alternativeTime"] = alternativeTime;
      }

      final response = await _api.post(
        '${ApiConstants.bookingsEndpoint}?action=update_status',
        data: data,
      );

      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Update Booking error: $e');
      return false;
    }
  }
}
