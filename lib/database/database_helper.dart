import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('agenda_nusantara.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onOpen: _ensureColumns,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        category TEXT NOT NULL,
        isDone INTEGER NOT NULL,
        completedDate TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        photoPath TEXT
      )
    ''');

    await db.insert(
      'settings',
      {
        'username': 'user',
        'password': 'user',
        'photoPath': '',
      },
    );
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _addColumnIfNotExists(
        db,
        tableName: 'tasks',
        columnName: 'completedDate',
        columnDefinition: 'TEXT',
      );

      await _addColumnIfNotExists(
        db,
        tableName: 'settings',
        columnName: 'photoPath',
        columnDefinition: 'TEXT',
      );
    }
  }

  Future<void> _ensureColumns(Database db) async {
    await _addColumnIfNotExists(
      db,
      tableName: 'tasks',
      columnName: 'completedDate',
      columnDefinition: 'TEXT',
    );

    await _addColumnIfNotExists(
      db,
      tableName: 'settings',
      columnName: 'photoPath',
      columnDefinition: 'TEXT',
    );
  }

  Future<void> _addColumnIfNotExists(
    Database db, {
    required String tableName,
    required String columnName,
    required String columnDefinition,
  }) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($tableName)',
    );

    final exists = columns.any(
      (column) => column['name'] == columnName,
    );

    if (!exists) {
      await db.execute(
        'ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition',
      );
    }
  }

  Future<int> insertTask(Task task) async {
    final db = await instance.database;

    return await db.insert(
      'tasks',
      task.toMap(),
    );
  }

  Future<List<Task>> getAllTasks() async {
    final db = await instance.database;

    final result = await db.query(
      'tasks',
      orderBy: 'dueDate ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> updateTaskStatus(
    int id,
    int isDone,
  ) async {
    final db = await instance.database;

    return await db.update(
      'tasks',
      {
        'isDone': isDone,
        'completedDate': isDone == 1
            ? DateTime.now().toIso8601String()
            : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countDoneTasks() async {
    final db = await instance.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as total
      FROM tasks
      WHERE isDone = 1
      ''',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countUndoneTasks() async {
    final db = await instance.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as total
      FROM tasks
      WHERE isDone = 0
      ''',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<int>> getCompletedTasksThisWeek() async {
    final db = await instance.database;

    final now = DateTime.now();

    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(
      Duration(days: now.weekday - 1),
    );

    List<int> data = [];

    for (int i = 0; i < 7; i++) {
      final day = monday.add(
        Duration(days: i),
      );

      final nextDay = day.add(
        const Duration(days: 1),
      );

      final result = await db.rawQuery(
        '''
        SELECT COUNT(*) as total
        FROM tasks
        WHERE isDone = 1
        AND completedDate >= ?
        AND completedDate < ?
        ''',
        [
          day.toIso8601String(),
          nextDay.toIso8601String(),
        ],
      );

      data.add(
        Sqflite.firstIntValue(result) ?? 0,
      );
    }

    return data;
  }

  Future<bool> checkLogin( // checkLogin=method krn di dalam fungsi
    String username,
    String password,
  ) async {
    final db = await instance.database; //memanggil responnya database yang sudah diinisialisasi, dan menyimpannya dalam variabel db untuk digunakan dalam query selanjutnya

    final result = await db.query(
      'settings', // melakukan query pada tabel settings untuk memeriksa apakah ada baris yang cocok dengan username dan password yang diberikan, hasilnya disimpan dalam variabel result
      where: 'username = ? AND password = ?',
      whereArgs: [
        username,
        password,
      ],
    );

    return result.isNotEmpty;
  }

  Future<int> updatePassword(
    String newPassword,
  ) async {
    final db = await instance.database;

    return await db.update(
      'settings',
      {
        'password': newPassword,
      },
      where: 'id = 1',
    );
  }

  Future<int> updateUsername(
    String newUsername,
  ) async {
    final db = await instance.database;

    return await db.update(
      'settings',
      {
        'username': newUsername,
      },
      where: 'id = 1',
    );
  }

  Future<String> getUsername() async {
    final db = await instance.database;

    final result = await db.query('settings');

    if (result.isNotEmpty) {
      return result.first['username'].toString();
    }

    return 'User';
  }

  Future<int> updatePhotoPath(
    String photoPath,
  ) async {
    final db = await instance.database;

    return await db.update(
      'settings',
      {
        'photoPath': photoPath,
      },
      where: 'id = 1',
    );
  }

  Future<String?> getPhotoPath() async {
    final db = await instance.database;

    final result = await db.query('settings');

    if (result.isNotEmpty) {
      return result.first['photoPath']?.toString();
    }

    return null;
  }
}