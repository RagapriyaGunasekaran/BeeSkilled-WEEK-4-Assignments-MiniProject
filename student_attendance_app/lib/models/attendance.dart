class Attendance {
  final int?   id;
  final int    studentId;
  final String date;    // stored as "yyyy-MM-dd"
  final String status;  // 'present' | 'absent'

  Attendance({
    this.id,
    required this.studentId,
    required this.date,
    this.status = 'present',
  });

  Map<String, dynamic> toMap() => {
    'id':         id,
    'student_id': studentId,
    'date':       date,
    'status':     status,
  };

  factory Attendance.fromMap(Map<String, dynamic> map) => Attendance(
    id:        map['id'],
    studentId: map['student_id'],
    date:      map['date'],
    status:    map['status'],
  );

  /// Returns date as a DateTime object
  DateTime get dateTime => DateTime.parse(date);

  /// Formatted for display e.g. "06 Jun 2026"
  String get formattedDate {
    final d = dateTime;
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month]} ${d.year}';
  }

  bool get isPresent => status == 'present';

  @override
  String toString() =>
      'Attendance(id: $id, studentId: $studentId, date: $date, status: $status)';
}