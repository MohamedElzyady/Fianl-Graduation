import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/responsive_utils.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../services/booking_service.dart';
import '../../core/storage/session_manager.dart';
import 'doctor_home.dart';
import 'smart_assistant.dart';

class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  int _currentIndex = 2; // Start on الرئيسية (center)

  final List<Widget> _pages = [
    // حسابي — صفحة الحساب مع Logout
    const _AccountScreen(),
    // مواعيدي
    const _AppointmentsScreen(),
    // الرئيسية
    const DoctorHome(),
    // المساعد الذكي
    const SmartAssistant(),
    // الفحص الطبي
    const _ExamRedirect(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: CurvedNavigationBar(
          index: _currentIndex,
          height: 65,
          backgroundColor: const Color(0xFFF0F4FF),
          color: Colors.white,
          buttonBackgroundColor: const Color(0xFF2563EB),
          animationDuration: const Duration(milliseconds: 350),
          animationCurve: Curves.easeInOut,
          items: [
            _buildNavIcon(Icons.person_outline, 'حسابي', 0),
            _buildNavIcon(Icons.calendar_month_outlined, 'مواعيدي', 1),
            _buildNavIcon(Icons.home_rounded, 'الرئيسية', 2),
            _buildNavIcon(Icons.auto_awesome, 'المساعد', 3),
            _buildNavIcon(Icons.monitor_heart_outlined, 'الفحص', 4),
          ],
          onTap: (index) {
            if (index == 4) {
              // الفحص الطبي — navigate away
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/step1',
                (route) => false,
              );
              return;
            }
            setState(() => _currentIndex = index);
          },
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, String label, int index) {
    final isActive = _currentIndex == index;
    return Icon(
      icon,
      size: isActive ? 28 : 24,
      color: isActive ? Colors.white : Colors.grey[400],
    );
  }
}

// ============================================================
// Screen: حسابي — يعرض بيانات المستخدم + زر Logout
// ============================================================
class _AccountScreen extends StatefulWidget {
  const _AccountScreen();

  @override
  State<_AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<_AccountScreen> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await SessionManager.getCurrentUser();
    if (mounted) {
      setState(() => _user = user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = _user?['name'] ?? 'المستخدم';
    final userEmail = _user?['email'] ?? '';
    final userRole = _user?['role'] ?? 'user';
    // ignore: unused_local_variable
    final avatarIndex = _user?['avatarImg'] ?? 1;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // عند Logout — التوجه لشاشة Login
        if (state is AuthUnauthenticated) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF0F4FF),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // صورة المستخدم
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: Colors.blue[50],
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // اسم المستخدم
                  Text(
                    userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // البريد الإلكتروني
                  Text(
                    userEmail,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // نوع الحساب
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      userRole == 'admin' ? 'مدير' : 'مستخدم',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // قائمة الإعدادات
                  _buildSettingsCard([
                    _SettingsItem(
                      icon: Icons.person_outline,
                      title: 'الملف الشخصي',
                      subtitle: 'تعديل بيانات الحساب',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.notifications_outlined,
                      title: 'الإشعارات',
                      subtitle: 'إدارة الإشعارات',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.lock_outline,
                      title: 'الأمان',
                      subtitle: 'تغيير كلمة المرور',
                      onTap: () {},
                    ),
                  ]),

                  const SizedBox(height: 16),

                  _buildSettingsCard([
                    _SettingsItem(
                      icon: Icons.help_outline,
                      title: 'المساعدة',
                      subtitle: 'الأسئلة الشائعة والدعم',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.info_outline,
                      title: 'عن التطبيق',
                      subtitle: 'الإصدار 1.0.0',
                      onTap: () {},
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // زر تسجيل الخروج
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // تأكيد Logout
                        showDialog(
                          context: context,
                          builder: (ctx) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              title: const Text(
                                'تسجيل الخروج',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              content: const Text(
                                'هل أنت متأكد من تسجيل الخروج؟',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(
                                    'إلغاء',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    // استدعاء Logout من AuthCubit
                                    context.read<AuthCubit>().logout();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[600],
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('تسجيل الخروج'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text(
                        'تسجيل الخروج',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[50],
                        foregroundColor: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<_SettingsItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                onTap: item.onTap,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.icon,
                    color: Colors.blue[600],
                    size: 22,
                  ),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  item.subtitle,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_left,
                  color: Colors.grey[400],
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
              ),
              if (index < items.length - 1)
                Divider(height: 1, indent: 70, color: Colors.grey[100]),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SettingsItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

// ============================================================
// Screen: مواعيدي
// ============================================================
class _AppointmentsScreen extends StatefulWidget {
  const _AppointmentsScreen();

  @override
  State<_AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<_AppointmentsScreen> {
  bool _isLoading = true;
  List<dynamic> _bookings = [];
  String _activeTab = 'الكل';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    // جلب userId من SessionManager بدلاً من AuthService
    final userId = await SessionManager.getUserId();
    if (userId == null) return;

    final bookings = await BookingService.getUserBookings(userId);
    if (mounted) {
      setState(() {
        _bookings = bookings ?? [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final basePadding = context.basePadding;

    List<dynamic> filteredBookings = _bookings.map((b) {
      // Map API status to Arabic labels
      final rawStatus = b['status']?.toString().toLowerCase() ?? 'pending';
      String arabicStatus = 'قادم';
      // ignore: curly_braces_in_flow_control_structures
      if (rawStatus == 'cancelled' || rawStatus == 'rejected') arabicStatus = 'ملغي';
      // ignore: curly_braces_in_flow_control_structures
      else if (rawStatus == 'completed' || rawStatus == 'done') arabicStatus = 'سابق';
      // ignore: curly_braces_in_flow_control_structures
      else if (rawStatus == 'confirmed') arabicStatus = 'مؤكد';
      
      return {
        ...b as Map<String, dynamic>,
        'display_status': arabicStatus,
      };
    }).toList();

    if (_activeTab == 'القادمة') {
      filteredBookings = filteredBookings.where((b) => b['display_status'] == 'قادم' || b['display_status'] == 'مؤكد').toList();
    } else if (_activeTab == 'السابقة') {
      filteredBookings = filteredBookings.where((b) => b['display_status'] == 'سابق' || b['display_status'] == 'ملغي').toList();
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.responsive<double>(
                  mobile: double.infinity,
                  tablet: 750,
                  desktop: 900,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(basePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.arrow_forward, color: Colors.black87),
                        const SizedBox(width: 16),
                        const Text(
                          'مواعيدي',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Filter tabs
                    Row(
                      children: [
                        _buildTab('الكل (${_bookings.length})', _activeTab == 'الكل'),
                        const SizedBox(width: 8),
                        _buildTab('القادمة', _activeTab == 'القادمة'),
                        const SizedBox(width: 8),
                        _buildTab('السابقة', _activeTab == 'السابقة'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Content
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _fetchBookings,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : filteredBookings.isEmpty
                                ? ListView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height: MediaQuery.of(context).size.height * 0.5,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(28),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.calendar_month_outlined,
                                                  size: 52,
                                                  color: Colors.grey[300],
                                                ),
                                              ),
                                              const SizedBox(height: 24),
                                              const Text(
                                                'لا توجد مواعيد',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'لم نجد أي مواعيد لهذه الفئة.\nابحث عن طبيبك المفضل وابدأ رحلة العلاج.',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: Colors.grey[500],
                                                  fontSize: 14,
                                                  height: 1.6,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    itemCount: filteredBookings.length,
                                    itemBuilder: (context, index) {
                                      final b = filteredBookings[index];
                                      final docName = b['doctor_name'] ?? 'طبيب غير معروف';
                                      final docRole = b['doctor_role'] ?? 'تخصص غير معروف';
                                      final date = b['bookedDate'] ?? '';
                                      final time = b['bookedTime'] ?? '';
                                      final status = b['display_status'] ?? 'قادم';
  
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 16),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.05),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: Colors.blue[50],
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              child: Icon(
                                                Icons.calendar_month,
                                                color: Colors.blue[600],
                                                size: 32,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                  docName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  docRole,
                                                  style: TextStyle(
                                                    color: Colors.grey[500],
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Icon(Icons.access_time, size: 14, color: Colors.blue[600]),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '$date - $time',
                                                      style: TextStyle(
                                                        color: Colors.blue[700],
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: (status == 'قادم' || status == 'مؤكد') ? Colors.green[50] : Colors.grey[100],
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                color: (status == 'قادم' || status == 'مؤكد') ? Colors.green[700] : Colors.grey[600],
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        setState(() {
          // ignore: curly_braces_in_flow_control_structures
          if (label.contains('الكل')) _activeTab = 'الكل';
          // ignore: curly_braces_in_flow_control_structures
          else if (label.contains('القادمة')) _activeTab = 'القادمة';
          // ignore: curly_braces_in_flow_control_structures
          else if (label.contains('السابقة')) _activeTab = 'السابقة';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? const Color(0xFF2563EB) : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// Redirect: الفحص الطبي — This will never actually render because we navigate away
class _ExamRedirect extends StatelessWidget {
  const _ExamRedirect();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
