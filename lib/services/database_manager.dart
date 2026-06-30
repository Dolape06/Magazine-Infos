import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/redacteur.dart';

class DatabaseManager {
  static Database? _database;

  // Singleton getter: returns existing DB or initializes it
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initialisation();
    return _database!;
  }

  // Initialize the SQLite database and create the table
  Future<Database> _initialisation() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'redacteurs.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            email TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // READ — Get all writers from the database
  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final List<Map<String, dynamic>> rows = await db.query('redacteurs');
    return rows.map((row) => Redacteur.fromMap(row)).toList();
  }

  // CREATE — Insert a new writer (id is auto-generated)
  Future<int> insertRedacteur(Redacteur redacteur) async {
    final db = await database;
    final map = redacteur.toMap();
    map.remove('id'); // Remove null id so SQLite auto-increments
    return await db.insert('redacteurs', map);
  }

  // UPDATE — Update an existing writer by id
  Future<int> updateRedacteur(Redacteur redacteur) async {
    final db = await database;
    return await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  // DELETE — Remove a writer by id
  Future<int> deleteRedacteur(int id) async {
    final db = await database;
    return await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
