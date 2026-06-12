import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/attendance.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(AppConstants.dbName);
    return _database!;
  }

  // ─── Init ────────────────────────────────────────────────────────────────

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, fileName);

    return await openDatabase(
      path,
      version:  AppConstants.dbVersion,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableUsers} (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        username TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL,
        role     TEXT    NOT NULL
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableAttendance} (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        date       TEXT    NOT NULL,
        status     TEXT    NOT NULL DEFAULT 'present',
        FOREIGN KEY (student_id) REFERENCES ${AppConstants.tableUsers}(id)
          ON DELETE CASCADE,
        UNIQUE (student_id, date)
      )
    ''');

    // Seed admin account
    await db.insert(AppConstants.tableUsers, {
      'name':     'Administrator',
      'username': AppConstants.adminUsername,
      'password': AppConstants.adminPassword,
      'role':     AppConstants.roleAdmin,
    });
  }

  // ─── Auth ────────────────────────────────────────────────────────────────

  /// Returns the matching User or null if credentials are wrong
  Future<User?> loginUser(String username, String password) async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableUsers,
      where:     'username = ? AND password = ?',
      whereArgs: [username, password],
      limit:     1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  // ─── Student CRUD ────────────────────────────────────────────────────────

  /// Insert a new student — returns the new row id
  Future<int> addStudent(User student) async {
    final db = await database;
    try {
      return await db.insert(
        AppConstants.tableUsers,
        student.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } catch (e) {
      // username already exists
      return -1;
    }
  }

  /// Fetch all students (excludes admin)
  Future<List<User>> getAllStudents() async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableUsers,
      where:   'role = ?',
      whereArgs: [AppConstants.roleStudent],
      orderBy: 'name ASC',
    );
    return rows.map((r) => User.fromMap(r)).toList();
  }

  /// Fetch a single student by id
  Future<User?> getStudentById(int id) async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableUsers,
      where:     'id = ?',
      whereArgs: [id],
      limit:     1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  /// Delete a student and all their attendance records (CASCADE handles it)
  Future<int> deleteStudent(int studentId) async {
    final db = await database;
    return await db.delete(
      AppConstants.tableUsers,
      where:     'id = ? AND role = ?',
      whereArgs: [studentId, AppConstants.roleStudent],
    );
  }

  // ─── Attendance ──────────────────────────────────────────────────────────

  /// Mark attendance for today — returns true if successful, false if already marked
  Future<bool> markAttendance(int studentId) async {
    final db    = await database;
    final today = _today();
    try {
      await db.insert(
        AppConstants.tableAttendance,
        {
          'student_id': studentId,
          'date':       today,
          'status':     'present',
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return true;
    } catch (e) {
      // UNIQUE(student_id, date) constraint hit — already marked
      return false;
    }
  }

  /// Check if a student has already marked attendance today
  Future<bool> isAttendanceMarkedToday(int studentId) async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableAttendance,
      where:     'student_id = ? AND date = ?',
      whereArgs: [studentId, _today()],
      limit:     1,
    );
    return rows.isNotEmpty;
  }

  /// All attendance records for a specific student (newest first)
  Future<List<Attendance>> getAttendanceByStudent(int studentId) async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableAttendance,
      where:     'student_id = ?',
      whereArgs: [studentId],
      orderBy:   'date DESC',
    );
    return rows.map((r) => Attendance.fromMap(r)).toList();
  }

  /// All attendance records for ALL students on a specific date
  Future<List<Attendance>> getAttendanceByDate(String date) async {
    final db   = await database;
    final rows = await db.query(
      AppConstants.tableAttendance,
      where:     'date = ?',
      whereArgs: [date],
    );
    return rows.map((r) => Attendance.fromMap(r)).toList();
  }

  /// Total present days for a student
  Future<int> getTotalPresent(int studentId) async {
    final db     = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableAttendance} '
      'WHERE student_id = ? AND status = ?',
      [studentId, 'present'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Attendance percentage for a student
  /// (present days / total school days recorded globally)
  Future<double> getAttendancePercentage(int studentId) async {
    final db = await database;

    // Total unique dates ever recorded (global school days)
    final totalResult = await db.rawQuery(
      'SELECT COUNT(DISTINCT date) as count FROM ${AppConstants.tableAttendance}',
    );
    final totalDays = Sqflite.firstIntValue(totalResult) ?? 0;
    if (totalDays == 0) return 0.0;

    final presentDays = await getTotalPresent(studentId);
    return (presentDays / totalDays) * 100;
  }

  // ─── Helper ──────────────────────────────────────────────────────────────

  String _today() {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  /// Close the database (call when app disposes)
  Future close() async {
    final db = await database;
    db.close();
  }
}