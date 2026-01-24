import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/account.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  // 数据库版本
  static const int databaseVersion = 2;

  // 数据库名称
  static const String databaseName = 'fitness_diary.db';

  // 表名称
  static const String tableAccounts = 'accounts';

  // 单例模式
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// 初始化数据库
  Future<Database> _initDatabase() async {
    try {
      String documentsDirectory = await getDatabasesPath();
      String path = join(documentsDirectory, databaseName);
      return await openDatabase(
        path,
        version: databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade, // 添加数据库升级支持
        onDowngrade: onDatabaseDowngradeDelete, // 降级时删除数据库
      );
    } catch (e) {
      print('初始化数据库失败: $e');
      rethrow;
    }
  }

  /// 创建数据库表
  Future<void> _onCreate(Database db, int version) async {
    try {
      // 创建账号表
      await db.execute('''
        CREATE TABLE $tableAccounts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          phone_number TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          username TEXT,
          email TEXT UNIQUE,
          is_admin INTEGER DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      print('创建表成功');
    } catch (e) {
      print('创建表失败: $e');
      rethrow;
    }
  }

  /// 数据库升级
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    try {
      // 这里可以添加数据库升级逻辑
      print('数据库升级: 从版本 $oldVersion 到 $newVersion');

      // 添加is_admin列
      if (oldVersion < 2) {
        await db.execute(
          'ALTER TABLE $tableAccounts ADD COLUMN is_admin INTEGER DEFAULT 0',
        );
      }
    } catch (e) {
      print('数据库升级失败: $e');
      rethrow;
    }
  }

  /// 关闭数据库
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('数据库已关闭');
    }
  }

  /// 加密密码
  String _encryptPassword(String password) {
    // 使用SHA-256加密密码
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // 插入账号
  Future<int> insertAccount(Account account) async {
    try {
      Database db = await instance.database;
      
      // 处理空值：将空字符串转换为NULL
      final processedUsername = (account.username == null || account.username?.isEmpty == true) ? null : account.username;
      final processedEmail = (account.email == null || account.email?.isEmpty == true) ? null : account.email;
      
      // 加密密码
      final encryptedPassword = _encryptPassword(account.password);
      print('加密前密码: $account.password');
      print('加密后密码: $encryptedPassword');
      
      // 创建加密后的账号对象
      final encryptedAccount = Account(
        id: account.id, // 保留指定的ID
        phoneNumber: account.phoneNumber,
        password: encryptedPassword,
        username: processedUsername,
        email: processedEmail,
        isAdmin: account.isAdmin,
        createdAt: account.createdAt,
        updatedAt: account.updatedAt,
      );
      
      // 插入数据库
      final result;
      if (account.id != null) {
        // 如果指定了ID，使用insertWithConflictAlgorithm
        result = await db.insert(
          tableAccounts, 
          encryptedAccount.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        // 否则使用普通插入
        result = await db.insert(tableAccounts, encryptedAccount.toMap());
      }
      print('账号插入成功，ID: $result');
      return result;
    } catch (e) {
      print('插入账号失败: $e');
      rethrow;
    }
  }

  // 根据手机号获取账号
  Future<Account?> getAccountByPhoneNumber(String phoneNumber) async {
    try {
      Database db = await instance.database;
      List<Map<String, dynamic>> maps = await db.query(
        tableAccounts,
        where: 'phone_number = ?',
        whereArgs: [phoneNumber],
      );
      if (maps.isNotEmpty) {
        return Account.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('根据手机号获取账号失败: $e');
      rethrow;
    }
  }

  // 根据手机号和密码获取账号（用于登录验证）
  Future<Account?> getAccountByPhoneNumberAndPassword(
    String phoneNumber,
    String password,
  ) async {
    try {
      Database db = await instance.database;
      List<Map<String, dynamic>> maps = await db.query(
        tableAccounts,
        where: 'phone_number = ? AND password = ?',
        whereArgs: [phoneNumber, _encryptPassword(password)],
      );
      if (maps.isNotEmpty) {
        return Account.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('根据手机号和密码获取账号失败: $e');
      rethrow;
    }
  }

  // 根据ID获取账号
  Future<Account?> getAccountById(int id) async {
    try {
      Database db = await instance.database;
      List<Map<String, dynamic>> maps = await db.query(
        tableAccounts,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return Account.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('根据ID获取账号失败: $e');
      rethrow;
    }
  }

  // 更新账号
  Future<int> updateAccount(Account account) async {
    try {
      Database db = await instance.database;

      // 处理空值：将空字符串转换为NULL
      final processedUsername =
          (account.username == null || account.username?.isEmpty == true)
          ? null
          : account.username;
      final processedEmail =
          (account.email == null || account.email?.isEmpty == true)
          ? null
          : account.email;

      // 如果更新密码，需要重新加密
      if (account.password.isNotEmpty) {
        account = Account(
          id: account.id,
          phoneNumber: account.phoneNumber,
          password: _encryptPassword(account.password),
          username: processedUsername,
          email: processedEmail,
          isAdmin: account.isAdmin,
          createdAt: account.createdAt,
          updatedAt: DateTime.now().toIso8601String(), // 更新时间
        );
      } else {
        // 不更新密码时，保留原有密码
        account = Account(
          id: account.id,
          phoneNumber: account.phoneNumber,
          password: account.password, // 保留原有密码（已加密）
          username: processedUsername,
          email: processedEmail,
          isAdmin: account.isAdmin,
          createdAt: account.createdAt,
          updatedAt: DateTime.now().toIso8601String(), // 更新时间
        );
      }

      return await db.update(
        tableAccounts,
        account.toMap(),
        where: 'id = ?',
        whereArgs: [account.id],
      );
    } catch (e) {
      print('更新账号失败: $e');
      rethrow;
    }
  }

  // 删除账号
  Future<int> deleteAccount(int id) async {
    try {
      Database db = await instance.database;
      return await db.delete(tableAccounts, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('删除账号失败: $e');
      rethrow;
    }
  }

  // 更新管理员账号ID
  Future<void> updateAdminId(int oldId, int newId) async {
    try {
      Database db = await instance.database;
      
      // 使用SQL UPDATE直接更新ID，避免重新加密密码
      await db.execute(
        'UPDATE $tableAccounts SET id = ? WHERE id = ?',
        [newId, oldId],
      );
      print('管理员账号ID已从 $oldId 更新为 $newId');
    } catch (e) {
      print('更新管理员账号ID失败: $e');
      rethrow;
    }
  }

  // 获取所有账号
  Future<List<Account>> getAllAccounts() async {
    try {
      Database db = await instance.database;
      List<Map<String, dynamic>> maps = await db.query(
        tableAccounts,
        orderBy: 'created_at DESC', // 按创建时间倒序
      );
      return List.generate(maps.length, (i) {
        return Account.fromMap(maps[i]);
      });
    } catch (e) {
      print('获取所有账号失败: $e');
      rethrow;
    }
  }

  // 清空所有账号
  Future<int> clearAllAccounts() async {
    try {
      Database db = await instance.database;
      return await db.delete(tableAccounts);
    } catch (e) {
      print('清空所有账号失败: $e');
      rethrow;
    }
  }

  // 使用事务插入多条数据
  Future<void> insertMultipleAccounts(List<Account> accounts) async {
    try {
      Database db = await instance.database;

      // 使用事务确保数据一致性
      await db.transaction((txn) async {
        for (var account in accounts) {
          // 处理空值：将空字符串转换为NULL
          final processedUsername =
              (account.username == null || account.username?.isEmpty == true)
              ? null
              : account.username;
          final processedEmail =
              (account.email == null || account.email?.isEmpty == true)
              ? null
              : account.email;

          // 加密密码
          final encryptedAccount = Account(
            phoneNumber: account.phoneNumber,
            password: _encryptPassword(account.password),
            username: processedUsername,
            email: processedEmail,
            isAdmin: account.isAdmin,
            createdAt: account.createdAt,
            updatedAt: account.updatedAt,
          );
          await txn.insert(tableAccounts, encryptedAccount.toMap());
        }
      });
      print('批量插入账号成功');
    } catch (e) {
      print('批量插入账号失败: $e');
      rethrow;
    }
  }

  // 获取数据库文件路径
  Future<String> getDatabasePath() async {
    String documentsDirectory = await getDatabasesPath();
    return join(documentsDirectory, databaseName);
  }

  // 升级现有账号密码为加密格式
  Future<void> upgradePasswords() async {
    try {
      Database db = await instance.database;

      // 获取所有账号
      final accounts = await getAllAccounts();

      for (var account in accounts) {
        // 检查密码是否已加密（SHA-256哈希值长度为64位）
        if (account.password.length != 64) {
          print('升级账号 $account.phoneNumber 的密码...');

          // 加密密码
          final encryptedPassword = _encryptPassword(account.password);

          // 更新数据库中的密码
          await db.update(
            tableAccounts,
            {'password': encryptedPassword},
            where: 'id = ?',
            whereArgs: [account.id],
          );

          print('升级成功: ${account.password} -> $encryptedPassword');
        }
      }
    } catch (e) {
      print('升级密码失败: $e');
      rethrow;
    }
  }
}
