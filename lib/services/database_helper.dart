import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _dbName    = 'fluffup.db';
  static const _dbVersion = 4; // v4: added orders and order_items tables

  static const tUsers     = 'users';
  static const tSessions  = 'sessions';
  static const tFavorites = 'favorites';
  static const tCart       = 'cart';
  static const tOrders     = 'orders';
  static const tOrderItems = 'order_items';

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async { await db.execute('PRAGMA foreign_keys = ON'); },
    );
  }

  // Drop and recreate on upgrade so schema is always fresh
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS $tOrderItems');
    await db.execute('DROP TABLE IF EXISTS $tOrders');
    await db.execute('DROP TABLE IF EXISTS $tCart');
    await db.execute('DROP TABLE IF EXISTS $tFavorites');
    await db.execute('DROP TABLE IF EXISTS $tSessions');
    await db.execute('DROP TABLE IF EXISTS $tUsers');
    await _onCreate(db, newVersion);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tUsers (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        username    TEXT    NOT NULL UNIQUE COLLATE NOCASE,
        phone       TEXT    NOT NULL UNIQUE,
        password    TEXT    NOT NULL,
        created_at  TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tSessions (
        id           INTEGER PRIMARY KEY,
        user_id      INTEGER NOT NULL,
        username     TEXT    NOT NULL,
        phone        TEXT    NOT NULL,
        token        TEXT    NOT NULL DEFAULT \'\',
        logged_in_at TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES $tUsers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tFavorites (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     INTEGER NOT NULL,
        product_id  TEXT    NOT NULL,
        created_at  TEXT    NOT NULL,
        UNIQUE(user_id, product_id),
        FOREIGN KEY (user_id) REFERENCES $tUsers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tCart (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     INTEGER NOT NULL,
        product_id  TEXT    NOT NULL,
        quantity    INTEGER NOT NULL DEFAULT 1,
        added_at    TEXT    NOT NULL,
        UNIQUE(user_id, product_id),
        FOREIGN KEY (user_id) REFERENCES $tUsers(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE $tOrders (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id        INTEGER NOT NULL,
        total          REAL    NOT NULL,
        address        TEXT    NOT NULL,
        email          TEXT    NOT NULL DEFAULT \'\',
        phone          TEXT    NOT NULL DEFAULT \'\',
        payment_method TEXT    NOT NULL,
        status         TEXT    NOT NULL DEFAULT \'confirmed\',
        ordered_at     TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES $tUsers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tOrderItems (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id     INTEGER NOT NULL,
        product_id   TEXT    NOT NULL,
        product_name TEXT    NOT NULL,
        price        REAL    NOT NULL,
        quantity     INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES $tOrders(id)
      )
    ''');
  }

  // ── insert ─────────────────────────────────────────────────────────────────
  Future<int> insert(
    String table,
    Map<String, dynamic> row, {
    ConflictAlgorithm conflict = ConflictAlgorithm.replace,
  }) async {
    final db = await database;
    return db.insert(table, row, conflictAlgorithm: conflict);
  }

  // ── query ──────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String?        where,
    List<dynamic>? whereArgs,
    String?        orderBy,
    int?           limit,
  }) async {
    final db = await database;
    return db.query(table,
        where: where, whereArgs: whereArgs,
        orderBy: orderBy, limit: limit);
  }

  // ── update ─────────────────────────────────────────────────────────────────
  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String?        where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return db.update(table, values, where: where, whereArgs: whereArgs);
  }

  // ── delete — where is optional (no where = delete all rows) ───────────────
  Future<int> delete(
    String table, {
    String?        where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }
}