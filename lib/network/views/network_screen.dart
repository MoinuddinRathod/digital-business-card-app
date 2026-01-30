import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';
import '../controllers/network_controller.dart';
import 'tabs/directories_tab.dart';
import 'tabs/contacts_tab.dart';

class NetworkScreen extends StatelessWidget {
  NetworkScreen({super.key});
  final NetworkController controller = Get.put(NetworkController());
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Obx(
            () => Text(
              controller.title.value.tr,
              style: AppTextStyle.mediumTextstyle.copyWith(fontSize: 22),
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: controller.tabController,
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
            indicatorPadding: EdgeInsets.symmetric(vertical: 8.0),
            padding: EdgeInsets.symmetric(horizontal: 16),
            tabs: [
              Tab(text: 'Contacts'),
              Tab(text: 'Directories'),
            ],
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(4.0),
              color: Colors.lightGreen,
              boxShadow: [],
            ),

            indicatorWeight: 0,
            indicatorColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black,
            dividerColor: Colors.transparent,
          ),
        ),

        body: Column(
          children: [
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: SearchBar(
                      controller: controller.searchController,
                      onChanged: (val) {
                        controller.searchQuery.value = val;
                      },
                      constraints: BoxConstraints(maxHeight: 40, minHeight: 40),
                      hintText: 'Search',
                      backgroundColor: WidgetStatePropertyAll(
                        greyColor.withValues(alpha: 0.2),
                      ),
                      elevation: WidgetStatePropertyAll(0),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ),

                  // GestureDetector(
                  //   onTap: () {
                  //     Get.bottomSheet(
                  //       SingleChildScrollView(
                  //         child: const ContactFiltersBottomSheet(),
                  //       ),
                  //     ).then((value) {
                  //       FocusManager.instance.primaryFocus?.unfocus();
                  //     });
                  //   },
                  //   child: Container(
                  //     decoration: BoxDecoration(
                  //       color: greyColor.withValues(alpha: 0.2),
                  //       borderRadius: BorderRadius.circular(8.0),
                  //     ),
                  //     margin: EdgeInsets.only(left: 8),
                  //     padding: EdgeInsets.symmetric(
                  //       horizontal: 12,
                  //       vertical: 8.0,
                  //     ),
                  //     child: Icon(Icons.sort),
                  //   ),
                  // ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: controller.tabController,
                children: [ContactsTab(), DirectoriesTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
