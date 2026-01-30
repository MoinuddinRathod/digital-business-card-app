import 'dart:async';
import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_b_card_demo/profile/controllers/profile_setup_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/app_routes.dart';
import '../../core/services/device_info_service.dart';
import '../../core/services/local_storage_service.dart';
import '../../network/controllers/directory_controller.dart';
import '../../network/controllers/network_controller.dart';
import '../../network/services/sync_manager.dart';
import '../../notifications/services/notification_service.dart';
import '../../utils/app_constant.dart';
import '../../contact_sync/presentation/controllers/contact_sync_controller.dart';
import '../../widgets/app_snackbars.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final usersCollectionRef = FirebaseFirestore.instance.collection(USERS);

  RxBool isLoading = false.obs;
  RxBool isEnable = false.obs;
  Rx<TextEditingController> otpController = TextEditingController().obs;

  // form  key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  StreamSubscription<DocumentSnapshot>? _userSubscription;
  bool isVerifyingOtp = false;

  final appLinks = AppLinks();

  @override
  void onInit() {
    super.onInit();
    startUserWatcher();
    appLinks.uriLinkStream.listen((uri) {
      log("uri::::::::: ------>>>>> $uri");
    });
  }

  @override
  void onClose() {
    _userSubscription?.cancel();
    super.onClose();
  }

  // Real-time User Watcher
  void startUserWatcher() {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        // User logged in: Start listening to Firestore doc
        _userSubscription?.cancel();
        _userSubscription = usersCollectionRef
            .doc(user.uid)
            .snapshots()
            .listen(_userListener);
      } else {
        // User logged out: Cancel listener
        _userSubscription?.cancel();
      }
    });
  }

  void _userListener(DocumentSnapshot doc) {
    // If we are in the middle of verifying OTP (signup/login flow),
    // we should NOT force logout if doc is missing OR if it is temporarily marked deleted (before restore).
    if (isVerifyingOtp) {
      if (!doc.exists) return;
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && data['isDeleted'] == true) return;
    }

    if (!doc.exists) {
      // User document deleted -> Force logout
      _handleForceLogout();
      return;
    }

    final data = doc.data() as Map<String, dynamic>?;
    if (data != null && data['isDeleted'] == true) {
      // User marked as deleted -> Force logout
      _handleForceLogout();
    }
  }

  Future<void> _handleForceLogout() async {
    _userSubscription?.cancel();
    phoneNumber = '';
    phoneController.clear();
    otpController.value.clear();

    await _auth.signOut();
    await SyncManager().clearLocalData();
    LocalStorageService().removeUserData();

    // Clear Controllers
    Get.delete<ContactSyncController>(force: true);
    Get.delete<ProfileSetupController>(force: true);
    Get.delete<NetworkController>(force: true);
    Get.delete<DirectoryController>(force: true);

    Get.offAllNamed(AppRoutes.loginScreen);
  }

  // sign in with phone
  final TextEditingController phoneController = TextEditingController();
  void onContinuePressed() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    final phone = phoneController.text.trim();

    phoneNumber = '+91$phone';
    isLoading.value = true;
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto verification completed on Android
        await _auth.signInWithCredential(credential);
        AppSnackbars.showSuccess(message: 'Phone number auto verified');
        isLoading.value = false;
      },
      verificationFailed: (FirebaseAuthException e) {
        AppSnackbars.showError(
          message: 'Try again or enter valid phone number',
        );
        isLoading.value = false;
      },
      codeSent: (String verId, int? resendToken) {
        verificationId = verId;
        isLoading.value = false;
        startTimer();
        AppSnackbars.showInfo(message: 'Code sent to $phoneNumber');
        changeScreen();
        autoFillOtp();
      },
      codeAutoRetrievalTimeout: (String verId) {
        verificationId = verId;
      },
    );
  }

  String verificationId = '';
  String phoneNumber = '';

  var secondsRemaining = 60.obs;
  Timer? _timer;

  void startTimer() {
    secondsRemaining.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value == 0) {
        timer.cancel();
      } else {
        secondsRemaining.value--;
      }
    });
  }

  // verify otp
  Future<void> verifyOtp() async {
    if (otpController.value.text.length != 6) {
      AppSnackbars.showError(message: 'Please enter a valid 6-digit OTP');
      return;
    }

    isLoading.value = true;
    isVerifyingOtp = true; // Start Critical Section
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.value.text,
      );
      await _auth.signInWithCredential(credential);
      AppSnackbars.showSuccess(message: 'Phone number verified!');
      LocalStorageService().storeUserID(userID: _auth.currentUser!.uid);

      await checkUser();
      bool hasDefaultProfile = await checkUserDefaultProfile();
      if (hasDefaultProfile) {
        Get.offAllNamed(AppRoutes.dashboardScreen);
        // Trigger sync for existing users who might have missed it or re-installed
        Get.put(ContactSyncController()).triggerSync();
        // Trigger full sync on login to ensure fresh data
        SyncManager().performFullSyncOnLogin().catchError((e) {
          log("Sync error after login: $e");
        });
      } else {
        await addNewUser();
        changeScreen();
      }
    } on FirebaseAuthException catch (e) {
      AppSnackbars.showError(message: e.message ?? 'Invalid OTP');
    } finally {
      isLoading.value = false;
      isVerifyingOtp = false; // End Critical Section
    }
  }

  // resend otp after time out
  Future<void> resendOtp() async {
    if (phoneNumber.isEmpty) return;

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {
        AppSnackbars.showError(message: e.message ?? 'Verification failed');
      },
      codeSent: (String newVerificationId, int? resendToken) {
        verificationId = newVerificationId;
        startTimer();
        AppSnackbars.showInfo(
          message: 'A new OTP has been sent to $phoneNumber',
        );
      },
      codeAutoRetrievalTimeout: (String vId) {
        verificationId = vId;
      },
    );
  }

  // fill auto
  Future<void> autoFillOtp() async {
    Future.delayed(Duration(seconds: 2), () {
      otpController.value.text = '123456';
    }).then((value) async {
      await verifyOtp();
    });
  }

  // page controller
  PageController pageController = PageController(initialPage: 0);
  changeScreen() {
    pageController.nextPage(
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  // checkUser
  Future<void> checkUser() async {
    try {
      final doc = await usersCollectionRef.doc(_auth.currentUser!.uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;

        // 1. Check for Soft Deletion
        if (data['isDeleted'] == true) {
          Timestamp? scheduledDate = data['scheduledDeletionDate'];

          // Check if grace period expired (45 days)
          if (scheduledDate != null) {
            final expiration = scheduledDate.toDate();
            if (DateTime.now().isAfter(expiration)) {
              // Grace period over -> DELETE PERMANENTLY
              await _performPermanentDeletion();
              // Treat as new user from here
              return;
            }
          }

          // Grace period active -> SILENT AUTO-RESTORE
          await usersCollectionRef.doc(_auth.currentUser!.uid).update({
            'isDeleted': false,
            'scheduledDeletionDate': null,
          });
          // Proceed as normal user
        }

        LocalStorageService().storeUserData(
          userID: _auth.currentUser!.uid,
          deviceID: data[DEVICEID],
          username: data[USERNAME],
        );
        log(
          ': : : : : :storage write success!!!! ${data[USERNAME].toString()}',
        );
      }
    } catch (e) {
      log("error occured :: : : ${e.toString()}");
    }
  }

  // check user if user already logged in
  Future<bool> checkUserDefaultProfile() async {
    bool hasDefaultProfile = false;

    final doc = await usersCollectionRef
        .doc(_auth.currentUser!.uid)
        .collection("profiles")
        .where('isPrimary', isEqualTo: 1)
        .get();
    if (doc.docs.isNotEmpty) {
      var docData = doc.docs.first.data() as Map;

      docData.forEach((key, value) {
        if (key == 'profile_id') {
          if (value != null) {
            LocalStorageService().storeDefaultProfileId(profileId: value);
            hasDefaultProfile = true;
          } else {
            hasDefaultProfile = false;
          }
        }
      });
    }
    return hasDefaultProfile;
  }

  // add to users collection for new user
  Future<void> addNewUser() async {
    if (_auth.currentUser == null) return;
    String deviceID = await DeviceInfoService().getDeviceId() ?? '';

    // check if user already exists
    final doc = await usersCollectionRef.doc(_auth.currentUser!.uid).get();
    if (doc.exists) {
      return;
    }

    LocalStorageService().storeUserData(
      userID: _auth.currentUser!.uid,
      deviceID: deviceID,
      username: phoneNumber,
    );
    if (deviceID.isNotEmpty) {
      await usersCollectionRef.doc(_auth.currentUser!.uid).set({
        USERNAME: phoneNumber,
        USERID: _auth.currentUser!.uid,
        DEVICEID: deviceID,
        TIMESTAMP: Timestamp.fromMicrosecondsSinceEpoch(
          DateTime.now().microsecondsSinceEpoch,
        ),
        "createdCardCount": 1,
      });
      // Trigger Contact Sync for new user
      Get.put(ContactSyncController()).triggerSync();
      final token = NotificationService.token;
      if (token.isNotEmpty) {
        NotificationService.saveTokenToFirestore(token);
      }
    }
  }

  // logout
  Future<void> logout() async {
    try {
      await _handleForceLogout();
    } catch (e) {
      AppSnackbars.showError(message: 'Failed to logout');
    }
  }

  // account delete (Soft Delete)
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    log("this is user that will be deleted : ${_auth.currentUser}");
    if (user == null) return;

    try {
      final uid = user.uid;

      final userDoc = await usersCollectionRef.doc(uid).get();
      final currentUser = UserModel.fromFirestore(userDoc);

      // Calculate 45 days from now

      final expirationDate = DateTime.now().add(const Duration(days: 45));
      currentUser.scheduledDeletionDate = expirationDate;
      currentUser.isDeleted = true;
      // Just mark as deleted and schedule
      await usersCollectionRef.doc(uid).set({
        "deletedAt": FieldValue.serverTimestamp(),
        ...currentUser.toMap(),
      });

      // Log out
      await _handleForceLogout();
      AppSnackbars.showSuccess(
        message: 'Your account will be permanently deleted in 45 days',
      );
    } catch (e) {
      log("Delete Account Error: $e");
      AppSnackbars.showError(
        message: 'Failed to delete account. Please try again',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Permanent Delete (Internal)
  Future<void> _performPermanentDeletion() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final uid = user.uid;
      final batch = FirebaseFirestore.instance.batch();
      final userDocRef = usersCollectionRef.doc(uid);

      // 1. Anonymize/Delete User Doc Data
      // We might just delete the doc entirely if we want fresh start,
      // BUT to keep ID reserved or just clear data:
      // Let's delete it so 'addNewUser' sees it as fresh?
      // User requested: "create new one same as new user come to app"
      // So we should DELETE the user document.

      batch.delete(userDocRef);

      // 2. Delete/Anonymize Profiles
      final profilesSnapshot = await userDocRef.collection('profiles').get();
      for (var doc in profilesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 3. Update Connections (Reciprocal) - "My Connections"
      // Valid optimization: Anonymize the reciprocal side so they don't have broken link?
      // OR just delete it so it vanishes from their list. User requested "delete from his connections also".
      // Use DELETE for Reciprocal.
      final connectionsSnapshot = await userDocRef
          .collection('connections')
          .get();
      for (var connDoc in connectionsSnapshot.docs) {
        final targetUid = connDoc.id;
        final targetRef = usersCollectionRef
            .doc(targetUid)
            .collection('connections')
            .doc(uid);
        batch.delete(targetRef);
      }

      await batch.commit();

      // Note: We do NOT delete the Auth User here because they just logged in!
      // We just cleared their data so they start fresh.
      // We also need to clear local storage to ensure fresh start.
      LocalStorageService().removeUserData();
    } catch (e) {
      log("Permanent Deletion Error: $e");
      // Proceed safely
    }
  }
}
