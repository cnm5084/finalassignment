import 'package:finalassignment/dbservice/inspection.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _databaseName = "inspection_app.db";
  static const _databaseVersion = 1;
  static const tableName = 'tbl_inspections';
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // INITIALIZE DATABASE
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // CREATE TABLE
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  property_name TEXT NOT NULL,
  description TEXT NOT NULL,
  rating TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  date_created TEXT NOT NULL,
  photos TEXT
)
    ''');
  }

  // INSERT INSPECTION
  Future<int> insertInspection(Inspection inspection) async {
    final db = await database;
    final data = inspection.toMap();
    data.remove('id'); // Ensure auto-increment
    return await db.insert(tableName, data);
  }

  // GET ALL INSPECTIONS (NEWEST FIRST)
  Future<List<Inspection>> getAllInspections() async {
    final db = await database;
    final result = await db.query(tableName, orderBy: 'id DESC');
    return result.map((e) => Inspection.fromMap(e)).toList();
  }

  // GET SINGLE INSPECTION BY ID
  Future<Inspection?> getInspectionById(int id) async {
    final db = await database;
    final result = await db.query(tableName, where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return Inspection.fromMap(result.first);
    }
    return null;
  }

  // UPDATE INSPECTION
  Future<int> updateInspection(Inspection inspection) async {
    final db = await database;
    return await db.update(
      tableName,
      inspection.toMap(),
      where: 'id = ?',
      whereArgs: [inspection.id],
    );
  }

  // DELETE INSPECTION
  Future<int> deleteInspection(int id) async {
    final db = await database;
    return await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  // DELETE ALL INSPECTIONS (OPTIONAL)
  Future<int> deleteAllInspections() async {
    final db = await database;
    return await db.delete(tableName);
  }

  // CLOSE DATABASE
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
