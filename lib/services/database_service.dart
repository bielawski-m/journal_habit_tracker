import 'package:habit_journal_tracker/models/data_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// based largely on https://github.com/justsandip/flutter-sqflite-example
class DatabaseService {
  static final DatabaseService _databaseService = DatabaseService._internal();
  factory DatabaseService() => _databaseService;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'database.db');

    return await openDatabase(
      path,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
      version: 2,
    );
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    // change based around https://sqlite.org/foreignkeys.html
    await db.execute('''CREATE TABLE profiles(
      profile_id TEXT PRIMARY KEY, 
      name TEXT,
      is_private INTEGER, 
      created_timestamp TEXT, 
      modified_timestamp TEXT
      )''');
    await db.execute('''CREATE TABLE habits(
      habit_id TEXT PRIMARY KEY, 
      profile_id TEXT, 
      name TEXT, 
      habit_type TEXT, 
      habit_length INTEGER, 
      created_timestamp TEXT, 
      modified_timestamp TEXT, 
      FOREIGN KEY(profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
      )'''); //here, habit_length is in seconds
    await db.execute('''CREATE TABLE entries(
      entry_id TEXT PRIMARY KEY, 
      habit_id TEXT, 
      entry_date TEXT,
      entry_time_completed TEXT,
      created_timestamp TEXT, 
      modified_timestamp TEXT, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )'''); // entry_time_completed = HH:MM, entry_date = dd/mm/yyyy
    await db.execute('''CREATE TABLE habit_details(
      habit_id TEXT PRIMARY KEY, 
      in_routine INTEGER, 
      completions_goal INTEGER, 
      notifications_type TEXT, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE journal_habit_questions(
      question_id TEXT PRIMARY KEY, 
      habit_id TEXT, 
      question_text TEXT, 
      question_order INTEGER, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE journal_question_entries(
      journal_question_entry_id TEXT PRIMARY KEY,
      entry_id TEXT, 
      question_id TEXT, 
      response_text TEXT, 
      FOREIGN KEY(entry_id) REFERENCES entries(entry_id) ON DELETE CASCADE, 
      FOREIGN KEY(question_id) REFERENCES journal_habit_questions(question_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE notifications(
      notification_id TEXT PRIMARY KEY, 
      habit_id TEXT, 
      notification_type STRING,
      time_of_day INTEGER, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )'''); //here, the time_of_day is used in minutes
    await db.execute('''CREATE TABLE notification_days(
      notification_day_id TEXT PRIMARY KEY,
      notification_id TEXT,
      notification_service_id INTEGER, 
      day_of_week TEXT,
      FOREIGN KEY(notification_id) REFERENCES notifications(notification_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE percentage_habit_details(
      habit_id TEXT PRIMARY KEY, 
      percentage_out_of INTEGER,
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE percentage_habit_entries(
      entry_id TEXT PRIMARY KEY, 
      percentage_completed INTEGER,
      FOREIGN KEY(entry_id) REFERENCES entries(entry_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE profile_authentications(
      profile_id TEXT PRIMARY KEY, 
      password_hash TEXT, 
      password_salt TEXT, 
      faceid_enabled INTEGER,
      FOREIGN KEY(profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE repeating_action_entries(
      entry_id TEXT PRIMARY KEY, 
      habit_completed INTEGER,
      FOREIGN KEY(entry_id) REFERENCES entries(entry_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE routines(
      routine_id TEXT PRIMARY KEY, 
      profile_id TEXT, 
      name TEXT, 
      created_timestamp TEXT, 
      modified_timestamp TEXT,
      FOREIGN KEY(profile_id) REFERENCES profiles(profile_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE routine_tasks(
      habit_id TEXT PRIMARY KEY,
      routine_id TEXT,  
      task_order INTEGER,
      FOREIGN KEY(routine_id) REFERENCES routines(routine_id) ON DELETE CASCADE,
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE notification_id_counter(
      id INTEGER PRIMARY KEY CHECK(id = 1),
      last_allocated_id INTEGER NOT NULL
      )''');
    await db.insert('notification_id_counter', {
      'id': 1,
      'last_allocated_id': 0,
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''CREATE TABLE notification_id_counter(
        id INTEGER PRIMARY KEY CHECK(id = 1),
        last_allocated_id INTEGER NOT NULL
        )''');
      final rows = await db.rawQuery(
        'SELECT COALESCE(MAX(notification_service_id), 0) AS max_id FROM notification_days',
      );
      final max_id = Sqflite.firstIntValue(rows) ?? 0;
      await db.insert('notification_id_counter', {
        'id': 1,
        'last_allocated_id': max_id,
      });
    }
  }

  Future<int> allocateNotificationId([DatabaseExecutor? executor]) async {
    final db = executor ?? await _databaseService.database;
    await db.execute(
      'UPDATE notification_id_counter SET last_allocated_id = last_allocated_id + 1 WHERE id = 1',
    );
    final rows = await db.query(
      'notification_id_counter',
      columns: ['last_allocated_id'],
      where: 'id = 1',
    );
    return rows.first['last_allocated_id'] as int;
  }

  Future<List<Map<String, dynamic>>> getTableRowsMap(String table) async {
    final db = await _databaseService.database;
    return await db.query(table);
  }

  Future<List<T>> getTableRowsList<T extends DataModel>(
    T Function(Map<String, dynamic>) fromMap,
    String table,
  ) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(table);

    return maps.map(fromMap).toList();
  }

  Future<int?> getTableRowAmount(String table) async {
    final db = await _databaseService.database;
    var rows = await db.rawQuery('''SELECT COUNT(*)
    FROM $table
''');
    int? count = Sqflite.firstIntValue(rows);
    return count;
  }
}
