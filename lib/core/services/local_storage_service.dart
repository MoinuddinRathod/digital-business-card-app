import 'package:get_storage/get_storage.dart';

import '../../utils/app_constant.dart';

class LocalStorageService {
  // instance of GetStorage
  final GetStorage storage = GetStorage();

  // here we store user id
  void storeUserID({required String userID}) {
    storage.write(USERID, userID);
  }

  // here we are storing the current logged in user data
  void storeUserData({required userID, required deviceID, required username}) {
    storage.write(USERID, userID);
    storage.write(USERNAME, username);
    storage.write(DEVICEID, deviceID);
    storage.write(IS_LOGGED_IN, true);
  }

  // here we are store default profile id
  void storeDefaultProfileId({required String profileId}) {
    storage.write(DEFAULT_PROFILE_ID, profileId);
  }

  // here we are getting user id
  String? getUserID() {
    return storage.read(USERID);
  }

  // here we are getting user name
  String? getUserName() {
    return storage.read(USERNAME);
  }

  // here we are getting device id
  String? getDeviceID() {
    return storage.read(DEVICEID);
  }

  // here we are getting default profile id
  String? getDefaultProfileId() {
    return storage.read(DEFAULT_PROFILE_ID);
  }

  // check is user logged in or not
  bool isLoggedIn() {
    return storage.read(IS_LOGGED_IN) == true;
  }

  // here we are removing the current logged in user data
  void removeUserData() {
    storage.remove(USERID);
    storage.remove(USERNAME);
    storage.remove(DEVICEID);
    storage.remove(IS_LOGGED_IN);
    storage.remove(DEFAULT_PROFILE_ID);
    storage.remove(IS_CONTACT_SYNCED);
    storage.remove('last_check');
    clearSyncRelatedStorage();
  }

  /// Clear sync-related keys so re-login triggers fresh fetch
  void clearSyncRelatedStorage() {
    storage.remove('last_profiles_sync');
    storage.remove('last_connections_sync');
    storage.remove('last_directories_sync');
  }

  void removeDefaultProfileID() {
    storage.remove(DEFAULT_PROFILE_ID);
  }

  // flag for sync contacts
  void storeSyncContactsFlag({required bool flag}) {
    storage.write(IS_CONTACT_SYNCED, flag);
  }

  // here we are getting sync contacts flag
  bool getSyncContactsFlag() {
    return storage.read(IS_CONTACT_SYNCED) == true;
  }

  // last check time
  void storeLastCheckTime({required int time}) {
    storage.write('last_check', time);
  }

  // get last chek time
  int getLastCheckTime() {
    return storage.read('last_check') ?? 0;
  }

  // Store last sync time for connections
  void storeLastConnectionsSyncTime({required DateTime time}) {
    storage.write('last_connections_sync', time.millisecondsSinceEpoch);
  }

  // Get last sync time for connections
  DateTime? getLastConnectionsSyncTime() {
    final timestamp = storage.read('last_connections_sync');
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // Store last sync time for directories
  void storeLastDirectoriesSyncTime({required DateTime time}) {
    storage.write('last_directories_sync', time.millisecondsSinceEpoch);
  }

  // Get last sync time for directories
  DateTime? getLastDirectoriesSyncTime() {
    final timestamp = storage.read('last_directories_sync');
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // Store last sync time for directory members
  void storeLastDirectoryMembersSyncTime(
      {required String directoryId, required DateTime time}) {
    storage.write('last_directory_members_sync_$directoryId',
        time.millisecondsSinceEpoch);
  }

  // Get last sync time for directory members
  DateTime? getLastDirectoryMembersSyncTime(String directoryId) {
    final timestamp = storage.read('last_directory_members_sync_$directoryId');
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // Store last sync time for profiles
  void storeLastProfilesSyncTime({required DateTime time}) {
    storage.write('last_profiles_sync', time.millisecondsSinceEpoch);
  }

  // Get last sync time for profiles
  DateTime? getLastProfilesSyncTime() {
    final timestamp = storage.read('last_profiles_sync');
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
}
