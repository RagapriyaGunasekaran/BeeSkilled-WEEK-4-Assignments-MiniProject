import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/attendance.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';

class ViewAttendanceScreen extends StatefulWidget {
  final User student;
  const ViewAttendanceScreen({super.key, required this.student});

  @override
  State<ViewAttendanceScreen> createState() => _ViewAttendanceScreenState();
}

class _ViewAttendanceScreenState extends State<ViewAttendanceScreen> {
  List<Attendance> _records      = [];
  bool             _isLoading    = true;
  double           _percentage   = 0.0;
  int              _totalPresent = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ─── Data ─────────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final results = await Future.wait([
      DatabaseHelper.instance.getAttendanceByStudent(widget.student.id!),
      DatabaseHelper.instance.getAttendancePercentage(widget.student.id!),
      DatabaseHelper.instance.getTotalPresent(widget.student.id!),
    ]);

    if (!mounted) return;
    setState(() {
      _records      = results[0] as List<Attendance>;
      _percentage   = results[1] as double;
      _totalPresent = results[2] as int;
      _isLoading    = false;
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blushWhite,
      appBar: AppBar(
        title: Text(widget.student.name),
        leading: IconButton(
          icon:      const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepSea),
            )
          : RefreshIndicator(
              color:     AppColors.deepSea,
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildProfileCard()),
                  SliverToBoxAdapter(child: _buildStatsRow()),
                  SliverToBoxAdapter(child: _buildProgressBar()),
                  SliverToBoxAdapter(child: _buildSectionHeader()),
                  _records.isEmpty
                      ? SliverToBoxAdapter(child: _buildEmptyState())
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _attendanceCard(_records[i]),
                            childCount: _records.length,
                          ),
                        ),
                  const SliverToBoxAdapter(
                      child: SizedBox(height: 40)),
                ],
              ),
            ),
    );
  }

  // ─── Profile card ─────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    return Container(
      color:   AppColors.deepSea,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Row(
        children: [
          CircleAvatar(
            radius:          30,
            backgroundColor: AppColors.pinkLady,
            child: Text(
              widget.student.name[0].toUpperCase(),
              style: const TextStyle(
                color:      AppColors.deepSea,
                fontSize:   24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.student.name,
                style: const TextStyle(
                  color:      AppColors.pinkLady,
                  fontSize:   18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '@${widget.student.username}',
                style: TextStyle(
                  color:    AppColors.pinkLady.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Stats row ────────────────────────────────────────────────────────────

  Widget _buildStatsRow() {
    final totalDays = _records.length;

    return Container(
      color:   AppColors.deepSea,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          _statBox(
            value: '$_totalPresent',
            label: 'Days present',
            icon:  Icons.check_circle_outline_rounded,
            color: AppColors.success,
          ),
          const SizedBox(width: 10),
          _statBox(
            value: '${totalDays - _totalPresent}',
            label: 'Days absent',
            icon:  Icons.cancel_outlined,
            color: AppColors.error,
          ),
          const SizedBox(width: 10),
          _statBox(
            value: '$totalDays',
            label: 'Total days',
            icon:  Icons.calendar_month_rounded,
            color: AppColors.pinkLady,
          ),
        ],
      ),
    );
  }

  Widget _statBox({
    required String   value,
    required String   label,
    required IconData icon,
    required Color    color,
  }) {
    return Expanded(
      child: Container(
        padding:    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color:        color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border:       Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color:      color,
                    fontSize:   18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color:    color.withOpacity(0.8),
                    fontSize: 10)),
          ],
        ),
      ),
    );
  }

  // ─── Progress bar ─────────────────────────────────────────────────────────

  Widget _buildProgressBar() {
    final pct        = _percentage.clamp(0.0, 100.0);
    final color      = pct >= 75
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      margin:  const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                      fontWeight: FontWeight.w600,
                      fontSize:   14)),
              Container(
                padding:    const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:        color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border:       Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: TextStyle(
                      color:      color,
                      fontWeight: FontWeight.w700,
                      fontSize:   13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value:            pct / 100,
              minHeight:        10,
              backgroundColor:  AppColors.dustyRose,
              valueColor:       AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            pct >= 75
                ? 'Good attendance — keep it up!'
                : pct >= 50
                    ? 'Attendance needs improvement'
                    : 'Poor attendance — action required',
            style: TextStyle(
                color:    color,
                fontSize: 12,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  // ─── Section header ───────────────────────────────────────────────────────

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Attendance history',
            style: TextStyle(
              color:      AppColors.deepSea,
              fontSize:   16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${_records.length} records',
            style: const TextStyle(
                color: AppColors.slateBlue, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─── Attendance card ──────────────────────────────────────────────────────

  Widget _attendanceCard(Attendance record) {
    final isPresent = record.isPresent;
    final color     = isPresent ? AppColors.success : AppColors.error;
    final icon      = isPresent
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;

    return Container(
      margin:  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.dustyRose),
      ),
      child: Row(
        children: [
          // Date block
          Container(
            width:      48,
            padding:    const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color:        AppColors.blushWhite,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  _day(record.date),
                  style: const TextStyle(
                    color:      AppColors.deepSea,
                    fontSize:   18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _month(record.date),
                  style: const TextStyle(
                    color:    AppColors.slateBlue,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.formattedDate,
                  style: const TextStyle(
                    color:      AppColors.deepSea,
                    fontWeight: FontWeight.w600,
                    fontSize:   14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _weekday(record.date),
                  style: const TextStyle(
                      color:    AppColors.slateBlue,
                      fontSize: 12),
                ),
              ],
            ),
          ),

          // Status badge
          Container(
            padding:    const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:        color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border:       Border.all(color: color.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 4),
                Text(
                  isPresent ? 'Present' : 'Absent',
                  style: TextStyle(
                    color:      color,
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

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.event_busy_rounded,
              size: 64, color: AppColors.dustyRose),
          const SizedBox(height: 16),
          const Text('No records yet',
              style: TextStyle(
                  color:      AppColors.deepSea,
                  fontSize:   18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            '${widget.student.name} has not marked\nany attendance yet.',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppColors.slateBlue, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─── Date helpers ─────────────────────────────────────────────────────────

  String _day(String date) =>
      date.split('-')[2].replaceFirst(RegExp(r'^0'), '');

  String _month(String date) {
    const m = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return m[int.parse(date.split('-')[1])];
  }

  String _weekday(String date) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return days[DateTime.parse(date).weekday - 1];
  }
}