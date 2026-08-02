import "package:sqflite/sqflite.dart" hide Transaction;
import 'package:path/path.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../models/user.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../models/savings_goal.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'fintrack.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        userType TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        type INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        monthlyLimit REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        UNIQUE(month, year)
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_goals(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        currentAmount REAL NOT NULL,
        targetDate TEXT NOT NULL
      )
    ''');
  }

  // ============================================================================
  // USER OPERATIONS
  // ============================================================================

  Future<int> insertUser(User user) async {
    Database db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateUserPassword(User user) async {
    Database db = await database;
    await db.update(
      'users',
      {'password': user.password},
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> updateUser(User user) async {
    Database db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ============================================================================
  // TRANSACTION OPERATIONS
  // ============================================================================

  Future<int> insertTransaction(Transaction transaction) async {
    Database db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<Transaction>> getAllTransactions() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('transactions', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));
  }

  Future<List<Transaction>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));
  }

  Future<int> updateTransaction(Transaction transaction) async {
    Database db = await database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    Database db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================================================
  // BUDGET OPERATIONS
  // ============================================================================

  Future<int> insertOrUpdateBudget(Budget budget) async {
    Database db = await database;
    List<Map<String, dynamic>> existing = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [budget.month, budget.year],
    );
    if (existing.isNotEmpty) {
      int id = existing.first['id'];
      budget.id = id;
      return await db.update(
        'budgets',
        budget.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      return await db.insert('budgets', budget.toMap());
    }
  }

  Future<Budget?> getBudgetForMonth(int month, int year) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    if (maps.isNotEmpty) {
      return Budget.fromMap(maps.first);
    }
    return null;
  }

  // ============================================================================
  // SAVINGS GOALS OPERATIONS
  // ============================================================================

  Future<int> insertSavingsGoal(SavingsGoal goal) async {
    Database db = await database;
    return await db.insert('savings_goals', goal.toMap());
  }

  Future<List<SavingsGoal>> getAllSavingsGoals() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('savings_goals');
    return List.generate(maps.length, (i) => SavingsGoal.fromMap(maps[i]));
  }

  Future<int> updateSavingsGoal(SavingsGoal goal) async {
    Database db = await database;
    return await db.update(
      'savings_goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<int> deleteSavingsGoal(int id) async {
    Database db = await database;
    return await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================================================
  // CLEAR ALL DATA
  // ============================================================================

  Future<void> clearAllData() async {
    Database db = await database;
    await db.delete('users');
    await db.delete('transactions');
    await db.delete('budgets');
    await db.delete('savings_goals');
  }

  // ============================================================================
  // BACKUP & RESTORE OPERATIONS
  // ============================================================================

  /// Get the database file path as a string
  Future<String> getDatabasePath() async {
    final dbPath = await getDatabasesPath();
    return join(dbPath, 'fintrack.db');
  }

  /// Get the database file (closes connection first)
  Future<File> getDatabaseFile() async {
    final db = await database;
    await db.close();
    final path = await getDatabasePath();
    return File(path);
  }

  /// Export database to a temporary file for sharing
  Future<XFile?> exportDatabase() async {
    try {
      final dbFile = await getDatabaseFile();
      if (await dbFile.exists()) {
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final backupFile = File(
          join(tempDir.path, 'fintrack_backup_$timestamp.db'),
        );
        await dbFile.copy(backupFile.path);
        return XFile(backupFile.path);
      }
      return null;
    } catch (e) {
      print('Export error: $e');
      return null;
    }
  }

  /// Import database from a selected file
  Future<bool> importDatabase(File selectedFile) async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
      }
      final dbPath = await getDatabasePath();
      final targetFile = File(dbPath);
      await selectedFile.copy(targetFile.path);
      _database = await _initDB();
      return true;
    } catch (e) {
      print('Import error: $e');
      return false;
    }
  }
}