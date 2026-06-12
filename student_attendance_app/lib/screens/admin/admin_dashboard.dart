import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';
import 'add_student_screen.dart';
import 'view_attendance_screen.dart';
import '../login_screen.dart';

class AdminDashboard extends StatefulWidget {
  final User admin;
  const AdminDashboard({super.key, required this.admin});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<User> _students     = [];
  bool       _isLoading    = true;
  String     _searchQuery  = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  // ─── Data ─────────────────────────────────────────────────────────────────

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final students = await DatabaseHelper.instance.getAllStudents();
    if (mounted) setState(() {
      _students  = students;
      _isLoading = false;
    });
  }

  List<User> get _filtered {
    if (_searchQuery.isEmpty) return _students;
    return _students
        .where((s) =>
            s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            s.username.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  // ─── Delete ───────────────────────────────────────────────────────────────

  Future<void> _deleteStudent(User student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove student',
            style: TextStyle(color: AppColors.deepSea,
                fontWeight: FontWeight.w700)),
        content: Text(
          'Are you sure you want to remove ${student.name}?\n'
          'All their attendance records will also be deleted.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.slateBlue)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              minimumSize:     const Size(80, 38),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await DatabaseHelper.instance.deleteStudent(student.id!);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${student.name} removed successfully'),
          backgroundColor: AppColors.deepSea,
          behavior:        SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
      _loadStudents();
    }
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
      floatingActionButton: _buildFAB(),
      body: Column(
        children: [
          _buildStatsBar(),
          _buildSearchBar(),
          Expanded(child: _buildStudentList()),
        ],
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Admin Dashboard'),
      actions: [
        IconButton(
          tooltip:  'Logout',
          icon:     const Icon(Icons.logout_rounded),
          onPressed: _logout,
        ),
      ],
    );
  }

  // ─── Stats bar ────────────────────────────────────────────────────────────

  Widget _buildStatsBar() {
    return Container(
      color:   AppColors.deepSea,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          _statChip(
            label: 'Total students',
            value: '${_students.length}',
            icon:  Icons.groups_rounded,
          ),
          const SizedBox(width: 12),
          _statChip(
            label: "Today's date",
            value: _formattedToday(),
            icon:  Icons.calendar_today_rounded,
          ),
        ],
      ),
    );
  }

  Widget _statChip({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding:      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration:   BoxDecoration(
          color:        AppColors.pinkLady.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border:       Border.all(
              color: AppColors.pinkLady.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.pinkLady, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color:    AppColors.pinkLady.withOpacity(0.7),
                        fontSize: 11)),
                Text(value,
                    style: const TextStyle(
                        color:      AppColors.pinkLady,
                        fontSize:   15,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search bar ───────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText:    'Search by name or username...',
          prefixIcon:  const Icon(Icons.search_rounded,
              color: AppColors.slateBlue),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon:      const Icon(Icons.close_rounded,
                      color: AppColors.slateBlue),
                  onPressed: () =>
                      setState(() => _searchQuery = ''),
                )
              : null,
        ),
      ),
    );
  }

  // ─── Student list ─────────────────────────────────────────────────────────

  Widget _buildStudentList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepSea),
      );
    }

    if (_students.isEmpty) {
      return _emptyState(
        icon:    Icons.person_add_alt_1_rounded,
        title:   'No students yet',
        message: 'Tap the + button to add your first student.',
      );
    }

    if (_filtered.isEmpty) {
      return _emptyState(
        icon:    Icons.search_off_rounded,
        title:   'No results',
        message: 'No students match "$_searchQuery".',
      );
    }

    return RefreshIndicator(
      color:     AppColors.deepSea,
      onRefresh: _loadStudents,
      child: ListView.builder(
        padding:     const EdgeInsets.only(bottom: 100),
        itemCount:   _filtered.length,
        itemBuilder: (_, i) => _studentCard(_filtered[i], i),
      ),
    );
  }

  Widget _studentCard(User student, int index) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius:          22,
          backgroundColor: AppColors.pinkLady,
          child: Text(
            student.name[0].toUpperCase(),
            style: const TextStyle(
              color:      AppColors.deepSea,
              fontWeight: FontWeight.w700,
              fontSize:   16,
            ),
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(
            color:      AppColors.deepSea,
            fontWeight: FontWeight.w600,
            fontSize:   15,
          ),
        ),
        subtitle: Text(
          '@${student.username}',
          style: const TextStyle(
            color:    AppColors.slateBlue,
            fontSize: 13,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // View attendance
            IconButton(
              tooltip: 'View attendance',
              icon:    const Icon(Icons.bar_chart_rounded,
                  color: AppColors.deepSea),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ViewAttendanceScreen(student: student),
                ),
              ),
            ),
            // Delete
            IconButton(
              tooltip: 'Remove student',
              icon:    const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              onPressed: () => _deleteStudent(student),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _emptyState({
    required IconData icon,
    required String   title,
    required String   message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.dustyRose),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    color:      AppColors.deepSea,
                    fontSize:   18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.slateBlue, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // ─── FAB ──────────────────────────────────────────────────────────────────

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      backgroundColor: AppColors.deepSea,
      foregroundColor: AppColors.pinkLady,
      icon:            const Icon(Icons.person_add_rounded),
      label:           const Text('Add student',
          style: TextStyle(fontWeight: FontWeight.w600)),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddStudentScreen()),
        );
        _loadStudents(); // refresh after returning
      },
    );
  }

  // ─── Helper ───────────────────────────────────────────────────────────────

  String _formattedToday() {
    final now     = DateTime.now();
    const months  = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${now.day} ${months[now.month]}';
  }
}