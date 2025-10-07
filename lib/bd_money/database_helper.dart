import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    await initDB();
    return _db!;
  }

  Future<void> initDB() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'moneytrack.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    // Tabla de transacciones
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');
  }

  // ==========================================================
  // TRANSACCIONES
  // ==========================================================

  Future<int> insertTransaction(TransactionModel t) async {
    final database = await db;
    return await database.insert('transactions', t.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final database = await db;
    final res = await database.query('transactions', orderBy: 'timestamp DESC');
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final database = await db;
    return await database.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getBalance() async {
    final database = await db;
    final incomes = await database.rawQuery("SELECT SUM(amount) as total FROM transactions WHERE type='income'");
    final expenses = await database.rawQuery("SELECT SUM(amount) as total FROM transactions WHERE type='expense'");

    double incomeSum = incomes.first['total'] == null ? 0.0 : (incomes.first['total'] as num).toDouble();
    double expenseSum = expenses.first['total'] == null ? 0.0 : (expenses.first['total'] as num).toDouble();

    return incomeSum - expenseSum;
  }

  // ==========================================================
  // USUARIOS
  // ==========================================================

  // Registrar un nuevo usuario
  Future<int> registerUser(String nombre, String email, String password) async {
    final database = await db;
    return await database.insert(
      'usuarios',
      {'nombre': nombre, 'email': email, 'password': password},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Iniciar sesión
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final database = await db;
    final result = await database.query(
      'usuarios',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Verificar si un usuario ya existe (por email)
  Future<bool> userExists(String email) async {
    final database = await db;
    final result = await database.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }
}

