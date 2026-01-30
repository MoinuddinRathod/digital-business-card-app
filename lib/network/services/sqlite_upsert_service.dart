import 'package:sqflite/sqflite.dart';
import 'local_db_service.dart';

/// Generic SQLite UPSERT service
/// Handles all CRUD operations with soft deletes and batch processing
class SQLiteUpsertService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Generic UPSERT for any table
  ///
  /// [tableName] - SQLite table name
  /// [records] - List of records to upsert (Map<String, dynamic>)
  /// [ensureTimestamps] - Auto-add synced_at if true
  Future<void> upsertRecords({
    required String tableName,
    required List<Map<String, dynamic>> records,
    bool ensureTimestamps = true,
  }) async {
    if (records.isEmpty) return;

    final db = await _dbHelper.database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final record in records) {
      final recordCopy = Map<String, dynamic>.from(record);

      // Ensure synced_at is set
      if (ensureTimestamps && !recordCopy.containsKey('synced_at')) {
        recordCopy['synced_at'] = now;
      }

      // UPSERT using REPLACE
      batch.insert(
        tableName,
        recordCopy,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Soft delete a single record
  /// Never physically deletes - sets is_deleted = 1
  Future<void> softDelete({
    required String tableName,
    required String whereClause,
    required List<dynamic> whereArgs,
  }) async {
    final db = await _dbHelper.database;
    await db.update(
      tableName,
      {
        'is_deleted': 1,
        'modified_at': DateTime.now().millisecondsSinceEpoch,
        'synced_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  /// Batch soft delete multiple records
  Future<void> softDeleteBatch({
    required String tableName,
    required List<Map<String, dynamic>> conditions,
  }) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final condition in conditions) {
      batch.update(
        tableName,
        {'is_deleted': 1, 'modified_at': now, 'synced_at': now},
        where: condition['where'],
        whereArgs: condition['whereArgs'],
      );
    }

    await batch.commit(noResult: true);
  }

  /// Query active (non-deleted) records
  /// Always filters out is_deleted = 1
  Future<List<Map<String, dynamic>>> queryActive({
    required String tableName,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await _dbHelper.database;

    // Build where clause to exclude deleted records
    String finalWhere = 'is_deleted = ?';
    List<dynamic> finalWhereArgs = [0];

    if (where != null) {
      finalWhere = '$finalWhere AND ($where)';
      finalWhereArgs.addAll(whereArgs ?? []);
    }

    return await db.query(
      tableName,
      where: finalWhere,
      whereArgs: finalWhereArgs,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  /// Query a single active record
  Future<Map<String, dynamic>?> queryActiveOne({
    required String tableName,
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final results = await queryActive(
      tableName: tableName,
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );

    if (results.isEmpty) return null;
    return results.first;
  }

  /// Count active records
  Future<int> countActive({
    required String tableName,
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await _dbHelper.database;

    String finalWhere = 'is_deleted = ?';
    List<dynamic> finalWhereArgs = [0];

    if (where != null) {
      finalWhere = '$finalWhere AND ($where)';
      finalWhereArgs.addAll(whereArgs ?? []);
    }

    final result = await db.query(
      tableName,
      columns: ['COUNT(*) as count'],
      where: finalWhere,
      whereArgs: finalWhereArgs,
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Update a single record (without soft delete)
  Future<void> updateRecord({
    required String tableName,
    required Map<String, dynamic> values,
    required String whereClause,
    required List<dynamic> whereArgs,
  }) async {
    final db = await _dbHelper.database;
    final valuesCopy = Map<String, dynamic>.from(values);

    // Always update modified_at and synced_at
    valuesCopy['modified_at'] = DateTime.now().millisecondsSinceEpoch;
    valuesCopy['synced_at'] = DateTime.now().millisecondsSinceEpoch;

    await db.update(
      tableName,
      valuesCopy,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  /// Search records with LIKE query
  Future<List<Map<String, dynamic>>> searchActive({
    required String tableName,
    required String column,
    required String searchTerm,
    String? orderBy,
    int? limit,
  }) async {
    return await queryActive(
      tableName: tableName,
      where: '$column LIKE ?',
      whereArgs: ['%$searchTerm%'],
      orderBy: orderBy,
      limit: limit,
    );
  }
}
