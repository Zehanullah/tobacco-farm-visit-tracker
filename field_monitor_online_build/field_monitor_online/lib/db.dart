import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  AppDb._();

  static final instance = AppDb._();

  late Database db;

  Future<void> init() async {
    final path = join(
      await getDatabasesPath(),
      'field_monitor.db',
    );

    db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _upgradeToVersion2(db);
        }
      },
    );
  }

  // ============================================================
  // CREATE DATABASE
  // ============================================================

  static Future<void> _createTables(Database db) async {
    // USERS
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobile TEXT,
        password TEXT,
        role TEXT DEFAULT 'Supervisor',
        language TEXT DEFAULT 'English',
        status TEXT DEFAULT 'Active'
      )
    ''');

    // FARMERS
    await db.execute('''
      CREATE TABLE farmers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supervisor_id INTEGER,
        name TEXT NOT NULL,
        cnic TEXT,
        mobile TEXT,
        village TEXT,
        agreement TEXT,
        barns TEXT,
        area TEXT,
        photo_path TEXT,
        created_at TEXT
      )
    ''');

    // FIELDS
    await db.execute('''
      CREATE TABLE fields (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        farmer_id INTEGER,
        farmer TEXT,
        name TEXT,
        area TEXT,
        gps TEXT,
        latitude REAL,
        longitude REAL,
        soil TEXT,
        variety TEXT,
        planting_date TEXT,
        photo_path TEXT,
        created_at TEXT
      )
    ''');

    // VISITS
    await db.execute('''
      CREATE TABLE visits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        farmer_id INTEGER,
        field_id INTEGER,
        date TEXT,
        farmer TEXT,
        field TEXT,
        stage TEXT,
        ntrm TEXT,
        tramline TEXT,
        lcs TEXT,
        cpa TEXT,
        fertilizer TEXT,
        pest TEXT,
        condition TEXT,
        remarks TEXT,
        gps TEXT,
        latitude REAL,
        longitude REAL,
        photo_path TEXT,
        sync_status TEXT DEFAULT 'Pending'
      )
    ''');
  }

  // ============================================================
  // DATABASE VERSION 1 → VERSION 2
  // ============================================================

  static Future<void> _upgradeToVersion2(Database db) async {
    // Existing farmers table
    await db.execute(
      'ALTER TABLE farmers ADD COLUMN supervisor_id INTEGER',
    );

    await db.execute(
      'ALTER TABLE farmers ADD COLUMN photo_path TEXT',
    );

    await db.execute(
      'ALTER TABLE farmers ADD COLUMN created_at TEXT',
    );

    // Existing fields table
    await db.execute(
      'ALTER TABLE fields ADD COLUMN farmer_id INTEGER',
    );

    await db.execute(
      'ALTER TABLE fields ADD COLUMN latitude REAL',
    );

    await db.execute(
      'ALTER TABLE fields ADD COLUMN longitude REAL',
    );

    await db.execute(
      'ALTER TABLE fields ADD COLUMN photo_path TEXT',
    );

    await db.execute(
      'ALTER TABLE fields ADD COLUMN created_at TEXT',
    );

    // Existing visits table
    await db.execute(
      'ALTER TABLE visits ADD COLUMN farmer_id INTEGER',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN field_id INTEGER',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN gps TEXT',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN latitude REAL',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN longitude REAL',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN photo_path TEXT',
    );

    await db.execute(
      'ALTER TABLE visits ADD COLUMN sync_status TEXT DEFAULT "Pending"',
    );

    // Users table is new
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobile TEXT,
        password TEXT,
        role TEXT DEFAULT 'Supervisor',
        language TEXT DEFAULT 'English',
        status TEXT DEFAULT 'Active'
      )
    ''');
  }

  // ============================================================
  // INSERT
  // ============================================================

  Future<int> insert(
    String table,
    Map<String, dynamic> data,
  ) {
    return db.insert(table, data);
  }

  // ============================================================
  // UPDATE
  // ============================================================

  Future<int> update(
    String table,
    Map<String, dynamic> data,
    int id,
  ) {
    return db.update(
      table,
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<int> delete(
    String table,
    int id,
  ) {
    return db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // COUNT
  // ============================================================

  Future<int> count(String table) async {
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM $table',
          ),
        ) ??
        0;
  }

  // ============================================================
  // GET ALL
  // ============================================================

  Future<List<Map<String, dynamic>>> all(
    String table,
  ) {
    return db.query(table);
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Future<List<Map<String, dynamic>>> searchFarmers(
    String keyword,
  ) {
    return db.query(
      'farmers',
      where: '''
        name LIKE ?
        OR cnic LIKE ?
        OR mobile LIKE ?
        OR village LIKE ?
        OR agreement LIKE ?
      ''',
      whereArgs: [
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
      ],
      orderBy: 'name ASC',
    );
  }

  // ============================================================
  // GET FIELDS FOR FARMER
  // ============================================================

  Future<List<Map<String, dynamic>>> fieldsForFarmer(
    int farmerId,
  ) {
    return db.query(
      'fields',
      where: 'farmer_id = ?',
      whereArgs: [farmerId],
      orderBy: 'name ASC',
    );
  }

  // ============================================================
  // GET VISITS FOR FARMER
  // ============================================================

  Future<List<Map<String, dynamic>>> visitsForFarmer(
    int farmerId,
  ) {
    return db.query(
      'visits',
      where: 'farmer_id = ?',
      whereArgs: [farmerId],
      orderBy: 'date DESC',
    );
  }
}