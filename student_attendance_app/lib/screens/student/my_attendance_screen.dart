import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/attendance.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';

class MyAttendanceScreen extends StatefulWidget {
  final User student;
  const MyAttendanceScreen({super.key, required this.student});

  @override
  State<MyAttendanceScreen> createState() => _MyAttendanceScreenState();
}

class _MyAttendanceScreenState extends State<MyAttendanceScreen> {
  List<Attendance> _records      = [];
  bool             _isLoading    = true;
  int              _totalPresent = 0;
  double           _percentage   = 0.0;

  // Filter
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Present', 'Absent'];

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
      DatabaseHelper.instance.getTotalPresent(widget.student.id!),
      DatabaseHelper.instance.getAttendancePercentage(widget.student.id!),
    ]);

    if (!mounted) return;
    setState(() {
      _records      = results[0] as List<Attendance>;
      _totalPresent = results[1] as int;
      _percentage   = results[2] as double;
      _isLoading    = false;
    });
  }

  List<Attendance> get _filtered {
    switch (_selectedFilter) {
      case 'Present':
        return _records.where((r) => r.isPresent).toList();
      case 'Absent':
        return _records.where((r) => !r.isPresent).toList();
      default:
        return _records;
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blushWhite,
      appBar: AppBar(
        title: const Text('My attendance'),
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
                  SliverToBoxAdapter(child: _buildSummaryHeader()),
                  SliverToBoxAdapter(child: _buildMonthlyBreakdown()),
                  SliverToBoxAdapter(child: _buildFilterRow()),
                  SliverToBoxAdapter(child: _buildRecordCount()),
                  _filtered.isEmpty
                      ? SliverToBoxAdapter(child: _buildEmptyState())
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _recordTile(_filtered[i]),
                            childCount: _filtered.length,
                          ),
                        ),
                  const SliverToBoxAdapter(
                      child: SizedBox(height: 40)),
                ],
              ),
            ),
    );
  }

  // ─── Summary header ───────────────────────────────────────────────────────

  Widget _buildSummaryHeader() {
    final pct   = _percentage.clamp(0.0, 100.0);
    final color = pct >= 75
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;
    final absentDays = _records.length - _totalPresent;

    return Container(
      color:   AppColors.deepSea,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        children: [
          // Circular % indicator
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width:  110,
                height: 110,
                child:  CircularProgressIndicator(
                  value:           pct / 100,
                  strokeWidth:     10,
                  backgroundColor: AppColors.pinkLady.withOpacity(0.2),
                  valueColor:      AlwaysStoppedAnimation<Color>(
                      AppColors.pinkLady),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${pct.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color:      AppColors.pinkLady,
                      fontSize:   22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'overall',
                    style: TextStyle(
                        color:    AppColors.pinkLady,
                        fontSize: 11),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Stats row under circle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _headerStat('$_totalPresent', 'Present',
                  AppColors.success),
              _divider(),
              _headerStat('$absentDays', 'Absent',
                  AppColors.error),
              _divider(),
              _headerStat('${_records.length}', 'Total',
                  AppColors.pinkLady),
            ],
          ),

          const SizedBox(height: 16),

          // Status pill
          Container(
            padding:    const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color:        color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border:       Border.all(color: color.withOpacity(0.4)),
            ),
            child: Text(
              pct >= 75
                  ? 'Excellent attendance!'
                  : pct >= 50
                      ? 'Attendance needs improvement'
                      : 'Low attendance — please improve',
              style: TextStyle(
                  color:      color,
                  fontSize:   13,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color:      color,
                fontSize:   22,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                color:    color.withOpacity(0.8),
                fontSize: 12)),
      ],
    );
  }

  Widget _divider() {
    return Container(
        height: 36,
        width:  1,
        color:  AppColors.pinkLady.withOpacity(0.2));
  }

  // ─── Monthly breakdown ────────────────────────────────────────────────────

  Widget _buildMonthlyBreakdown() {
    if (_records.isEmpty) return const SizedBox.shrink();

    // Group records by "yyyy-MM"
    final Map<String, int> monthCount = {};
    for (final r in _records) {
      if (!r.isPresent) continue;
      final key = r.date.substring(0, 7); // "2026-06"
      monthCount[key] = (monthCount[key] ?? 0) + 1;
    }

    if (monthCount.isEmpty) return const SizedBox.shrink();

    final sortedKeys = monthCount.keys.toList()..sort();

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
          const Text(
            'Month-wise summary',
            style: TextStyle(
              color:      AppColors.deepSea,
              fontSize:   14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...sortedKeys.map((key) {
            final count    = monthCount[key]!;
            final label    = _monthLabel(key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(label,
                        style: const TextStyle(
                            color:    AppColors.slateBlue,
                            fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value:           count / 31,
                        minHeight:       8,
                        backgroundColor: AppColors.dustyRose,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.deepSea),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('$count days',
                      style: const TextStyle(
                          color:      AppColors.deepSea,
                          fontSize:   12,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Filter row ───────────────────────────────────────────────────────────

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: _filters.map((f) {
          final isSelected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.deepSea
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.deepSea
                        : AppColors.dustyRose,
                  ),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.pinkLady
                        : AppColors.slateBlue,
                    fontSize:   13,
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Record count ─────────────────────────────────────────────────────────

  Widget _buildRecordCount() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'History',
            style: const TextStyle(
              color:      AppColors.deepSea,
              fontSize:   16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${_filtered.length} records',
            style: const TextStyle(
                color: AppColors.slateBlue, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─── Record tile ──────────────────────────────────────────────────────────

  Widget _recordTile(Attendance record) {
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
        border: Border.all(
          color: isPresent
              ? AppColors.dustyRose
              : AppColors.error.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Date block
          Container(
            width:      50,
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
                Text(
                  _year(record.date),
                  style: const TextStyle(
                    color:    AppColors.slateBlue,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Weekday + full date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _weekday(record.date),
                  style: const TextStyle(
                    color:      AppColors.deepSea,
                    fontSize:   14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  record.formattedDate,
                  style: const TextStyle(
                      color:    AppColors.slateBlue,
                      fontSize: 12),
                ),
              ],
            ),
          ),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:        color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border:       Border.all(color: color.withOpacity(0.35)),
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
          const Icon(Icons.event_note_rounded,
              size: 64, color: AppColors.dustyRose),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'All'
                ? 'No records yet'
                : 'No $_selectedFilter records',
            style: const TextStyle(
                color:      AppColors.deepSea,
                fontSize:   18,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'All'
                ? 'Your attendance history will\nappear here once you start marking.'
                : 'No records found for the\nselected filter.',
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

  String _year(String date) => date.split('-')[0];

  String _weekday(String date) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return days[DateTime.parse(date).weekday - 1];
  }

  String _monthLabel(String key) {
    final parts = key.split('-');
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[int.parse(parts[1])]} ${parts[0]}';
  }
}