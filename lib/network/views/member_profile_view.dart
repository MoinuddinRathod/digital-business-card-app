import 'package:digital_b_card_demo/widgets/business_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../profile/models/user_profile_model.dart';
import '../../network/widgets/directory_selection_dialog.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';
import '../../widgets/confirm_dialogue.dart';
import '../../widgets/global_bg.dart';
import '../controllers/directory_controller.dart';
import '../controllers/network_controller.dart';

class MemberProfileView extends GetWidget<NetworkController> {
  const MemberProfileView({super.key});

  void _showActionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(0, 24, 0, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Actions',
                      style: AppTextStyle.boldTextStyle.copyWith(
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, size: 20, color: primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              // Action Buttons Grid
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  spacing: 12,
                  children: [
                    // Connect Button
                    GestureDetector(
                      onTap: () async {
                        final userId = controller.memberProfile.value.userId;
                        final isConnected =
                            controller.isConnected[userId] ?? false;

                        if (!isConnected) {
                          await controller.connectUserFromConnection(
                            controller.memberProfile.value,
                          );
                          Navigator.pop(context);
                        }

                        if (isConnected) {
                          if (userId != null) {
                            showConfirmDialog(
                              title: 'Disconnect',
                              content:
                                  'Are you sure you want to disconnect from ${controller.memberProfile.value.personalInfo?.firstName} ${controller.memberProfile.value.personalInfo?.lastName}?',
                              onConfirm: () {
                                controller.disconnectUser(userId);
                              },
                            );
                          }
                        }
                      },
                      child: Obx(() {
                        final userId = controller.memberProfile.value.userId;
                        final isConnected =
                            controller.isConnected[userId] ?? false;

                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            gradient: isConnected
                                ? LinearGradient(
                                    colors: [
                                      primaryColor.withValues(alpha: 0.1),
                                      primaryColor.withValues(alpha: 0.05),
                                    ],
                                  )
                                : LinearGradient(
                                    colors: [
                                      primaryColor,
                                      primaryColor.withValues(alpha: 0.9),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: primaryColor.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isConnected
                                      ? primaryColor.withValues(alpha: 0.2)
                                      : Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isConnected
                                      ? Icons.person_remove
                                      : Icons.person_add,
                                  size: 20,
                                  color: isConnected
                                      ? primaryColor
                                      : Colors.white,
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isConnected ? 'Disconnect' : 'Connect',
                                      style: AppTextStyle.boldTextStyle
                                          .copyWith(
                                            fontSize: 16,
                                            color: isConnected
                                                ? primaryColor
                                                : Colors.white,
                                          ),
                                    ),
                                    Text(
                                      isConnected
                                          ? 'remove from network'
                                          : 'Add to network',
                                      style: AppTextStyle.regularStyle.copyWith(
                                        fontSize: 12,
                                        color: isConnected
                                            ? primaryColor.withValues(
                                                alpha: 0.6,
                                              )
                                            : Colors.white.withValues(
                                                alpha: 0.7,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: isConnected
                                    ? primaryColor.withValues(alpha: 0.4)
                                    : Colors.white.withValues(alpha: 0.5),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    // Send Button
                    GestureDetector(
                      onTap: () {
                        final profile = controller.memberProfile.value;
                        final userId = profile.userId;
                        final cardName = profile.cardName;

                        if (userId == null || userId.isEmpty) {
                          Get.snackbar('Error', 'User ID not found');
                          return;
                        }

                        Navigator.pop(context);
                        showDialog(
                          context: Get.context!,
                          builder: (context) => DirectorySelectionDialog(
                            userId: userId,
                            userName: cardName,
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF4CAF50), Color(0xFF45a049)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Color(0xFF4CAF50).withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.send,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Send Card',
                                    style: AppTextStyle.boldTextStyle.copyWith(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Share your card',
                                    style: AppTextStyle.regularStyle.copyWith(
                                      fontSize: 12,
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Associated Card Section
                    Container(
                      color: Colors.white,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 16,
                          children: [
                            // Associated Card Field - Premium Design
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: primaryColor.withValues(alpha: 0.2),
                                  width: 1.5,
                                ),
                                color: primaryColor.withValues(alpha: 0.04),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 8,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.card_giftcard,
                                        size: 18,
                                        color: primaryColor,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Associated Card',
                                        style: AppTextStyle.semiBoldTextStyle
                                            .copyWith(
                                              fontSize: 12,
                                              color: primaryColor,
                                              letterSpacing: 0.3,
                                            ),
                                      ),
                                    ],
                                  ),
                                  // Card Name Display
                                  FutureBuilder<String>(
                                    future: Get.find<DirectoryController>()
                                        .getAssociatedCardName(
                                          controller
                                                  .memberProfile
                                                  .value
                                                  .userId ??
                                              '',
                                        ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: SizedBox(
                                            height: 16,
                                            width: 100,
                                            child: ShimmerLoading(),
                                          ),
                                        );
                                      }

                                      final cardName =
                                          snapshot.data ?? 'Default Card';
                                      return Text(
                                        cardName,
                                        style: AppTextStyle.boldTextStyle
                                            .copyWith(
                                              fontSize: 16,
                                              color: primaryColor,
                                              letterSpacing: 0.2,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    },
                                  ),
                                  // Edit Button
                                  GestureDetector(
                                    onTap: () {
                                      final userId =
                                          controller.memberProfile.value.userId;
                                      final userName = controller
                                          .memberProfile
                                          .value
                                          .cardName;

                                      if (userId == null || userId.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'Unable to update card',
                                        );
                                        return;
                                      }

                                      Get.bottomSheet(
                                        Container(
                                          height: Get.height * 0.55,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(20),
                                              topRight: Radius.circular(20),
                                            ),
                                          ),
                                          child: Column(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: primaryColor
                                                      .withValues(alpha: 0.08),
                                                  borderRadius:
                                                      BorderRadius.only(
                                                        topLeft:
                                                            Radius.circular(20),
                                                        topRight:
                                                            Radius.circular(20),
                                                      ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Select Card for $userName',
                                                          style: AppTextStyle
                                                              .boldTextStyle
                                                              .copyWith(
                                                                fontSize: 16,
                                                                color:
                                                                    primaryColor,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap: () =>
                                                              Get.back(),
                                                          child: Icon(
                                                            Icons.close,
                                                            color: primaryColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: FutureBuilder<List<UserProfileModel>>(
                                                  future:
                                                      Get.find<
                                                            DirectoryController
                                                          >()
                                                          .fetchMyProfiles(),
                                                  builder: (context, snapshot) {
                                                    if (!snapshot.hasData) {
                                                      return Center(
                                                        child: CircularProgressIndicator(
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                Color
                                                              >(primaryColor),
                                                        ),
                                                      );
                                                    }
                                                    final profiles =
                                                        snapshot.data!;
                                                    if (profiles.isEmpty) {
                                                      return Center(
                                                        child: Text(
                                                          'No profiles available',
                                                          style: AppTextStyle
                                                              .regularStyle
                                                              .copyWith(
                                                                color:
                                                                    greyColor,
                                                              ),
                                                        ),
                                                      );
                                                    }
                                                    return ListView.builder(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 8,
                                                          ),
                                                      itemCount:
                                                          profiles.length,
                                                      itemBuilder: (context, index) {
                                                        final p =
                                                            profiles[index];
                                                        return GestureDetector(
                                                          onTap: () {
                                                            try {
                                                              Get.find<
                                                                    DirectoryController
                                                                  >()
                                                                  .setP2PProfile(
                                                                    userId,
                                                                    p.profileId!,
                                                                  );
                                                              Get.back();
                                                            } catch (e) {
                                                              Get.snackbar(
                                                                'Error',
                                                                'Failed to update card',
                                                                backgroundColor:
                                                                    Colors.red,
                                                                colorText:
                                                                    Colors
                                                                        .white,
                                                              );
                                                            }
                                                          },
                                                          child: Container(
                                                            margin:
                                                                EdgeInsets.symmetric(
                                                                  vertical: 8,
                                                                  horizontal: 4,
                                                                ),
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      12,
                                                                  vertical: 12,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    12,
                                                                  ),
                                                              border: Border.all(
                                                                color: primaryColor
                                                                    .withValues(
                                                                      alpha:
                                                                          0.15,
                                                                    ),
                                                              ),
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                CircleAvatar(
                                                                  radius: 24,
                                                                  backgroundColor:
                                                                      primaryColor.withValues(
                                                                        alpha:
                                                                            0.1,
                                                                      ),
                                                                  backgroundImage:
                                                                      p.personalInfo?.profileImage !=
                                                                          null
                                                                      ? NetworkImage(
                                                                          p.personalInfo!.profileImage!,
                                                                        )
                                                                      : AssetImage(
                                                                          'assets/images/Rectangle.png',
                                                                        ),
                                                                ),
                                                                SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Expanded(
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    spacing: 4,
                                                                    children: [
                                                                      Text(
                                                                        p.cardName,
                                                                        style: AppTextStyle.boldTextStyle.copyWith(
                                                                          fontSize:
                                                                              14,
                                                                          color:
                                                                              primaryColor,
                                                                        ),
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                      ),
                                                                      Text(
                                                                        "${p.personalInfo?.firstName ?? ''} ${p.personalInfo?.lastName ?? ''}",
                                                                        style: AppTextStyle.regularStyle.copyWith(
                                                                          fontSize:
                                                                              12,
                                                                          color:
                                                                              greyColor,
                                                                        ),
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                Icon(
                                                                  Icons
                                                                      .arrow_forward_ios,
                                                                  size: 16,
                                                                  color: primaryColor
                                                                      .withValues(
                                                                        alpha:
                                                                            0.4,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        isScrollControlled: true,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: primaryColor.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.edit,
                                            size: 14,
                                            color: primaryColor,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Change',
                                            style: AppTextStyle
                                                .semiBoldTextStyle
                                                .copyWith(
                                                  fontSize: 11,
                                                  color: primaryColor,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color get backgroundColor {
    if (controller.memberProfile.value.customization?.accentColor != null) {
      return Color(
        int.parse(controller.memberProfile.value.customization!.accentColor!),
      );
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        PopScope(
          onPopInvokedWithResult: (didPop, result) {},
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              elevation: 0,

              centerTitle: true,
              title: Obx(
                () => Text(
                  controller.memberProfile.value.cardName,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: primaryColor),
                onPressed: () => Get.back(),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.more_horiz, color: primaryColor),
                  onPressed: () {
                    _showActionsBottomSheet(context);
                  },
                ),
              ],
            ),

            body: Obx(
              () => Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: businessCardWidget(
                        context,
                        profile: controller.memberProfile.value,
                        isCardView: true,
                        heroTag:
                            'profile-image-${controller.memberProfile.value.userId}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: greyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
