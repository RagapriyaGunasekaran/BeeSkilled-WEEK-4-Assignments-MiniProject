import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';
import '../login_screen.dart';
import 'my_attendance_screen.dart';

class StudentDashboard extends StatefulWidget {
  final User student;
  const StudentDashboard({super.key, required this.student});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  bool   _isMarkedToday  = false;
  bool   _isLoading      = true;
  bool   _isMarking      = false;
  int    _totalPresent   = 0;
  double _percentage     = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ─── Data ─────────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final results = await Future.wait([
      DatabaseHelper.instance.isAttendanceMarkedToday(widget.student.id!),
      DatabaseHelper.instance.getTotalPresent(widget.student.id!),
      DatabaseHelper.instance.getAttendancePercentage(widget.student.id!),
    ]);

    if (!mounted) return;
    setState(() {
      _isMarkedToday = results[0] as bool;
      _totalPresent  = results[1] as int;
      _percentage    = results[2] as double;
      _isLoading     = false;
    });
  }

  // ─── Mark attendance ──────────────────────────────────────────────────────

  Future<void> _markAttendance() async {
    setState(() => _isMarking = true);

    final success = await DatabaseHelper.instance
        .markAttendance(widget.student.id!);

    if (!mounted) return;
    setState(() => _isMarking = false);

    if (success) {
      setState(() {
        _isMarkedToday = true;
        _totalPresent++;
      });
      _showSuccessSheet();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Attendance already marked for today'),
          backgroundColor: AppColors.slateBlue,
          behavior:        SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
    }

    // Reload percentage after marking
    final pct = await DatabaseHelper.instance
        .getAttendancePercentage(widget.student.id!);
    if (mounted) setState(() => _percentage = pct);
  }

  // ─── Success bottom sheet ─────────────────────────────────────────────────

  void _showSuccessSheet() {
    showModalBottomSheet(
      context:       context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding:    const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color:        AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width:        40,
              height:       4,
              decoration:   BoxDecoration(
                color:        AppColors.dustyRose,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Success icon
            Container(
              width:      80,
              height:     80,
              decoration: BoxDecoration(
                color:        AppColors.success.withOpacity(0.1),
                shape:        BoxShape.circle,
                border: Border.all(
                    color: AppColors.success.withOpacity(0.4),
                    width: 2),
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 16),

            const Text(
              'Attendance marked!',
              style: TextStyle(
                color:      AppColors.deepSea,
                fontSize:   20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'Your attendance for ${_formattedToday()} has been\nrecorded successfully.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.slateBlue, fontSize: 14),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width:  double.infinity,
              height: 50,
              child:  ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Great!'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blushWhite,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepSea),
            )
          : RefreshIndicator(
              color:     AppColors.deepSea,
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child:   Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildStatsRow(),
                    const SizedBox(height: 16),
                    _buildProgressCard(),
                    const SizedBox(height: 16),
                    _buildMarkCard(),
                    const SizedBox(height: 16),
                    _buildViewRecordsButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('My Dashboard'),
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          tooltip:   'Logout',
          icon:      const Icon(Icons.logout_rounded),
          onPressed: _logout,
        ),
      ],
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color:   AppColors.deepSea,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Row(
        children: [
          CircleAvatar(
            radius:          28,
            backgroundColor: AppColors.pinkLady,
            child: Text(
              widget.student.name[0].toUpperCase(),
              style: const TextStyle(
                color:      AppColors.deepSea,
                fontSize:   22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${widget.student.name.split(' ').first}!',
                  style: const TextStyle(
                    color:      AppColors.pinkLady,
                    fontSize:   20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formattedToday(),
                  style: TextStyle(
                    color:    AppColors.pinkLady.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Today's status badge
          Container(
            padding:    const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:        _isMarkedToday
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.pinkLady.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isMarkedToday
                    ? AppColors.success.withOpacity(0.5)
                    : AppColors.pinkLady.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isMarkedToday
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: _isMarkedToday
                      ? AppColors.success
                      : AppColors.pinkLady,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  _isMarkedToday ? 'Present' : 'Not yet',
                  style: TextStyle(
                    color: _isMarkedToday
                        ? AppColors.success
                        : AppColors.pinkLady,
                    fontSize:   12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats row ────────────────────────────────────────────────────────────

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _statCard(
            icon:  Icons.check_circle_outline_rounded,
            value: '$_totalPresent',
            label: 'Days present',
            color: AppColors.success,
          ),
          const SizedBox(width: 12),
          _statCard(
            icon:  Icons.percent_rounded,
            value: '${_percentage.toStringAsFixed(1)}%',
            label: 'Attendance',
            color: _percentage >= 75
                ? AppColors.success
                : _percentage >= 50
                    ? AppColors.warning
                    : AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String   value,
    required String   label,
    required Color    color,
  }) {
    return Expanded(
      child: Container(
        padding:    const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(color: AppColors.dustyRose),
        ),
        child: Row(
          children: [
            Container(
              padding:    const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:        color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        color:      color,
                        fontSize:   18,
                        fontWeight: FontWeight.w700)),
                Text(label,
                    style: const TextStyle(
                        color:    AppColors.slateBlue,
                        fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Progress card ────────────────────────────────────────────────────────

  Widget _buildProgressCard() {
    final pct   = _percentage.clamp(0.0, 100.0);
    final color = pct >= 75
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      margin:  const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.dustyRose),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Attendance rate',
                  style: TextStyle(
                      color:      AppColors.deepSea,
                      fontSize:   14,
                      fontWeight: FontWeight.w600)),
              Text('${pct.toStringAsFixed(1)}%',
                  style: TextStyle(
                      color:      color,
                      fontSize:   14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value:           pct / 100,
              minHeight:       8,
              backgroundColor: AppColors.dustyRose,
              valueColor:      AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            pct >= 75
                ? 'Excellent! Keep maintaining your attendance.'
                : pct >= 50
                    ? 'Try to attend more classes.'
                    : 'Your attendance is low. Please improve.',
            style: TextStyle(
                color:     color,
                fontSize:  12,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  // ─── Mark attendance card ─────────────────────────────────────────────────

  Widget _buildMarkCard() {
    return Container(
      margin:  const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        _isMarkedToday
            ? AppColors.success.withOpacity(0.05)
            : AppColors.deepSea,
        borderRadius: BorderRadius.circular(20),
        border: _isMarkedToday
            ? Border.all(color: AppColors.success.withOpacity(0.4))
            : null,
      ),
      child: _isMarkedToday
          ? _alreadyMarkedContent()
          : _markNowContent(),
    );
  }

  Widget _markNowContent() {
    return Column(
      children: [
        const Icon(Icons.fingerprint_rounded,
            color: AppColors.pinkLady, size: 48),
        const SizedBox(height: 12),
        const Text(
          'Mark today\'s attendance',
          style: TextStyle(
            color:      AppColors.pinkLady,
            fontSize:   18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _formattedToday(),
          style: TextStyle(
              color:    AppColors.pinkLady.withOpacity(0.7),
              fontSize: 13),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width:  double.infinity,
          height: 52,
          child:  ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pinkLady,
              foregroundColor: AppColors.deepSea,
            ),
            onPressed: _isMarking ? null : _markAttendance,
            icon: _isMarking
                ? const SizedBox(
                    width:  18,
                    height: 18,
                    child:  CircularProgressIndicator(
                        strokeWidth: 2,
                        color:       AppColors.deepSea),
                  )
                : const Icon(Icons.how_to_reg_rounded),
            label: Text(
                _isMarking ? 'Marking...' : 'Mark present',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget _alreadyMarkedContent() {
    return Row(
      children: [
        Container(
          padding:    const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:        AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.verified_rounded,
              color: AppColors.success, size: 32),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Already marked!',
                style: TextStyle(
                  color:      AppColors.deepSea,
                  fontSize:   16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Attendance for ${_formattedToday()} is recorded.',
                style: const TextStyle(
                    color: AppColors.slateBlue, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── View records button ──────────────────────────────────────────────────

  Widget _buildViewRecordsButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepSea,
          side:   const BorderSide(color: AppColors.deepSea),
          minimumSize:     const Size(double.infinity, 52),
          shape:  RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                MyAttendanceScreen(student: widget.student),
          ),
        ),
        icon:  const Icon(Icons.history_rounded),
        label: const Text('View my attendance history',
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: 15)),
      ),
    );
  }

  // ─── Helper ───────────────────────────────────────────────────────────────

  String _formattedToday() {
    final now     = DateTime.now();
    const months  = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const weekdays = [
      '', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
    ];
    return '${weekdays[now.weekday]}, ${now.day} ${months[now.month]} ${now.year}';
  }
}