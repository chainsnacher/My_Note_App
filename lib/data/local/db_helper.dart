import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper getInstance = DBHelper._();

  static const String tableNote = "note";
  static const String columnId = "id";
  static const String columnTitle = "title";
  static const String columnContent = "content";
  static const String columnDate = "date";
  static const String columnColor = "color";
  static const String columnIsFavorite = "is_favorite";

  Database? _myDB;

  Future<Database> getDB() async {
    _myDB ??= await _openDB();
    return _myDB!;
  }

  Future<Database> _openDB() async {
    String dbPath = "noteDB.db";
    
    if (!kIsWeb) {
      Directory appDir = await getApplicationDocumentsDirectory();
      dbPath = join(appDir.path, 'noteDB.db');
    }

    return await openDatabase(
      dbPath,
      version: 5,
      onCreate: (db, version) async {
        await db.execute(
            "CREATE TABLE $tableNote ($columnId INTEGER PRIMARY KEY AUTOINCREMENT, $columnTitle TEXT, $columnContent TEXT, $columnDate TEXT, $columnColor INTEGER, $columnIsFavorite INTEGER DEFAULT 0)");
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 5) {
          // Check if columns exist before adding them to avoid errors during development
          var tableInfo = await db.rawQuery('PRAGMA table_info($tableNote)');
          var columns = tableInfo.map((e) => e['name']).toList();
          
          if (!columns.contains(columnColor)) {
            await db.execute("ALTER TABLE $tableNote ADD COLUMN $columnColor INTEGER DEFAULT 0xFFFFFFFF");
          }
          if (!columns.contains(columnIsFavorite)) {
            await db.execute("ALTER TABLE $tableNote ADD COLUMN $columnIsFavorite INTEGER DEFAULT 0");
          }
        }
      },
    );
  }

  Future<bool> addNote({
    required String title,
    required String content,
    required String date,
    int color = 0xFFFFFFFF,
  }) async {
    var db = await getDB();
    int rowsEffected = await db.insert(tableNote, {
      columnTitle: title,
      columnContent: content,
      columnDate: date,
      columnColor: color,
      columnIsFavorite: 0,
    });
    return rowsEffected > 0;
  }

  Future<List<Map<String, Object?>>> getAllNotes({String query = "", bool onlyFavorites = false}) async {
    var db = await getDB();
    String whereClause = "";
    List<dynamic> whereArgs = [];

    if (query.isNotEmpty) {
      whereClause = "($columnTitle LIKE ? OR $columnContent LIKE ?)";
      whereArgs.add("%$query%");
      whereArgs.add("%$query%");
    }

    if (onlyFavorites) {
      if (whereClause.isNotEmpty) whereClause += " AND ";
      whereClause += "$columnIsFavorite = 1";
    }

    return await db.query(
      tableNote,
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: "$columnDate DESC",
    );
  }

  Future<bool> updateNote({
    required int id,
    required String title,
    required String content,
    int? color,
    int? isFavorite,
  }) async {
    var db = await getDB();
    Map<String, dynamic> values = {
      columnTitle: title,
      columnContent: content,
    };
    if (color != null) values[columnColor] = color;
    if (isFavorite != null) values[columnIsFavorite] = isFavorite;

    int rowsEffected = await db.update(
      tableNote,
      values,
      where: "$columnId = ?",
      whereArgs: [id],
    );
    return rowsEffected > 0;
  }

  Future<bool> toggleFavorite(int id, bool isFav) async {
    var db = await getDB();
    int rowsEffected = await db.update(
      tableNote,
      {columnIsFavorite: isFav ? 1 : 0},
      where: "$columnId = ?",
      whereArgs: [id],
    );
    return rowsEffected > 0;
  }

  Future<bool> deleteNote(int id) async {
    var db = await getDB();
    int rowsEffected = await db.delete(tableNote, where: "$columnId = ?", whereArgs: [id]);
    return rowsEffected > 0;
  }
}
