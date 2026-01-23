import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/account.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String documentsDirectory = await getDatabasesPath();
    String path = join(documentsDirectory, 'fitness_diary.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 创建账号表
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone_number TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        username TEXT,
        email TEXT UNIQUE,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  // 插入账号
  Future<int> insertAccount(Account account) async {
    Database db = await instance.database;
    return await db.insert('accounts', account.toMap());
  }

  // 根据手机号获取账号
  Future<Account?> getAccountByPhoneNumber(String phoneNumber) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
    );
    if (maps.isNotEmpty) {
      return Account.fromMap(maps.first);
    }
    return null;
  }

  // 根据ID获取账号
  Future<Account?> getAccountById(int id) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Account.fromMap(maps.first);
    }
    return null;
  }

  // 更新账号
  Future<int> updateAccount(Account account) async {
    Database db = await instance.database;
    return await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  // 删除账号
  Future<int> deleteAccount(int id) async {
    Database db = await instance.database;
    return await db.delete(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 获取所有账号
  Future<List<Account>> getAllAccounts() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query('accounts');
    return List.generate(maps.length, (i) {
      return Account.fromMap(maps[i]);
    });
  }
}