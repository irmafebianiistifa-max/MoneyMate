import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await initDB('moneymate.db');
    return _database!;
  }

  Future<Database> initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: createDB,
    );
  }

  Future<void> createDB(Database db, int version) async {

    // Tabel User
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        password TEXT
      )
    ''');

    // Tabel Transaksi
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        amount INTEGER,
        type TEXT
      )
    ''');
  }

  // =========================
  // USER
  // =========================

  Future<int> registerUser(
      Map<String, dynamic> user) async {

    final db = await instance.database;

    return await db.insert(
      'users',
      user,
    );
  }

  Future<List<Map<String, dynamic>>> loginUser(
      String email,
      String password) async {

    final db = await instance.database;

    return await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
  }

  // =========================
  // TRANSAKSI
  // =========================

  Future<int> insertTransaction(
      Map<String, dynamic> row) async {

    final db = await instance.database;

    return await db.insert(
      'transactions',
      row,
    );
  }

  Future<List<Map<String, dynamic>>>
  getAllTransactions() async {

    final db = await instance.database;

    return await db.query(
      'transactions',
      orderBy: 'id DESC',
    );
  }

  Future<int> updateTransaction(
      int id,
      Map<String, dynamic> row) async {

    final db = await instance.database;

    return await db.update(
      'transactions',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(
      int id) async {

    final db = await instance.database;

    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}