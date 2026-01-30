import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:digital_b_card_demo/utils/app_colors.dart';
import 'package:digital_b_card_demo/utils/app_textstyles.dart';
import 'package:digital_b_card_demo/widgets/global_bg.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/activity_model.dart'; // Import ActivityModel (ensure path)

class DirectoryActivityScreen extends StatefulWidget {
  final String directoryId;
  final String directoryName;

  const DirectoryActivityScreen({
    super.key,
    required this.directoryId,
    required this.directoryName,
  });

  @override
  State<DirectoryActivityScreen> createState() =>
      _DirectoryActivityScreenState();
}

class _DirectoryActivityScreenState extends State<DirectoryActivityScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlobalBg(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Get.back(),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Activity Log",
                  style: AppTextStyle.boldTextStyle.copyWith(fontSize: 20),
                ),
                Text(
                  widget.directoryName,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (val) {
                    setState(() {
                      searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search activity...",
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
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('directories')
                      .doc(widget.directoryId)
                      .collection('activities')
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Text(
                          "No activity recorded yet.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    var activities = snapshot.data!.docs
                        .map((doc) => ActivityModel.fromFirestore(doc))
                        .toList();

                    if (searchQuery.isNotEmpty) {
                      activities = activities.where((a) {
                        return a.targetUserName.toLowerCase().contains(
                              searchQuery.toLowerCase(),
                            ) ||
                            a.type.toLowerCase().contains(
                              searchQuery.toLowerCase(),
                            );
                      }).toList();
                    }

                    if (activities.isEmpty) {
                      return Center(
                        child: Text("No matching activities found."),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        final activity = activities[index];
                        return _buildActivityCard(activity);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(ActivityModel activity) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: greyColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon based on type
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getTypeColor(activity.type).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTypeIcon(activity.type),
              color: _getTypeColor(activity.type),
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.black, fontSize: 14),
                    children: _buildMessageSpans(activity),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  activity.timestamp != null
                      ? "${activity.timestamp!.day}/${activity.timestamp!.month}/${activity.timestamp!.year} ${activity.timestamp!.hour}:${activity.timestamp!.minute}"
                      : 'Just now',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    if (type.contains('add')) return Colors.green;
    if (type.contains('remove')) return Colors.red;
    if (type.contains('admin')) return Colors.purple;
    if (type.contains('view_only')) return Colors.grey;
    if (type.contains('exit')) return Colors.orange;
    if (type.contains('remove_admin')) return Colors.orange;
    return Colors.blue;
  }

  IconData _getTypeIcon(String type) {
    if (type.contains('add')) return Icons.person_add;
    if (type.contains('remove')) return Icons.person_remove;
    if (type.contains('make_admin')) return Icons.security;
    if (type.contains('view_only')) return Icons.visibility;
    if (type.contains('exit')) return Icons.exit_to_app;

    if (type.contains('remove_admin')) return Icons.admin_panel_settings;
    return Icons.history;
  }

  List<TextSpan> _buildMessageSpans(ActivityModel activity) {
    final boldStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.black,
    );
    final regularStyle = TextStyle(color: Colors.black87);

    List<TextSpan> spans = [];

    // "Action"
    String actionText = "perfomed action";
    if (activity.type == 'add_member') actionText = "Added member";
    if (activity.type == 'remove_member') actionText = "Removed";
    if (activity.type == 'change_role_view_only') {
      actionText = "Changed role to View Only for";
    }
    if (activity.type == 'change_role_member') {
      actionText = "Promoted to Member";
    }
    if (activity.type == 'create_directory') actionText = "Created directory";
    if (activity.type == 'exit_directory') actionText = "Exited directory";
    if (activity.type == 'make_admin') actionText = "Promoted to Admin";
    if (activity.type == 'remove_admin') actionText = "Demoted to Member";

    spans.add(TextSpan(text: "$actionText ", style: regularStyle));
    spans.add(TextSpan(text: activity.targetUserName, style: boldStyle));

    return spans;
  }
}
