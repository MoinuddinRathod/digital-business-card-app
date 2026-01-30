import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../../utils/app_textstyles.dart';
import '../../../utils/app_colors.dart';
import '../../../core/services/image_service.dart';
import '../../widgets/global_bg.dart';
import '../controllers/network_controller.dart';
import 'connect_btn.dart';

class SuggestedConnectionsDialog extends StatelessWidget {
  SuggestedConnectionsDialog({super.key});
  final controller = Get.find<NetworkController>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          // fetch connections
          controller.isSuggestionShowd.value = true;
          await controller.fetchConnections();
        }
      },
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            appBar: AppBar(
              title: const Text("Suggested Connections"),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Get.back(),
              ),
            ),
            backgroundColor: Colors.transparent,
            body: Obx(() {
              if (controller.isLoadingSuggestions.value) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: 6,
                  itemBuilder: (_, __) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                );
              }

              if (controller.suggestedConnections.isEmpty) {
                return Center(
                  child: Text(
                    "No suggestions available",
                    style: AppTextStyle.regularStyle.copyWith(color: greyColor),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.suggestedConnections.length,
                itemBuilder: (context, index) {
                  final user = controller.suggestedConnections[index];

                  final name =
                      "${user.personalInfo?.firstName} ${user.personalInfo?.lastName ?? ''}";

                  final imageUrl = user.profileImage != null
                      ? ImageService.getImgUrl(user.profileImage!)
                      : '';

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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: AppTextStyle.boldTextStyle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              if (user.keywords.isNotEmpty)
                                Text(
                                  user.keywords.take(2).join(", "),
                                  style: AppTextStyle.regularStyle.copyWith(
                                    fontSize: 12,
                                    color: greyColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Obx(
                          () => controller.isConnected[user.userId!] ?? false
                              ? connectBtn(
                                  text: 'Disconnect',

                                  onTap: () {
                                    controller.disconnectUser(user.userId!);
                                  },
                                )
                              : connectBtn(
                                  text: 'Connect',

                                  onTap: () {
                                    controller.connectUserFromConnection(user);
                                  },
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
    );
  }
}

void suggestedConnectionsDialog({required NetworkController controller}) async {
  return Get.dialog(
    Dialog.fullscreen(
      child: await Future.delayed(Duration(milliseconds: 1), () {
        return SuggestedConnectionsDialog();
      }),
    ),
  );
}
