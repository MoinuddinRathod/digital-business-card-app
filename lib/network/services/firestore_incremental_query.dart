import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic Firestore incremental query service
/// Fetches only documents modified since last sync
class FirestoreIncrementalQuery {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fetch documents modified since lastSyncTime
  ///
  /// [collectionPath] - Firestore collection path (e.g., 'fruits')
  /// [lastSyncTime] - Last sync timestamp (null for first sync)
  /// [pageSize] - Number of documents per page (default: 100)
  /// [parentDocId] - Optional parent document ID for subcollections
  /// [subcollectionPath] - Optional subcollection path for nested queries
  ///
  /// Returns list of document snapshots
  Future<List<DocumentSnapshot>> fetchModifiedDocuments({
    required String collectionPath,
    DateTime? lastSyncTime,
    int pageSize = 100,
    String? parentDocId,
    String? subcollectionPath,
  }) async {
    Query query;

    // Build base query
    if (parentDocId != null && subcollectionPath != null) {
      // Subcollection query (e.g., users/{userId}/profiles)
      query = _db
          .collection(collectionPath)
          .doc(parentDocId)
          .collection(subcollectionPath);
    } else {
      // Root collection query
      query = _db.collection(collectionPath);
    }

    // Add incremental filter if lastSyncTime exists
    if (lastSyncTime != null) {
      query = query.where(
        'modifiedAt',
        isGreaterThan: Timestamp.fromDate(lastSyncTime),
      );
    }

    // Add ordering and limit
    query = query.orderBy('modifiedAt', descending: false).limit(pageSize);

    final snapshot = await query.get();
    return snapshot.docs;
  }

  /// Fetch documents in batches with pagination
  /// Useful for large collections
  Future<List<DocumentSnapshot>> fetchModifiedDocumentsPaginated({
    required String collectionPath,
    DateTime? lastSyncTime,
    int pageSize = 100,
    DocumentSnapshot? startAfterDoc,
  }) async {
    Query query = _db.collection(collectionPath);

    if (lastSyncTime != null) {
      query = query.where(
        'modifiedAt',
        isGreaterThan: Timestamp.fromDate(lastSyncTime),
      );
    }

    query = query.orderBy('modifiedAt', descending: false);

    if (startAfterDoc != null) {
      query = query.startAfterDocument(startAfterDoc);
    }

    query = query.limit(pageSize);

    final snapshot = await query.get();
    return snapshot.docs;
  }

  /// Fetch all modified documents across multiple pages
  /// Automatically handles pagination
  Future<List<DocumentSnapshot>> fetchAllModifiedDocuments({
    required String collectionPath,
    DateTime? lastSyncTime,
    int pageSize = 100,
  }) async {
    final allDocs = <DocumentSnapshot>[];
    DocumentSnapshot? lastDoc;

    while (true) {
      final docs = await fetchModifiedDocumentsPaginated(
        collectionPath: collectionPath,
        lastSyncTime: lastSyncTime,
        pageSize: pageSize,
        startAfterDoc: lastDoc,
      );

      if (docs.isEmpty) break;

      allDocs.addAll(docs);
      lastDoc = docs.last;

      // If we got fewer docs than pageSize, we're done
      if (docs.length < pageSize) break;
    }

    return allDocs;
  }

  /// Fetch documents by IDs with incremental filter
  /// Useful for fetching specific documents that may have changed
  Future<List<DocumentSnapshot>> fetchDocumentsByIds({
    required String collectionPath,
    required List<String> documentIds,
    DateTime? lastSyncTime,
  }) async {
    if (documentIds.isEmpty) return [];

    final allDocs = <DocumentSnapshot>[];

    // Firestore 'in' query supports max 30 items
    for (int i = 0; i < documentIds.length; i += 30) {
      final chunk = documentIds.skip(i).take(30).toList();

      Query query = _db
          .collection(collectionPath)
          .where(FieldPath.documentId, whereIn: chunk);

      if (lastSyncTime != null) {
        query = query.where(
          'modifiedAt',
          isGreaterThan: Timestamp.fromDate(lastSyncTime),
        );
      }

      final snapshot = await query.get();
      allDocs.addAll(snapshot.docs);
    }

    return allDocs;
  }
}
