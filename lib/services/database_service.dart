import 'package:habit_journal_tracker/models/data_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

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
      onConfigure: _onConfigure,
      version: 1,
    );
  }

  static Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    // change based around https://sqlite.org/foreignkeys.html
    //TODO: check changes made to tables, change models appropriately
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
      )''');
    await db.execute('''CREATE TABLE entries(
      entry_id TEXT PRIMARY KEY, 
      habit_id TEXT, 
      entry_date TEXT,
      created_timestamp TEXT, 
      modified_timestamp TEXT, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE entry_attachments(
      attachment_id TEXT PRIMARY KEY, 
      entry_id TEXT, 
      attachment_type TEXT, 
      attachment_url TEXT, 
      FOREIGN KEY(entry_id) REFERENCES entries(entry_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE google_calendar_habits(
      habit_id TEXT PRIMARY KEY, 
      calendar_task_id TEXT, 
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE habit_details(
      habit_id TEXT PRIMARY KEY, 
      is_widgetable INTEGER, 
      is_timed INTEGER, 
      is_archived INTEGER, 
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
      response_order INTEGER, 
      FOREIGN KEY(entry_id) REFERENCES entries(entry_id) ON DELETE CASCADE, 
      FOREIGN KEY(question_id) REFERENCES journal_habit_questions(question_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE manual_notifications(
      notification_id TEXT PRIMARY KEY, 
      habit_id TEXT, 
      time_of_day INTEGER,
      FOREIGN KEY(habit_id) REFERENCES habits(habit_id) ON DELETE CASCADE
      )''');
    await db.execute('''CREATE TABLE manual_notification_days(
      notification_day_id TEXT PRIMARY KEY,
      notification_id TEXT, 
      day_of_week TEXT,
      FOREIGN KEY(notification_id) REFERENCES manual_notifications(notification_id) ON DELETE CASCADE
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
    await db.execute('''CREATE TABLE sync_queue(
      queue_id INTEGER PRIMARY KEY AUTOINCREMENT, 
      table_name TEXT, 
      attribute_name TEXT, 
      attribute_id TEXT, 
      action TEXT, 
      action_timestamp TEXT
      )''');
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
