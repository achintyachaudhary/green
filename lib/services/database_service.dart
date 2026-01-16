import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/habit.dart';
import '../models/post.dart';
import '../models/message.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'mr_green.db');
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onOpen: (db) async {
          // Verify tables exist
          await _verifyTables(db);
        },
      );
    } catch (e) {
      // If database is corrupted, delete and recreate
      String path = join(await getDatabasesPath(), 'mr_green.db');
      try {
        await deleteDatabase(path);
      } catch (_) {}
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    }
  }

  Future<void> _verifyTables(Database db) async {
    try {
      // Check if tables exist by trying to query them
      await db.rawQuery('SELECT COUNT(*) FROM users');
      await db.rawQuery('SELECT COUNT(*) FROM habits');
      await db.rawQuery('SELECT COUNT(*) FROM posts');
      await db.rawQuery('SELECT COUNT(*) FROM messages');
      await db.rawQuery('SELECT COUNT(*) FROM habit_completions');
    } catch (e) {
      // Tables don't exist or are corrupted, recreate them
      debugPrint('Tables missing or corrupted, recreating: $e');
      try {
        // Drop existing tables if they exist
        await db.execute('DROP TABLE IF EXISTS habit_completions');
        await db.execute('DROP TABLE IF EXISTS messages');
        await db.execute('DROP TABLE IF EXISTS posts');
        await db.execute('DROP TABLE IF EXISTS habits');
        await db.execute('DROP TABLE IF EXISTS users');
      } catch (_) {}
      // Recreate all tables
      await _onCreate(db, 1);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        email TEXT NOT NULL,
        profileImageUrl TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Habits table
    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        icon TEXT,
        color TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        streakCount INTEGER NOT NULL DEFAULT 0,
        lastCompletedDate TEXT,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Posts table
    await db.execute('''
      CREATE TABLE posts (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        habitId TEXT,
        imageUrl TEXT,
        caption TEXT,
        createdAt TEXT NOT NULL,
        likesCount INTEGER NOT NULL DEFAULT 0,
        commentsCount INTEGER NOT NULL DEFAULT 0,
        isLiked INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (userId) REFERENCES users (id),
        FOREIGN KEY (habitId) REFERENCES habits (id)
      )
    ''');

    // Messages table
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        likesCount INTEGER NOT NULL DEFAULT 0,
        commentsCount INTEGER NOT NULL DEFAULT 0,
        isLiked INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Habit completions table for analytics
    await db.execute('''
      CREATE TABLE habit_completions (
        id TEXT PRIMARY KEY,
        habitId TEXT NOT NULL,
        completedDate TEXT NOT NULL,
        FOREIGN KEY (habitId) REFERENCES habits (id)
      )
    ''');
  }

  // User operations
  Future<void> insertUser(User user) async {
    try {
      final db = await database;
      await db.insert('users', user.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      debugPrint('Error inserting user: $e');
      rethrow;
    }
  }

  Future<User?> getUser(String id) async {
    try {
      final db = await database;
      final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return User.fromJson(maps.first);
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  // Habit operations
  Future<void> insertHabit(Habit habit) async {
    final db = await database;
    await db.insert('habits', habit.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Habit>> getHabitsByUser(String userId) async {
    final db = await database;
    final maps = await db.query('habits', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
    return maps.map((map) => Habit.fromJson(map)).toList();
  }

  Future<List<Habit>> getActiveHabitsByUser(String userId) async {
    final db = await database;
    final maps = await db.query(
      'habits',
      where: 'userId = ? AND isActive = ?',
      whereArgs: [userId, 1],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Habit.fromJson(map)).toList();
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await database;
    await db.update('habits', habit.toJson(), where: 'id = ?', whereArgs: [habit.id]);
  }

  // Post operations
  Future<void> insertPost(Post post) async {
    final db = await database;
    await db.insert('posts', post.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Post>> getAllPosts() async {
    final db = await database;
    final maps = await db.query('posts', orderBy: 'createdAt DESC');
    return maps.map((map) => Post.fromJson(map)).toList();
  }

  Future<List<Post>> getPostsByUser(String userId) async {
    final db = await database;
    final maps = await db.query('posts', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
    return maps.map((map) => Post.fromJson(map)).toList();
  }

  Future<void> updatePost(Post post) async {
    final db = await database;
    await db.update('posts', post.toJson(), where: 'id = ?', whereArgs: [post.id]);
  }

  // Message operations
  Future<void> insertMessage(Message message) async {
    final db = await database;
    await db.insert('messages', message.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Message>> getAllMessages() async {
    final db = await database;
    final maps = await db.query('messages', orderBy: 'createdAt DESC');
    return maps.map((map) => Message.fromJson(map)).toList();
  }

  // Habit completion operations
  Future<void> insertHabitCompletion(String habitId, DateTime date) async {
    final db = await database;
    await db.insert('habit_completions', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'habitId': habitId,
      'completedDate': date.toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getHabitCompletions(String habitId, {int days = 30}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final maps = await db.query(
      'habit_completions',
      where: 'habitId = ? AND completedDate >= ?',
      whereArgs: [habitId, cutoffDate.toIso8601String()],
      orderBy: 'completedDate ASC',
    );
    return maps;
  }
}

