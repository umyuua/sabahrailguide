import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/package.dart';
import '../models/myplan.dart';
import 'package:flutter/foundation.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'sabahrailguide.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Package (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            packagename TEXT,
            details TEXT,
            fee REAL,
            image BLOB
          )
        ''');
        await db.execute('''
            CREATE TABLE MyPlan (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              sessionId TEXT,
              name TEXT,
              packageID INTEGER,
              totalprice REAL,
              numofpax INTEGER,
              createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
              FOREIGN KEY (packageID) REFERENCES Package (id)
            )
          ''');
        await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        email TEXT,
        created_at TEXT
      )
    ''');
        await db.insert('admins', {
          'username': 'admin',
          'password': 'admin123',
          'email': 'admin@sabahrail.com',
          'created_at': DateTime.now().toIso8601String(),
        });

        debugPrint("Database created. Admin added.");
      },
    );
  }

  static Future<void> insertPackage(Package package) async {
    final db = await database;
    await db.insert(
      'Package',
      package.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<int> updatePackage(Package package) async {
    final db = await database;
    return await db.update(
      'Package',
      package.toMap(),
      where: 'id = ?',
      whereArgs: [package.id],
    );
  }

  static Future<int> deletePackage(int id) async {
    final db = await database;
    return await db.delete('Package', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getTopPackage() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT 
      p.packagename AS packageName,
      COUNT(mp.id) AS total
    FROM MyPlan mp
    JOIN Package p ON mp.packageID = p.id
    GROUP BY p.id, p.packagename
    ORDER BY total DESC
    LIMIT 3
  ''');

    return result;
  }

  static Future<List<Map<String, dynamic>>> getPackages() async {
    final db = await database;
    return db.query('Package', orderBy: "id");
  }

  static Future<List<Map<String, dynamic>>> getPackagesWithinBudget(
    double budget,
  ) async {
    final db = await database;

    return await db.query(
      'Package',
      where: 'fee <= ?',
      whereArgs: [budget],
      orderBy: 'fee ASC',
    );
  }

  static Future<Map<String, dynamic>?> getPackageById(int id) async {
    final db = await database;

    final result = await db.query(
      'Package',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return result.first;
  }

  static Future<bool> isPackageTableEmpty() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM Package');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count == 0;
  }

  static Future<void> deleteAllPackages() async {
    final db = await database;
    await db.delete('Package');
  }

  static Future<List<Map<String, dynamic>>> getMyPlan(String sessionId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
    SELECT 
      MyPlan.id,
      MyPlan.sessionId,
      MyPlan.name,
      MyPlan.packageID,
      MyPlan.totalprice,
      MyPlan.numofpax,
      MyPlan.createdAt,
      Package.packagename
    FROM MyPlan
    JOIN Package ON MyPlan.packageID = Package.id
    WHERE MyPlan.sessionId = ?
    ORDER BY MyPlan.createdAt DESC
    ''',
      [sessionId],
    );

    return result;
  }

  static Future<List<Map<String, dynamic>>> getAllPlan() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT 
      MyPlan.id,
      MyPlan.sessionId,
      MyPlan.name,
      MyPlan.packageID,
      MyPlan.totalprice,
      MyPlan.numofpax,
      MyPlan.createdAt,
      Package.packagename
    FROM MyPlan
    JOIN Package ON MyPlan.packageID = Package.id
    ORDER BY MyPlan.createdAt DESC
  ''');

    return result;
  }

  static Future<void> saveMyPlan(MyPlan myplan) async {
    final db = await database;
    await db.insert(
      'MyPlan',
      myplan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteMyPlan(int id, String sessionId) async {
    final db = await database;

    await db.delete(
      'MyPlan',
      where: 'id = ? AND sessionId = ?',
      whereArgs: [id, sessionId],
    );
  }

  static Future<Map<String, dynamic>?> loginAdmin(
    String username,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'admins',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }
}
