import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../presentation/home_screen/models/FetchFormsRespocne.dart';
import 'db_schema/db_schema.dart';
import 'db_tables/db_tables.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _dbName = "Medixcellite.db";
  static const int _dbVersion = 1;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade, // ✅ upgrade hook added
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await createTable(db, DbTables.appCategoryMaster, DbSchema.appCategoryMaster);
    await createTable(db, DbTables.appFormMaster, DbSchema.appFormMaster);
    await createTable(db, DbTables.appFormSavedData, DbSchema.appFormSavedData);
    await createTable(db, DbTables.appPartialFormData, DbSchema.appPartialFormData);
    await createTable(db, DbTables.appUserInfo, DbSchema.appUserInfo);
    await createTable(db, DbTables.appUserLoginInfo, DbSchema.appUserLoginInfo);
    await createTable(db, DbTables.appSavedMedia, DbSchema.appSavedMedia);
    await createTable(db, DbTables.appMedixcelMessageTable, DbSchema.appMedixcelMessageTable);
    await createTable(db, DbTables.appMedixcelMessageMedia, DbSchema.appMedixcelMessageMedia);
    await createTable(db, DbTables.appMedixcelPages, DbSchema.appMedixcelPages);
    await createTable(db, DbTables.appMedixcelCases, DbSchema.appMedixcelCases);
    await createTable(db, DbTables.appMlitePageVisits, DbSchema.appMlitePageVisits);
    await createTable(db, DbTables.mliteMmuUserRoles, DbSchema.mliteMmuUserRoles);
    await createTable(db, DbTables.plannedVillageList, DbSchema.plannedVillageList);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Example upgrade: add a column if schema changes
      // await db.execute("ALTER TABLE ${DbTables.appUserInfo} ADD COLUMN extraField TEXT;");
      print("⚡ Upgrading DB from version $oldVersion to $newVersion");
    }
  }

  /// Utility to create tables
  Future<void> createTable(Database db, String tableName, String query) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        $query
      )
    ''');
    print(' Table $tableName created');
  }

  /// 🔍 Print structure of a given table
  Future<void> printTableInfoAndData(String tableName) async {
    final db = await database;

    // Print table structure
    final List<Map<String, dynamic>> columns =
    await db.rawQuery("PRAGMA table_info($tableName)");

    print("📌 Structure of $tableName:");
    for (var col in columns) {
      print(
          "${col['cid']}: ${col['name']} (${col['type']}) "
              "NOT NULL=${col['notnull']} "
              "DEFAULT=${col['dflt_value']} "
              "PK=${col['pk']}");
    }

    // Print table data
    final List<Map<String, dynamic>> rows = await db.query(tableName);

    print("📌 Data in $tableName (Total rows: ${rows.length}):");
    for (var row in rows) {
      print("➡️ $row");
    }
  }



  /// Insert row
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(table, values);
  }

  /// Update row(s)
  Future<int> update(
      String table, Map<String, dynamic> values, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }

  /// Delete row(s)
  Future<int> delete(String table, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  /// Query all rows from table
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    return await db.query(table);
  }

  /// Query with custom where
  Future<List<Map<String, dynamic>>> queryWhere(
      String table, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs);
  }

  /// Row count printer
  Future<void> printRowCount(String tableName) async {
    final db = await database;
    final result = await db.rawQuery("SELECT COUNT(*) as count FROM $tableName");
    print("📊 $tableName has ${result.first['count']} rows");
  }
  Future<Map<String, dynamic>?> getRecordByColumn(
      String tableName, String column, dynamic value) async {
    final db = await database;
    final result = await db.query(
      tableName,
      where: "$column = ?",
      whereArgs: [value],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Close DB
  Future close() async {
    final db = await database;
    await db.close();
    _database = null;
    print("Database closed");
  }

  Future<bool> isFormAlreadySaved({
    required String recordUniqueId,
    required int formId,
  }) async {
    final db = await database;
    final result = await db.query(
      DbTables.appFormSavedData,
      where: 'record_unique_id = ? AND form_id = ?',
      whereArgs: [recordUniqueId, formId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> isForm290SavedByUser({
    required int formId,
    required int addedBy,
  }) async {
    final db = await database;
    final result = await db.query(
      DbTables.appFormSavedData,
      where: 'form_id = ? AND added_by = ?',
      whereArgs: [formId, addedBy],
      limit: 1,
    );
    return result.isNotEmpty;
  }



  Future<void> insertFormSavedData(Data item) async {
    final map = {
      'form_id': item.formId,
      'category_id': item.categoryId,
      'case_struct_id': item.caseStructId,
      'case_id': item.caseId,
      'case_temp_id': item.caseTempId,
      'form_json':
      item.formJson != null ? jsonEncode(item.formJson) : null,
      'app_version': item.appVersion,
      'form_version': item.formVersion,
      'device_id': item.deviceId,
      'mmu_unit_id': item.mmuUnitId,
      'record_unique_id': item.recordUniqueId,
      'record_case_unique_id': item.recordCaseUniqueId,
      'remote_record': item.remoteRecord,
      'added_by': item.addedBy,
      'added_on': item.addedOn,
      'is_synced': item.isSynced,
      'remote_form_id': item.remoteFormId,
      'status': item.status,
      'isactive': item.isactive ?? 1,
      'created_by': item.createdBy ?? '',
      'created_dt': item.createdDt,
    };

    /// 🔴 SPECIAL CASE — FORM 290
    if (item.formId == 290) {
      final exists = await isForm290SavedByUser(
        formId: 290,
        addedBy: item.addedBy ?? 0,
      );

      if (exists) {
        await update(
          DbTables.appFormSavedData,
          map,
          'form_id = ? AND added_by = ?',
          [290, item.addedBy],
        );
        print('🔄 Updated form 290 for added_by ${item.addedBy}');
      } else {
        await insert(DbTables.appFormSavedData, map);
        print('✅ Inserted form 290 for added_by ${item.addedBy}');
      }

      return;
    }


    /// 🟢 NORMAL FORMS
    final exists = await isFormAlreadySaved(
      recordUniqueId: item.recordUniqueId ?? '',
      formId: item.formId ?? 0,
    );

    if (exists) {
      await update(
        DbTables.appFormSavedData,
        map,
        'record_unique_id = ? AND form_id = ?',
        [item.recordUniqueId, item.formId],
      );
      print(
          '🔄 Updated: ${item.recordUniqueId} + form ${item.formId}');
    } else {
      await insert(DbTables.appFormSavedData, map);
      print(
          '✅ Inserted: ${item.recordUniqueId} + form ${item.formId}');
    }
  }

  Future<int> getNextEntryId() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT IFNULL(MAX(entry_id), 0) + 1 as nextId FROM ${DbTables.appFormSavedData}',
    );
    return result.first['nextId'] as int;
  }

}

