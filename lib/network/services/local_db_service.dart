import 'dart:developer';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../contact_sync/data/models/contact_model.dart';
import '../../utils/app_constant.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/directory_model.dart';
import '../../profile/models/user_profile_model.dart';

class DatabaseHelper {
  // make this a singleton class
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // only have a single app-wide reference to the database
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // this opens the database (and creates it if it doesn't exist)
  _initDatabase() async {
    String path = join(await getDatabasesPath(), 'digital_b_card.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await _createContactsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createProfileViewTrackingTable(db);
        }
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createContactsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $CONTACTS (
      contactId INTEGER PRIMARY KEY AUTOINCREMENT,
      displayName TEXT,
      phoneNumber TEXT,
      syncedAt TEXT NOT NULL,
      isConnected INTEGER ,
      isRegistered INTEGER ,
      registeredUid TEXT,
      profileImage TEXT,
      cardName TEXT,
      modifiedAt INTEGER
      )
    ''');

    // Directories table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS directories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  creator_id TEXT NOT NULL,

  admins TEXT NOT NULL,               -- JSON array
  view_only_member_ids TEXT,           -- JSON array

  member_count INTEGER DEFAULT 0,
  is_public INTEGER DEFAULT 1,

  created_at INTEGER NOT NULL,
  modified_at INTEGER NOT NULL,

  is_deleted INTEGER DEFAULT 0,
  synced_at INTEGER NOT NULL
);
    ''');

    // Directory members table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS directory_members (
  directory_id TEXT NOT NULL,
  user_id TEXT NOT NULL,

  role TEXT NOT NULL,                  -- admin | member | view_only
  selected_profile_id TEXT,

  joined_at INTEGER,
  modified_at INTEGER NOT NULL,

  is_deleted INTEGER DEFAULT 0,
  synced_at INTEGER NOT NULL,

  PRIMARY KEY (directory_id, user_id),
  FOREIGN KEY (directory_id) REFERENCES directories(id) ON DELETE CASCADE
);

    ''');

    // Index on directory_id for fast member lookups
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_directory_id ON directory_members(directory_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_modified_at ON directory_members(modified_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_is_deleted ON directory_members(is_deleted)',
    );

    // Connections table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS connections (
  user_id TEXT NOT NULL,
  target_user_id TEXT NOT NULL,

  phone_number TEXT,
  display_name TEXT,

  initiated_by TEXT,

  modified_at INTEGER NOT NULL,         -- Firestore updatedAt
  synced_at INTEGER NOT NULL,            -- Firestore sync time
  synced_at_local INTEGER NOT NULL,      -- Local cache sync time

  is_deleted INTEGER DEFAULT 0,
  special_profile_id TEXT,

  PRIMARY KEY (user_id, target_user_id)
);

    ''');

    // User profiles table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_profiles (
  user_id TEXT NOT NULL,
  profile_id TEXT NOT NULL,

  card_name TEXT,

  personal_info TEXT,                   -- JSON
  company_info TEXT,                    -- JSON
  additional_locations TEXT,            -- JSON array
  products_services TEXT,               -- JSON array
  social_links TEXT,                    -- JSON array
  customization TEXT,                   -- JSON

  theme_id TEXT,

  is_primary INTEGER DEFAULT 0,
  is_deleted INTEGER DEFAULT 0,

  scheduled_deletion_date INTEGER,

  modified_at INTEGER NOT NULL,
  synced_at INTEGER NOT NULL,

  PRIMARY KEY (user_id, profile_id)
);

    ''');

    // Sync metadata table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sync_metadata (
  sync_key TEXT PRIMARY KEY,             -- directories / members / profiles / connections
  last_full_sync_at INTEGER,
  last_incremental_sync_at INTEGER
);

    ''');

    await _createProfileViewTrackingTable(db);
    await _createIndexes(db);
  }

  Future<void> _createProfileViewTrackingTable(Database db) async {
    // Profile view tracking table - tracks when a user viewed another user's profile
    await db.execute('''
      CREATE TABLE IF NOT EXISTS profile_view_tracking (
  viewing_user_id TEXT NOT NULL,
  target_user_id TEXT NOT NULL,
  
  last_view_date TEXT NOT NULL,        -- Date in 'yyyy-MM-dd' format
  last_notification_sent_at INTEGER NOT NULL,  -- Timestamp in milliseconds
  
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  
  PRIMARY KEY (viewing_user_id, target_user_id)
);
    ''');

    // Index on viewing_user_id for fast lookups
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_profile_view_tracking_viewing_user_id ON profile_view_tracking(viewing_user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_profile_view_tracking_target_user_id ON profile_view_tracking(target_user_id)',
    );
  }

  // query to store contact in db
  Future<void> storeContact(ContactModel contact) async {
    final db = await database;
    final contactData = contact.toJson();
    // Set modifiedAt if not already set
    if (contactData['modifiedAt'] == null) {
      contactData['modifiedAt'] = DateTime.now().millisecondsSinceEpoch;
    }
    await db.insert(
      CONTACTS,
      contactData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // fetch all contacts
  Future<List<ContactModel>> getAllContacts({bool isRegistered = false}) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      CONTACTS,
      where: 'isRegistered = ?',
      whereArgs: [isRegistered ? 1 : 0],
    );
    return maps.map((e) => ContactModel.fromJson(e)).toList();
  }

  // fetch page count based on chunk size default chunk size is 100
  Future<int> getPageCount({int chunkSize = 100}) async {
    final db = await database;
    final count = await db.query(CONTACTS);
    return count.length ~/ chunkSize;
  }

  // fetch contacts in chunk
  Future<List<ContactModel>> getContactsInChunk({
    int chunkSize = 100,
    int offset = 0,
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      CONTACTS,
      limit: chunkSize,
      offset: offset,
    ); // fetch first 100 contacts
    return maps.map((e) => ContactModel.fromJson(e)).toList();
  }

  // update contact
  Future<void> updateContact(ContactModel contact) async {
    final db = await database;
    final contactData = contact.toJson();
    // Always update modifiedAt when updating
    contactData['modifiedAt'] = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      CONTACTS,
      contactData,
      where: 'contactId = ?',
      whereArgs: [contact.contactId],
    );
  }

  // update connect status
  Future<void> updateConnectStatus(
    String registeredUid,
    bool isConnected,
  ) async {
    final db = await database;
    await db.update(
      CONTACTS,
      {
        'isConnected': isConnected ? 1 : 0,
        'modifiedAt': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'registeredUid = ?',
      whereArgs: [registeredUid],
    );
  }

  // fetch contact by phone number
  Future<ContactModel?> getContactByPhoneNumber(String phoneNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      CONTACTS,
      where: 'phoneNumber = ?',
      whereArgs: [phoneNumber],
    );
    return maps.isNotEmpty ? ContactModel.fromJson(maps.first) : null;
  }

  // delete all contacts
  Future<void> deleteAllContacts() async {
    final db = await database;
    await db.delete(CONTACTS);
  }

  Future<void> _createIndexes(Database db) async {
    // Directories indexes
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directories_modified_at ON directories(modified_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directories_creator_id ON directories(creator_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directories_is_deleted ON directories(is_deleted)',
    );

    // Directory members indexes
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_directory_id ON directory_members(directory_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_user_id ON directory_members(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_modified_at ON directory_members(modified_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_directory_members_is_deleted ON directory_members(is_deleted)',
    );

    // Connections indexes
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_connections_user_id ON connections(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_connections_target_user_id ON connections(target_user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_connections_modified_at ON connections(modified_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_connections_is_deleted ON connections(is_deleted)',
    );

    // User profiles indexes
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profiles_user_id ON user_profiles(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profiles_profile_id ON user_profiles(profile_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profiles_is_primary ON user_profiles(is_primary)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profiles_modified_at ON user_profiles(modified_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profiles_is_deleted ON user_profiles(is_deleted)',
    );
  }

  // ==================== Directories ====================

  Future<void> saveDirectories(List<DirectoryModel> directories) async {
    final db = await database;
    final batch = db.batch();

    for (final dir in directories) {
      batch.insert(
        'directories',
        _directoryToMap(dir),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateDirectories(List<DirectoryModel> directories) async {
    final db = await database;
    final batch = db.batch();

    for (final dir in directories) {
      batch.update(
        'directories',
        _directoryToMap(dir),
        where: 'id = ?',
        whereArgs: [dir.id],
      );
    }

    await batch.commit(noResult: true);
  }

  /// Merge directories from remote: use local if unchanged, else update
  /// modifiedAt when data changed.
  Future<void> mergeDirectories(List<DirectoryModel> remote) async {
    if (remote.isEmpty) return;
    final localList = await getAllDirectories();
    final localById = {for (final d in localList) d.id!: d};
    final db = await database;
    final batch = db.batch();
    for (final dir in remote) {
      if (dir.id == null) continue;
      final local = localById[dir.id];
      final remoteMs = dir.modifiedAt?.millisecondsSinceEpoch;
      final localMs = local?.modifiedAt?.millisecondsSinceEpoch;
      if (local != null &&
          remoteMs != null &&
          localMs != null &&
          remoteMs == localMs) {
        continue;
      }
      batch.insert(
        'directories',
        _directoryToMap(dir),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<DirectoryModel>> getAllDirectories() async {
    final db = await database;
    final maps = await db.query(
      'directories',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'modified_at DESC',
    );

    return maps.map((map) => _directoryFromMap(map)).toList();
  }

  Future<DirectoryModel?> getDirectoryById(String id) async {
    final db = await database;
    final maps = await db.query(
      'directories',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _directoryFromMap(maps.first);
  }

  Future<void> markDirectoryAsDeleted(String id) async {
    final db = await database;
    await db.update(
      'directories',
      {'is_deleted': 1, 'synced_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== Directory Members ====================

  Future<void> saveDirectoryMembers(
    String directoryId,
    List<DirectoryMember> members,
  ) async {
    final db = await database;
    final batch = db.batch();

    for (final member in members) {
      batch.insert(
        'directory_members',
        _directoryMemberToMap(directoryId, member),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateDirectoryMembers(
    String directoryId,
    List<DirectoryMember> members,
  ) async {
    final db = await database;
    final batch = db.batch();

    for (final member in members) {
      // Use INSERT OR REPLACE (UPSERT) instead of UPDATE
      // This handles both new members and existing members correctly
      batch.insert(
        'directory_members',
        _directoryMemberToMap(directoryId, member),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Merge directory members: use local if unchanged, else update modifiedAt.
  Future<void> mergeDirectoryMembers(
    String directoryId,
    List<DirectoryMember> remote,
  ) async {
    if (remote.isEmpty) return;
    final localList = await getDirectoryMembers(directoryId);
    final localByUserId = {for (final m in localList) m.userId: m};
    final db = await database;
    final batch = db.batch();
    for (final member in remote) {
      final local = localByUserId[member.userId];
      final remoteMs = member.modifiedAt?.millisecondsSinceEpoch;
      final localMs = local?.modifiedAt?.millisecondsSinceEpoch;
      if (local != null &&
          remoteMs != null &&
          localMs != null &&
          remoteMs == localMs) {
        continue;
      }
      batch.insert(
        'directory_members',
        _directoryMemberToMap(directoryId, member),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Delete all members for a specific directory (for cleanup on directory removal)
  Future<void> deleteDirectoryMembers(String directoryId) async {
    final db = await database;
    await db.delete(
      'directory_members',
      where: 'directory_id = ?',
      whereArgs: [directoryId],
    );
    log('Deleted all members for directory: $directoryId');
  }

  /// Soft delete members (mark as deleted instead of removing)
  Future<void> softDeleteDirectoryMembers(
    String directoryId,
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) return;
    final db = await database;
    final batch = db.batch();

    for (final userId in userIds) {
      batch.update(
        'directory_members',
        {
          'is_deleted': 1,
          'modified_at': DateTime.now().millisecondsSinceEpoch,
          'synced_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'directory_id = ? AND user_id = ?',
        whereArgs: [directoryId, userId],
      );
    }

    await batch.commit(noResult: true);
    log('Soft deleted ${userIds.length} members from directory: $directoryId');
  }

  Future<List<DirectoryMember>> getDirectoryMembers(String directoryId) async {
    final db = await database;
    final maps = await db.query(
      'directory_members',
      where: 'directory_id = ? AND is_deleted = ?',
      whereArgs: [directoryId, 0],
      orderBy: 'modified_at DESC',
    );

    return maps.map((map) => _directoryMemberFromMap(map)).toList();
  }

  Future<DirectoryMember?> getDirectoryMember(
    String directoryId,
    String userId,
  ) async {
    final db = await database;
    final maps = await db.query(
      'directory_members',
      where: 'directory_id = ? AND user_id = ? AND is_deleted = ?',
      whereArgs: [directoryId, userId, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _directoryMemberFromMap(maps.first);
  }

  // ==================== Connections ====================

  Future<void> saveConnections(List<Map<String, dynamic>> connections) async {
    final db = await database;
    final batch = db.batch();

    for (final conn in connections) {
      batch.insert(
        'connections',
        _connectionToMap(conn),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> updateConnections(List<Map<String, dynamic>> connections) async {
    final db = await database;
    final batch = db.batch();

    for (final conn in connections) {
      batch.update(
        'connections',
        _connectionToMap(conn),
        where: 'user_id = ? AND target_user_id = ?',
        whereArgs: [conn['user_id'], conn['target_user_id']],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getAllConnections(String userId) async {
    final db = await database;
    final maps = await db.query(
      'connections',
      where: 'user_id = ? AND is_deleted = ?',
      whereArgs: [userId, 0],
      orderBy: 'modified_at DESC',
    );

    return maps.map((map) => _connectionFromMap(map)).toList();
  }

  Future<Map<String, dynamic>?> getConnection(
    String userId,
    String targetUserId,
  ) async {
    final db = await database;
    final maps = await db.query(
      'connections',
      where: 'user_id = ? AND target_user_id = ? AND is_deleted = ?',
      whereArgs: [userId, targetUserId, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _connectionFromMap(maps.first);
  }

  /// Merge connections: use local if unchanged, else update modifiedAt.
  Future<void> mergeConnections(
    String userId,
    List<Map<String, dynamic>> remote,
  ) async {
    if (remote.isEmpty) return;
    final localList = await getAllConnections(userId);
    final localByTarget = {
      for (final c in localList) c['target_user_id'] as String: c,
    };
    final db = await database;
    final batch = db.batch();
    for (final conn in remote) {
      log(
        "connection to save before:::---->>>> ${conn['special_profile_id'].toString()}",
      );
      final tid = conn['target_user_id'] as String?;
      if (tid == null) continue;
      final local = localByTarget[tid];

      final remoteTs = conn['modifiedAt'];
      final remoteMs = remoteTs is Timestamp
          ? remoteTs.millisecondsSinceEpoch
          : remoteTs as int?;

      final localMs = local?['modifiedAt'] as int?;

      final localSpecial = local?['special_profile_id'];
      final remoteSpecial = conn['special_profile_id'];

      final shouldSkip =
          local != null &&
          remoteMs != null &&
          localMs != null &&
          remoteMs == localMs &&
          localSpecial == remoteSpecial;

      if (shouldSkip) continue;
      log(
        "connection to save after:::---->>>> ${conn['special_profile_id'].toString()}",
      );
      batch.insert(
        'connections',
        _connectionToMap(conn),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ==================== User Profiles ====================

  Future<void> saveProfiles(List<UserProfileModel> profiles) async {
    try {
      final db = await database;
      final batch = db.batch();

      for (final profile in profiles) {
        if (profile.userId == null || profile.profileId == null) continue;
        batch.insert(
          'user_profiles',
          _profileToMap(profile),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    } catch (e) {
      log('error (saveProfiles) : : : : : : :${e.toString()}');
    }
  }

  Future<void> updateProfiles(List<UserProfileModel> profiles) async {
    final db = await database;
    final batch = db.batch();

    for (final profile in profiles) {
      if (profile.userId == null || profile.profileId == null) continue;
      batch.update(
        'user_profiles',
        _profileToMap(profile),
        where: 'user_id = ? AND profile_id = ?',
        whereArgs: [profile.userId, profile.profileId],
      );
    }

    await batch.commit(noResult: true);
  }

  /// Merge profiles: use local if unchanged, else update modifiedAt.
  Future<void> mergeProfiles(
    String userId,
    List<UserProfileModel> remote,
  ) async {
    if (remote.isEmpty) {
      log('mergeProfiles: remote list is empty');
      return;
    }
    log(
      'mergeProfiles: Starting merge for userId=$userId, remote count=${remote.length}',
    );
    final localList = await getProfiles(userId);
    log('mergeProfiles: Found ${localList.length} local profiles');
    final localById = {for (final p in localList) p.profileId!: p};
    final db = await database;
    final batch = db.batch();
    int skipped = 0;
    int toInsert = 0;
    for (final profile in remote) {
      if (profile.userId == null || profile.profileId == null) {
        log('mergeProfiles: Skipping profile with null userId or profileId');
        continue;
      }
      final local = localById[profile.profileId];
      final remoteMs = profile.modifiedAt?.millisecondsSinceEpoch;
      final localMs = local?.modifiedAt?.millisecondsSinceEpoch;
      if (local != null &&
          remoteMs != null &&
          localMs != null &&
          remoteMs == localMs) {
        log('mergeProfiles: Skipping unchanged profile ${profile.profileId}');
        skipped++;
        continue;
      }
      log(
        'mergeProfiles: Will insert/update profile ${profile.profileId}, userId=${profile.userId}, modifiedAt=${profile.modifiedAt}',
      );
      toInsert++;
      batch.insert(
        'user_profiles',
        _profileToMap(profile),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    log(
      'mergeProfiles: Committing batch - toInsert=$toInsert, skipped=$skipped',
    );
    await batch.commit(noResult: true);
    log('mergeProfiles: ✅ Batch committed successfully');
  }

  Future<List<UserProfileModel>> getProfiles(String userId) async {
    final db = await database;
    final maps = await db.query(
      'user_profiles',
      where: 'user_id = ? AND is_deleted = ?',
      whereArgs: [userId, 0],
      orderBy: 'is_primary DESC, modified_at DESC',
    );

    return maps.map((map) => _profileFromMap(map)).toList();
  }

  Future<UserProfileModel?> getProfile(String userId, String profileId) async {
    final db = await database;
    final maps = await db.query(
      'user_profiles',
      where: 'user_id = ? AND profile_id = ? AND is_deleted = ?',
      whereArgs: [userId, profileId, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return _profileFromMap(maps.first);
  }

  Future<UserProfileModel?> getPrimaryProfile(String userId) async {
    final db = await database;
    final maps = await db.query(
      'user_profiles',
      where: 'user_id = ? AND is_primary = ? AND is_deleted = ?',
      whereArgs: [userId, 1, 0],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      log('✅ Primary profile found locally for userId=$userId');
      return _profileFromMap(maps.first);
    }

    // Fallback: Check Firestore if not found locally
    log('⚠️ Primary profile not found locally, checking Firestore...');
    final firestore = FirebaseFirestore.instance;
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('profiles')
          .where('isPrimary', isEqualTo: true)
          .where('isDeleted', isEqualTo: false)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        log('✅ Primary profile found in Firestore for userId=$userId');
        final profile = UserProfileModel.fromFirestore(
          snapshot.docs.first.data(),
        );
        // Save to local database for future use
        await saveProfiles([profile]);
        return profile;
      }

      log('❌ Primary profile not found in Firestore either');
      return null;
    } catch (e) {
      log('ERROR fetching primary profile from Firestore: $e');
      return null;
    }
  }

  // ==================== Sync Metadata ====================

  Future<void> updateSyncMetadata({
    required String syncKey,
    DateTime? lastFullSyncAt,
    DateTime? lastSyncAt,
  }) async {
    final db = await database;
    final row = <String, dynamic>{'sync_key': syncKey};
    if (lastFullSyncAt != null) {
      row['last_full_sync_at'] = lastFullSyncAt.millisecondsSinceEpoch;
    }
    if (lastSyncAt != null) {
      row['last_incremental_sync_at'] = lastSyncAt.millisecondsSinceEpoch;
    }
    await db.insert(
      'sync_metadata',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DateTime?> getLastFullSyncDate(String syncKey) async {
    final db = await database;
    final maps = await db.query(
      'sync_metadata',
      where: 'sync_key = ?',
      whereArgs: [syncKey],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    final timestamp = maps.first['last_full_sync_at'] as int?;
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  Future<DateTime?> getLastSyncTimestamp(String syncKey) async {
    final db = await database;
    final maps = await db.query(
      'sync_metadata',
      where: 'sync_key = ?',
      whereArgs: [syncKey],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    final timestamp = maps.first['last_incremental_sync_at'] as int?;
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  Future<void> clearSyncMetadata() async {
    final db = await database;
    await db.delete('sync_metadata');
  }

  // ==================== Utility Methods ====================

  Future<void> deleteAllData() async {
    final db = await database;
    try {
      // Delete in order: respect foreign key constraints
      await db.delete(
        'directory_members',
      ); // Delete members first (has FK to directories)
      await db.delete('connections');
      await db.delete('user_profiles');
      await db.delete('directories'); // Delete directories last
      log('All local data deleted successfully');
    } catch (e) {
      log('Error deleting all data: $e');
      rethrow;
    }
  }

  /// Verify directory members are persisted correctly (debugging utility)
  Future<Map<String, int>> verifyMembersCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT directory_id, COUNT(*) as count FROM directory_members WHERE is_deleted = 0 GROUP BY directory_id',
    );
    final counts = <String, int>{};
    for (final row in result) {
      counts[row['directory_id'] as String] = row['count'] as int;
    }
    return counts;
  }

  // ==================== Map Conversion Methods ====================

  Map<String, dynamic> _directoryToMap(DirectoryModel dir) {
    return {
      'id': dir.id,
      'name': dir.name,
      'description': dir.description,
      'creator_id': dir.creatorId,
      'admins': jsonEncode(dir.admins),
      'view_only_member_ids': jsonEncode(dir.viewOnlyMemberIds),
      'member_count': dir.memberCount,
      'is_public': dir.isPublic ? 1 : 0,
      'created_at': dir.createdAt?.millisecondsSinceEpoch,
      'modified_at': dir.modifiedAt?.millisecondsSinceEpoch ?? 0,
      'is_deleted': 0,
      'synced_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  DirectoryModel _directoryFromMap(Map<String, dynamic> map) {
    return DirectoryModel(
      id: map['id'] as String?,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      creatorId: map['creator_id'] as String,
      admins: List<String>.from(jsonDecode(map['admins'] as String)),
      viewOnlyMemberIds: map['view_only_member_ids'] != null
          ? List<String>.from(jsonDecode(map['view_only_member_ids'] as String))
          : [],
      memberCount: map['member_count'] as int? ?? 0,
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      modifiedAt: map['modified_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['modified_at'] as int)
          : null,
    );
  }

  Map<String, dynamic> _directoryMemberToMap(
    String directoryId,
    DirectoryMember member,
  ) {
    return {
      'directory_id': directoryId,
      'user_id': member.userId,
      'role': member.role,
      'selected_profile_id': member.selectedProfileId,
      'joined_at': member.joinedAt?.millisecondsSinceEpoch,
      'modified_at': member.modifiedAt?.millisecondsSinceEpoch ?? 0,
      'is_deleted': 0,
      'synced_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  DirectoryMember _directoryMemberFromMap(Map<String, dynamic> map) {
    return DirectoryMember(
      userId: map['user_id'] as String,
      role: map['role'] as String,
      selectedProfileId: map['selected_profile_id'] as String?,
      joinedAt: map['joined_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['joined_at'] as int)
          : null,
      modifiedAt: map['modified_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['modified_at'] as int)
          : null,
    );
  }

  Map<String, dynamic> _connectionToMap(Map<String, dynamic> conn) {
    return {
      'user_id': conn['user_id'] as String,
      'target_user_id': conn['target_user_id'] as String,
      'phone_number': conn['phoneNumber'] as String?,
      'display_name': conn['displayName'] as String?,
      'synced_at': (conn['syncedAt'] as Timestamp?)?.millisecondsSinceEpoch,
      'modified_at':
          (conn['modifiedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0,
      'initiated_by': conn['initiatedBy'] as String?,
      'is_deleted': 0,
      'special_profile_id': conn['special_profile_id'] as String?,
      'synced_at_local': DateTime.now().millisecondsSinceEpoch,
    };
  }

  Map<String, dynamic> _connectionFromMap(Map<String, dynamic> map) {
    return {
      'user_id': map['user_id'],
      'target_user_id': map['target_user_id'],
      'phoneNumber': map['phone_number'],
      'displayName': map['display_name'],
      'syncedAt': map['synced_at'],
      'modifiedAt': map['modified_at'],
      'initiatedBy': map['initiated_by'],
      'special_profile_id': map['special_profile_id'],
    };
  }

  Map<String, dynamic> _profileToMap(UserProfileModel profile) {
    return {
      'user_id': profile.userId,
      'profile_id': profile.profileId,
      'card_name': profile.cardName,
      'personal_info': jsonEncode(profile.personalInfo?.toJson()),
      'company_info': jsonEncode(profile.companyInfo?.toJson()),
      'additional_locations': jsonEncode(
        profile.additionalLocations?.map((e) => e.toJson()).toList(),
      ),
      'products_services': jsonEncode(
        profile.productsServices?.map((e) => e.toJson()).toList(),
      ),
      'social_links': jsonEncode(
        profile.socialLinks?.map((e) => e.toJson()).toList(),
      ),
      'customization': jsonEncode(profile.customization?.toJson()),
      'theme_id': profile.themeId,
      'is_primary': profile.isPrimary ? 1 : 0,
      'is_deleted': profile.isDeleted ? 1 : 0,
      'scheduled_deletion_date':
          profile.scheduledDeletionDate?.millisecondsSinceEpoch,
      'modified_at': profile.modifiedAt?.millisecondsSinceEpoch ?? 0,
      'synced_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  UserProfileModel _profileFromMap(Map<String, dynamic> map) {
    // This is a simplified version - you'll need to implement full deserialization
    // based on your UserProfileModel structure

    return UserProfileModel.fromJson({
      'user_id': map['user_id'],
      'profile_id': map['profile_id'],
      'card_name': map['card_name'],
      'personalInfo': map['personal_info'] != null
          ? jsonDecode(map['personal_info'] as String)
          : null,
      'companyInfo': map['company_info'] != null
          ? jsonDecode(map['company_info'] as String)
          : null,
      'additionalLocations': map['additional_locations'] != null
          ? jsonDecode(map['additional_locations'] as String)
          : null,
      'productsServices': map['products_services'] != null
          ? jsonDecode(map['products_services'] as String)
          : null,
      'socialLinks': map['social_links'] != null
          ? jsonDecode(map['social_links'] as String)
          : null,
      'customization': map['customization'] != null
          ? jsonDecode(map['customization'] as String)
          : null,
      'themeId': map['theme_id'],
      'isPrimary': map['is_primary'],

      'isDeleted': map['is_deleted'],
      'scheduledDeletionDate': map['scheduled_deletion_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['scheduled_deletion_date'] as int,
            )
          : null,
      'modifiedAt': map['modified_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['modified_at'] as int)
          : null,
    });
  }

  Future<void> deleteConnection(String myUid, String targetUserId) async {
    final db = await database;
    await db.delete(
      'connections',
      where: 'user_id = ? AND target_user_id = ?',
      whereArgs: [myUid, targetUserId],
    );
  }

  // for fetching selected profile id for a connection
  Future<String?> fetchSelectedProfileId({required String userId}) async {
    final db = await database;

    final result = await db.query(
      'directory_members',
      columns: ['selected_profile_id'],
      where: 'user_id = ? AND  is_deleted = 0',
      whereArgs: [userId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first['selected_profile_id'] as String?;
  }

  Future<UserProfileModel?> fetchUserProfileBySelectedProfile({
    required String userId,
    required String targetUserId,
  }) async {
    try {
      final selectedProfileId = await fetchSelectedProfileId(
        userId: targetUserId,
      );

      if (selectedProfileId == null) return null;

      final db = await database;

      final result = await db.query(
        'user_profiles',
        where: 'user_id = ? AND profile_id = ? AND is_deleted = 0',
        whereArgs: [targetUserId, selectedProfileId],
        limit: 1,
      );

      if (result.isNotEmpty) {
        log('✅ Selected profile found locally for userId=$targetUserId');
        return _profileFromMap(result.first);
      }

      // Fallback: Check Firestore if not found locally
      log('⚠️ Selected profile not found locally, checking Firestore...');
      final firestore = FirebaseFirestore.instance;
      final profileDoc = await firestore
          .collection('users')
          .doc(targetUserId)
          .collection('profiles')
          .doc(selectedProfileId)
          .get();

      if (profileDoc.exists) {
        log('✅ Selected profile found in Firestore for userId=$targetUserId');
        final profile = UserProfileModel.fromFirestore(
          profileDoc.data() as Map<String, dynamic>,
        );
        // Save to local database for future use
        await saveProfiles([profile]);
        return profile;
      }

      log('❌ Selected profile not found in Firestore either');
      return null;
    } catch (e) {
      log(
        "ERROR :::: (fetchUserProfileBySelectedProfile) --->>> $e.toString()",
      );
    }
    return null;
  }

  /// Profile View Tracking Methods

  /// Check if a notification should be sent for profile view
  /// Returns true if:
  /// - This is the first time viewing this profile today, or
  /// - The last notification was sent on a different day
  Future<bool> shouldSendProfileViewNotification({
    required String viewingUserId,
    required String targetUserId,
  }) async {
    final db = await database;
    final today = _getDateString(DateTime.now());

    final result = await db.query(
      'profile_view_tracking',
      where: 'viewing_user_id = ? AND target_user_id = ?',
      whereArgs: [viewingUserId, targetUserId],
      limit: 1,
    );

    if (result.isEmpty) {
      // First time viewing this profile
      return true;
    }

    final lastViewDate = result.first['last_view_date'] as String;

    // If the last view was on a different day, send notification
    return lastViewDate != today;
  }

  /// Track profile view and update notification timestamp
  /// This should be called after a notification is sent
  Future<void> trackProfileView({
    required String viewingUserId,
    required String targetUserId,
  }) async {
    final db = await database;
    final today = _getDateString(DateTime.now());
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.insert('profile_view_tracking', {
      'viewing_user_id': viewingUserId,
      'target_user_id': targetUserId,
      'last_view_date': today,
      'last_notification_sent_at': now,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get date string in 'yyyy-MM-dd' format
  String _getDateString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Clear all profile view tracking for a user (e.g., on logout)
  Future<void> clearProfileViewTracking(String userId) async {
    final db = await database;
    await db.delete(
      'profile_view_tracking',
      where: 'viewing_user_id = ? OR target_user_id = ?',
      whereArgs: [userId, userId],
    );
  }
}
