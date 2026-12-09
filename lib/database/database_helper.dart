import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/flashcard.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'codealpha_flashcards.db';
  static const _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(dbPath, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE flashcards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            question TEXT NOT NULL,
            answer TEXT NOT NULL,
            category TEXT NOT NULL,
            is_known INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    final db = await database;
    final rows = await db.query('flashcards', orderBy: 'created_at DESC');
    return rows.map(Flashcard.fromMap).toList();
  }

  Future<int> insertFlashcard(Flashcard card) async {
    final db = await database;
    return db.insert('flashcards', card.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateFlashcard(Flashcard card) async {
    final db = await database;
    return db.update(
      'flashcards',
      card.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> deleteFlashcard(int id) async {
    final db = await database;
    return db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllFlashcards() async {
    final db = await database;
    return db.delete('flashcards');
  }
}
