import 'package:digital_b_card_demo/profile/models/user_profile_model.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:digital_b_card_demo/utils/app_textstyles.dart';
import 'package:digital_b_card_demo/widgets/global_bg.dart';
import '../../core/services/image_service.dart';
import '../../core/services/local_storage_service.dart';
import '../controllers/network_controller.dart';
import '../widgets/connect_btn.dart';

class InviteContactsScreen extends GetView<NetworkController> {
  const InviteContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          if (controller.isFetch.value) {
            await controller.fetchConnections();
            controller.isFetch.value = false;
          }
        }
      },
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                "Invite Contacts",
                style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 22),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Get.back(),
              ),
            ),
            body: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    onChanged: (val) {
                      controller.syncedSearchQuery.value = val;
                    },
                    decoration: InputDecoration(
                      hintText: "Search contacts...",
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),

                Expanded(
                  child: Obx(() {
                    if (controller.filteredSyncedContacts.isEmpty) {
                      if (controller.syncedSearchQuery.isNotEmpty) {
                        return Center(
                          child: Text("No matching contacts found."),
                        );
                      }
                      return controller.isLoadingSuggestions.value
                          ? SizedBox.shrink()
                          : Center(child: Text("No contacts to invite."));
                    }

                    final contacts = controller.filteredSyncedContacts;

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];

                        final name = contact.displayName;
                        final phone = contact.phoneNumber;

                        if (contact.isRegistered &&
                            !(contact.phoneNumber ==
                                LocalStorageService().getUserName())) {
                          final user = controller.suggestedConnections
                              .firstWhere(
                                (c) => c.userId == contact.registeredUid,
                                orElse: () => UserProfileModel(),
                              );

                          final name =
                              "${user.personalInfo?.firstName} ${user.personalInfo?.lastName ?? ''}";

                          final imageUrl = user.profileImage != null
                              ? ImageService.getImgUrl(user.profileImage!)
                              : '';

                          if (user.profileId == null) {
                            return SizedBox.shrink();
                          }
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: greyColor.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(100),
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) {
                                        return Image.asset(
                                          'assets/images/Rectangle.png',
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: AppTextStyle.boldTextStyle
                                            .copyWith(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                                Obx(
                                  () =>
                                      controller.isConnected[contact
                                              .registeredUid!] ??
                                          false
                                      ? connectBtn(
                                          text: 'Disconnect',

                                          onTap: () {
                                            controller.disconnectUser(
                                              contact.registeredUid!,
                                            );
                                          },
                                        )
                                      : connectBtn(
                                          text: 'Connect',

                                          onTap: () {
                                            controller.connectUser(contact);
                                          },
                                        ),
                                ),
                              ],
                            ),
                          );
                        }

                        return contact.phoneNumber ==
                                LocalStorageService().getUserName()
                            ? SizedBox.shrink()
                            : Container(
                                margin: EdgeInsets.only(bottom: 12),
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: greyColor.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // Show profile image for registered contacts, fallback to initial for others
                                    contact.isRegistered &&
                                            contact.profileImage != null &&
                                            contact.profileImage!.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              50,
                                            ),
                                            child: Image.network(
                                              ImageService.getImgUrl(
                                                contact.profileImage!,
                                              ),
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return CircleAvatar(
                                                      backgroundColor: primary
                                                          .withValues(
                                                            alpha: 0.1,
                                                          ),
                                                      child: Text(
                                                        name.isNotEmpty
                                                            ? name[0]
                                                                  .toUpperCase()
                                                            : '?',
                                                        style: TextStyle(
                                                          color: primary,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                            ),
                                          )
                                        : CircleAvatar(
                                            backgroundColor: primary.withValues(
                                              alpha: 0.1,
                                            ),
                                            child: Text(
                                              name.isNotEmpty
                                                  ? name[0].toUpperCase()
                                                  : '?',
                                              style: TextStyle(
                                                color: primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            contact.isRegistered &&
                                                    contact.cardName != null &&
                                                    contact.cardName!.isNotEmpty
                                                ? contact.cardName!
                                                : name,
                                            style: AppTextStyle.boldTextStyle
                                                .copyWith(fontSize: 16),
                                          ),
                                          if (phone.isNotEmpty)
                                            Text(
                                              phone,
                                              style: AppTextStyle.regularStyle
                                                  .copyWith(color: Colors.grey),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (contact.isRegistered)
                                      Obx(
                                        () =>
                                            controller.isConnected[contact
                                                    .registeredUid] ??
                                                contact.isConnected
                                            ? ElevatedButton(
                                                onPressed: () async {
                                                  if (contact.registeredUid !=
                                                      null) {
                                                    await controller
                                                        .disconnectUser(
                                                          contact
                                                              .registeredUid!,
                                                        );
                                                  }
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: primary
                                                      .withValues(alpha: 0.01),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 8,
                                                  ),
                                                ),
                                                child: Text(
                                                  "Disconnect",
                                                  style: TextStyle(
                                                    color: primary,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              )
                                            : ElevatedButton(
                                                onPressed: () async {
                                                  await controller.connectUser(
                                                    contact,
                                                  );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: primary,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 8,
                                                  ),
                                                ),
                                                child: Text(
                                                  "Connect",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                      )
                                    else
                                      ElevatedButton(
                                        onPressed: () {
                                          // Invite logic (just UI for now)
                                          Get.snackbar(
                                            "Invite",
                                            "Invitation sent to $name",
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                        ),
                                        child: Text(
                                          "Invite",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
