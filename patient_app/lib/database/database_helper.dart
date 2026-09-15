import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/patient_model.dart';
import '../models/game_result_model.dart';
import '../models/reminder_model.dart';
import '../models/memory_model.dart';
import '../models/session_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'cognigym_offline.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Patients table
    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        age INTEGER,
        language_preference TEXT DEFAULT 'hi',
        caregiver_name TEXT,
        caregiver_phone TEXT,
        baseline_score REAL DEFAULT 70.0,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Daily Sessions table
    await db.execute('''
      CREATE TABLE daily_sessions (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        status TEXT DEFAULT 'pending',
        total_games INTEGER DEFAULT 3,
        completed_games INTEGER DEFAULT 0,
        game_types TEXT NOT NULL,
        recommended_difficulty TEXT DEFAULT 'easy'
      )
    ''');

    // 3. Game Results table
    await db.execute('''
      CREATE TABLE game_results (
        id TEXT PRIMARY KEY,
        session_id TEXT,
        game_type TEXT NOT NULL,
        difficulty_level TEXT NOT NULL,
        score REAL NOT NULL,
        accuracy REAL NOT NULL,
        reaction_time_seconds REAL NOT NULL,
        errors_count INTEGER DEFAULT 0,
        hints_used INTEGER DEFAULT 0,
        started_at TEXT NOT NULL,
        completed_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'pending',
        synced_at TEXT
      )
    ''');

    // 4. Reminders table
    await db.execute('''
      CREATE TABLE reminders (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        time_due TEXT NOT NULL,
        repeat_schedule TEXT DEFAULT 'daily',
        voice_prompt TEXT,
        is_active INTEGER DEFAULT 1,
        acknowledged_at TEXT,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    // 5. Memories table
    await db.execute('''
      CREATE TABLE memories (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        image_url TEXT NOT NULL,
        audio_url TEXT,
        relationship_tag TEXT,
        date_context TEXT,
        last_shown_at TEXT
      )
    ''');

    // 6. Offline Sync Queue
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        endpoint TEXT NOT NULL,
        http_method TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        retry_count INTEGER DEFAULT 0,
        last_attempt TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Seed initial demo data for immediate offline usage
    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    // Seed default patient
    await db.insert('patients', {
      'id': 'P001',
      'name': 'Ram Kumar Ji',
      'age': 72,
      'language_preference': 'hi',
      'caregiver_name': 'Sunita Sharma (Beti)',
      'caregiver_phone': '+91 98765 43210',
      'baseline_score': 72.5,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Seed today's session
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    await db.insert('daily_sessions', {
      'id': 'SESS-$todayStr',
      'date': todayStr,
      'status': 'pending',
      'total_games': 3,
      'completed_games': 0,
      'game_types': 'memory_match,remember_recall,routine_recall',
      'recommended_difficulty': 'easy',
    });

    // Seed default reminders
    await db.insert('reminders', {
      'id': 'REM-01',
      'title': 'Subah Ki Dawai (BP & Sugar)',
      'category': 'medicine',
      'time_due': '09:00 AM',
      'repeat_schedule': 'daily',
      'voice_prompt': 'Namaste Ram Ji, ab aapki subah ki BP dawai lene ka samay hai.',
      'is_active': 1,
      'acknowledged_at': null,
      'sync_status': 'synced',
    });

    await db.insert('reminders', {
      'id': 'REM-02',
      'title': 'Taza Paani Piyein',
      'category': 'water',
      'time_due': '11:00 AM',
      'repeat_schedule': 'daily',
      'voice_prompt': 'Ek gilaas taaza paani zaroor piyein.',
      'is_active': 1,
      'acknowledged_at': null,
      'sync_status': 'synced',
    });

    // Seed sample memories
    await db.insert('memories', {
      'id': 'MEM-01',
      'title': 'Poti Ananya Ka 5th Birthday',
      'description': '2019 mein hum sab Jaipur mein ikattha hue the. Sabne khoob masti ki thi.',
      'image_url': 'assets/images/family_memory_1.jpg',
      'audio_url': null,
      'relationship_tag': 'Poti Ananya',
      'date_context': 'Jaipur, 2019',
      'last_shown_at': null,
    });

    await db.insert('memories', {
      'id': 'MEM-02',
      'title': 'Hamara Gaon Wala Purana Ghar',
      'description': 'Aangan mein lamba neem ka ped aur subah ki meethi dhoop.',
      'image_url': 'assets/images/home_memory_2.jpg',
      'audio_url': null,
      'relationship_tag': 'Gaon Ka Ghar',
      'date_context': 'Alwar, Rajasthan',
      'last_shown_at': null,
    });
  }

  // --- CRUD Operations ---

  Future<PatientModel?> getPatient() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('patients', limit: 1);
    if (maps.isNotEmpty) {
      return PatientModel.fromJson(maps.first);
    }
    return null;
  }

  Future<void> savePatient(PatientModel patient) async {
    final db = await database;
    await db.insert('patients', patient.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DailySessionModel?> getTodaySession() async {
    final db = await database;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_sessions',
      where: 'date = ?',
      whereArgs: [todayStr],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      final map = Map<String, dynamic>.from(maps.first);
      map['game_types'] = (map['game_types'] as String).split(',');
      return DailySessionModel.fromJson(map);
    }
    return null;
  }

  Future<void> saveGameResult(GameResultModel result) async {
    final db = await database;
    await db.insert('game_results', result.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);

    // Enqueue for offline sync
    await db.insert('sync_queue', {
      'endpoint': '/api/v1/games/result',
      'http_method': 'POST',
      'payload_json': result.toJson().toString(),
      'retry_count': 0,
      'last_attempt': null,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<GameResultModel>> getAllGameResults() async {
    final db = await database;
    final maps = await db.query('game_results', orderBy: 'completed_at DESC');
    return maps.map((m) => GameResultModel.fromJson(m)).toList();
  }

  Future<List<ReminderModel>> getReminders() async {
    final db = await database;
    final maps = await db.query('reminders', where: 'is_active = 1');
    return maps.map((m) => ReminderModel.fromJson(m)).toList();
  }

  Future<void> acknowledgeReminder(String id) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'reminders',
      {'acknowledged_at': now, 'sync_status': 'pending'},
      where: 'id = ?',
      whereArgs: [id],
    );

    // Enqueue ack sync
    await db.insert('sync_queue', {
      'endpoint': '/api/v1/reminders/$id/ack',
      'http_method': 'POST',
      'payload_json': '{"acknowledged_at": "$now"}',
      'retry_count': 0,
      'last_attempt': null,
      'created_at': now,
    });
  }

  Future<List<MemoryModel>> getMemories() async {
    final db = await database;
    final maps = await db.query('memories');
    return maps.map((m) => MemoryModel.fromJson(m)).toList();
  }

  Future<List<Map<String, dynamic>>> getPendingSyncItems() async {
    final db = await database;
    return await db.query('sync_queue', orderBy: 'id ASC', limit: 20);
  }

  Future<void> removeSyncQueueItem(int id) async {
    final db = await database;
    await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
  }
}
