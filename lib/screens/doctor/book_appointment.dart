import 'package:flutter/material.dart';
import '../../components/doctor_top_nav.dart';
import '../../data/doctors.dart';
import '../../utils/responsive_utils.dart';
import '../../services/booking_service.dart';
import '../../core/storage/session_manager.dart';

class BookAppointment extends StatefulWidget {
  const BookAppointment({super.key});

  @override
  State<BookAppointment> createState() => _BookAppointmentState();
}

class _BookAppointmentState extends State<BookAppointment> {
  final List<Map<String, dynamic>> _dates = [
    {"id": 1, "day": "الأحد", "date": "21 مايو", "value": "2026-05-21"},
    {"id": 2, "day": "الإثنين", "date": "22 مايو", "value": "2026-05-22"},
    {"id": 3, "day": "الثلاثاء", "date": "23 مايو", "value": "2026-05-23"},
    {"id": 4, "day": "الأربعاء", "date": "24 مايو", "value": "2026-05-24"},
    {"id": 5, "day": "الخميس", "date": "25 مايو", "value": "2026-05-25"},
  ];

  final List<String> _times = [
    "09:00 ص",
    "09:30 ص",
    "10:00 ص",
    "10:30 ص",
    "11:00 ص",
    "12:00 م",
    "01:00 م",
    "02:00 م",
    "02:30 م",
    "03:00 م",
    "04:00 م",
    "05:00 م",
  ];

  int _selectedDateId = 1;
  String _selectedTime = "";
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final doctor = args?['doctor'] as Map<String, dynamic>? ?? DOCTORS[0];

    final basePadding = context.basePadding;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        body: Column(
          children: [
            const DoctorTopNav(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.responsive<double>(
                      mobile: double.infinity,
                      tablet: 750,
                      desktop: 900,
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(basePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Header
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.black87,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'حجز موعد',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Doctor Info Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: AssetImage(
                              'assets/images/doc_${doctor['img']}.jpg',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        doctor['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${doctor['rating']}',
                                          style: const TextStyle(
                                            color: Colors.amber,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  doctor['role'],
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${(doctor['rate'] as double).toInt()} ج.م — سعر الكشف',
                                  style: TextStyle(
                                    color: Colors.blue[600],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Choose Date
                    const Text(
                      'اختر اليوم',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _dates.length,
                        itemBuilder: (context, index) {
                          final d = _dates[index];
                          final isActive = d['id'] == _selectedDateId;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedDateId = d['id']),
                            child: Container(
                              width: 90,
                              margin: const EdgeInsets.only(left: 10),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0xFF2563EB)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isActive
                                      ? const Color(0xFF2563EB)
                                      : Colors.grey[200]!,
                                ),
                                boxShadow: isActive
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF2563EB,
                                          ).withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    d['day'],
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.white
                                          : Colors.grey[700],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    d['date'],
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.white.withValues(alpha: 0.8)
                                          : Colors.grey[400],
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Choose Time
                    const Text(
                      'اختر الوقت',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _times.map((t) {
                        final isActive = t == _selectedTime;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedTime = t),
                          child: Container(
                            width:
                                (MediaQuery.of(context).size.width - 48 - 20) /
                                3,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFF2563EB)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isActive
                                    ? const Color(0xFF2563EB)
                                    : Colors.grey[200]!,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              t,
                              style: TextStyle(
                                color: isActive
                                    ? Colors.white
                                    : Colors.grey[700],
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),

                    // Summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue[100]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ملخص الحجز',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildSummaryRow(
                            'اليوم:',
                            '${_dates.firstWhere((d) => d['id'] == _selectedDateId)['day']} — ${_dates.firstWhere((d) => d['id'] == _selectedDateId)['date']}',
                          ),
                          const SizedBox(height: 6),
                          _buildSummaryRow(
                            'الوقت:',
                            _selectedTime.isEmpty
                                ? 'لم يتم الاختيار بعد'
                                : _selectedTime,
                          ),
                          const SizedBox(height: 6),
                          _buildSummaryRow(
                            'الطبيب:',
                            doctor['name'],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),

        // Confirm Button
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: ElevatedButton(
              onPressed: _selectedTime.isEmpty || _isLoading
                  ? null
                  : () async {
                      setState(() => _isLoading = true);
                      
                      final selectedDate = _dates.firstWhere(
                        (d) => d['id'] == _selectedDateId,
                      );
                      final String fullDate = '${selectedDate['day']} ${selectedDate['date']}';
                      
                      final scaffoldMessenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);

                      // جلب userId من SessionManager
                      final userId = await SessionManager.getUserId();
                      
                      // ======= DEBUG INFO =======
                      if (userId == null || userId == 0) {
                        if (mounted) {
                          scaffoldMessenger.showSnackBar(
                            SnackBar(content: Text('خطأ: رقم المستخدم $userId (يجب تسجيل الدخول مرة أخرى)')),
                          );
                          setState(() => _isLoading = false);
                        }
                        return;
                      }
                      
                      if (doctor['id'] == null) {
                        if (mounted) {
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(content: Text('خطأ: بيانات الطبيب غير مكتملة (رقم الطبيب مفقود)')),
                          );
                          setState(() => _isLoading = false);
                        }
                        return;
                      }
                      // ==========================

                      final success = await BookingService.createBooking(
                        userId, 
                        doctor, 
                        fullDate, 
                        _selectedTime, 
                        "لا يوجد"
                      );
                      
                      if (mounted) {
                        setState(() => _isLoading = false);
                        if (success) {
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(content: Text('تم الحجز بنجاح'), backgroundColor: Colors.green),
                          );
                          navigator.pushNamed(
                            '/doctor/profile',
                            arguments: {
                              'doctor': doctor,
                              'bookedDate': fullDate,
                              'bookedTime': _selectedTime,
                            },
                          );
                        } else {
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(content: Text('فشل الحجز، يرجى المحاولة لاحقاً'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                disabledForegroundColor: Colors.grey[500],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
                minimumSize: const Size(double.infinity, 56),
              ),
              child: _isLoading 
                ? const SizedBox(
                    height: 24, 
                    width: 24, 
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                  )
                : const Text(
                    'تأكيد الحجز الآن',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
