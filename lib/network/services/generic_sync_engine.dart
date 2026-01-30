import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_incremental_query.dart';
import 'sqlite_upsert_service.dart';
import 'local_db_service.dart';

/// Type definition for mapper functions
typedef FirestoreToSQLiteMapper =
    Map<String, dynamic> Function(DocumentSnapshot doc);
typedef SQLiteToModelMapper<T> = T Function(Map<String, dynamic> map);

/// Generic sync engine for any Firestore collection -> SQLite table
/// Handles incremental sync, pagination, soft deletes, and batch operations
class GenericSyncEngine<T> {
  final FirestoreIncrementalQuery _firestoreQuery = FirestoreIncrementalQuery();
  final SQLiteUpsertService _upsertService = SQLiteUpsertService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Sync a collection from Firestore to SQLite
  ///
  /// [collectionName] - Firestore collection name
  /// [tableName] - SQLite table name
  /// [syncKey] - Unique key for sync metadata
  /// [fromFirestore] - Function to convert Firestore doc to SQLite map
  /// [parentDocId] - Optional parent document ID for subcollections
  /// [subcollectionName] - Optional subcollection name
  /// [pageSize] - Batch size for pagination
  Future<SyncResult> syncCollection({
    required String collectionName,
    required String tableName,
    required String syncKey,
    required FirestoreToSQLiteMapper fromFirestore,
    String? parentDocId,
    String? subcollectionName,
    int pageSize = 100,
  }) async {
    try {
      log('🔄 Starting sync for $collectionName -> $tableName');

      // 1. Get last sync timestamp
      final lastSyncTime = await _dbHelper.getLastSyncTimestamp(syncKey);
      log('📅 Last sync: ${lastSyncTime ?? "Never"}');

      // 2. Fetch modified documents
      final docs = await _firestoreQuery.fetchAllModifiedDocuments(
        collectionPath: collectionName,
        lastSyncTime: lastSyncTime,
        pageSize: pageSize,
      );

      log('📥 Fetched ${docs.length} modified documents');

      if (docs.isEmpty) {
        log('✅ No changes detected');
        await _updateSyncMetadata(syncKey);
        return SyncResult(
          success: true,
          totalFetched: 0,
          inserted: 0,
          updated: 0,
          deleted: 0,
        );
      }

      // 3. Convert to SQLite maps
      final records = docs.map((doc) => fromFirestore(doc)).toList();

      // 4. Separate active and deleted records
      final activeRecords = records.where((r) => r['is_deleted'] == 0).toList();
      final deletedRecords = records
          .where((r) => r['is_deleted'] == 1)
          .toList();

      // 5. UPSERT active records
      if (activeRecords.isNotEmpty) {
        await _upsertService.upsertRecords(
          tableName: tableName,
          records: activeRecords,
        );
        log('✅ Upserted ${activeRecords.length} active records');
      }

      // 6. Handle deleted records
      if (deletedRecords.isNotEmpty) {
        await _handleDeletedRecords(tableName, deletedRecords);
        log('🗑️ Processed ${deletedRecords.length} deleted records');
      }

      // 7. Update sync metadata
      await _updateSyncMetadata(syncKey);

      log('✅ Sync completed for $collectionName');

      return SyncResult(
        success: true,
        totalFetched: docs.length,
        inserted: activeRecords.length,
        updated: 0, // UPSERT handles both
        deleted: deletedRecords.length,
      );
    } catch (e, stackTrace) {
      log('❌ Sync error for $collectionName: $e');
      log('Stack trace: $stackTrace');

      return SyncResult(
        success: false,
        totalFetched: 0,
        inserted: 0,
        updated: 0,
        deleted: 0,
        error: e.toString(),
      );
    }
  }

  /// Sync multiple collections in sequence
  Future<List<SyncResult>> syncMultipleCollections(
    List<SyncCollectionConfig> configs,
  ) async {
    final results = <SyncResult>[];

    for (final config in configs) {
      final result = await syncCollection(
        collectionName: config.collectionName,
        tableName: config.tableName,
        syncKey: config.syncKey,
        fromFirestore: config.fromFirestore,
        parentDocId: config.parentDocId,
        subcollectionName: config.subcollectionName,
        pageSize: config.pageSize,
      );
      results.add(result);
    }

    return results;
  }

  /// Query active records from SQLite
  Future<List<T>> queryActive({
    required String tableName,
    required SQLiteToModelMapper<T> toModel,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final maps = await _upsertService.queryActive(
      tableName: tableName,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );

    return maps.map((map) => toModel(map)).toList();
  }

  /// Query a single active record
  Future<T?> queryActiveOne({
    required String tableName,
    required SQLiteToModelMapper<T> toModel,
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final map = await _upsertService.queryActiveOne(
      tableName: tableName,
      where: where,
      whereArgs: whereArgs,
    );

    if (map == null) return null;
    return toModel(map);
  }

  /// Handle deleted records
  Future<void> _handleDeletedRecords(
    String tableName,
    List<Map<String, dynamic>> deletedRecords,
  ) async {
    // Simply upsert with is_deleted = 1
    // This marks them as deleted in local DB
    await _upsertService.upsertRecords(
      tableName: tableName,
      records: deletedRecords,
    );
  }

  /// Update sync metadata
  Future<void> _updateSyncMetadata(String syncKey) async {
    await _dbHelper.updateSyncMetadata(
      syncKey: syncKey,
      lastSyncAt: DateTime.now(),
    );
  }
}

/// Configuration for syncing a collection
class SyncCollectionConfig {
  final String collectionName;
  final String tableName;
  final String syncKey;
  final FirestoreToSQLiteMapper fromFirestore;
  final String? parentDocId;
  final String? subcollectionName;
  final int pageSize;

  SyncCollectionConfig({
    required this.collectionName,
    required this.tableName,
    required this.syncKey,
    required this.fromFirestore,
    this.parentDocId,
    this.subcollectionName,
    this.pageSize = 100,
  });
}

/// Result of a sync operation
class SyncResult {
  final bool success;
  final int totalFetched;
  final int inserted;
  final int updated;
  final int deleted;
  final String? error;

  SyncResult({
    required this.success,
    required this.totalFetched,
    required this.inserted,
    required this.updated,
    required this.deleted,
    this.error,
  });

  @override
  String toString() {
    if (!success) {
      return 'SyncResult(success: false, error: $error)';
    }
    return 'SyncResult(fetched: $totalFetched, inserted: $inserted, updated: $updated, deleted: $deleted)';
  }
}
