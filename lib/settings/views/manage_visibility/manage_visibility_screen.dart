import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_textstyles.dart';
import '../../../widgets/global_bg.dart';
import '../../controllers/manage_visibility_controller.dart';
import 'tabs/all_contacts_tab.dart';
import 'tabs/all_directories_tab.dart';

class ManageVisibilityScreen extends StatelessWidget {
  ManageVisibilityScreen({super.key, required this.name, this.profileId});
  final controller = Get.put(ManageVisibilityController());

  final String name;
  final String? profileId;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Stack(
        children: [
          GlobalBg(),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                name,
                style: AppTextStyle.semiBoldTextStyle.copyWith(
                  fontSize: 22,
                  height: 2,
                ),
              ),
              centerTitle: true,

              bottom: TabBar(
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

            body: TabBarView(children: [AllContactsTab(), AllDirectoriesTab()]),
          ),
        ],
      ),
    );
  }
}
