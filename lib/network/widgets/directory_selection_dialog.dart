import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_textstyles.dart';
import '../controllers/directory_controller.dart';
import '../models/directory_model.dart';

/// Premium Directory Selection Dialog
/// Elegant, sophisticated UI for adding users to directories
class DirectorySelectionDialog extends StatefulWidget {
  final String userId;
  final String userName;

  const DirectorySelectionDialog({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<DirectorySelectionDialog> createState() =>
      _DirectorySelectionDialogState();
}

class _DirectorySelectionDialogState extends State<DirectorySelectionDialog>
    with SingleTickerProviderStateMixin {
  final dirCtr = Get.find<DirectoryController>();
  late Future<List<DirectoryModel>> adminDirsFuture;
  final RxString searchQuery = ''.obs;
  final RxSet<String> selectedDirs = <String>{}.obs;
  final RxSet<String> alreadyMemberDirs = <String>{}.obs;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    adminDirsFuture = _loadDirectoriesAndCheckMembership();

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(begin: Offset(0, 0.03), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<List<DirectoryModel>> _loadDirectoriesAndCheckMembership() async {
    final adminDirs = await dirCtr.getAdminDirectories();

    for (final dir in adminDirs) {
      final isMember = await dirCtr.isUserMemberOfDirectory(
        dir.id ?? '',
        widget.userId,
      );
      if (isMember) {
        alreadyMemberDirs.add(dir.id ?? '');
      }
    }

    return adminDirs;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            constraints: BoxConstraints(maxWidth: 500, maxHeight: 680),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.08),
                  blurRadius: 40,
                  offset: Offset(0, 20),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildDirectoryList(),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(28, 28, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor.withValues(alpha: 0.03),
            primaryColor.withValues(alpha: 0.01),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(
          bottom: BorderSide(
            color: primaryColor.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryColor, primaryColor.withValues(alpha: 0.85)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.24),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.folder_shared_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add to Directory',
                  style: AppTextStyle.boldTextStyle.copyWith(
                    fontSize: 20,
                    height: 1.2,
                    letterSpacing: -0.3,
                    color: Color(0xFF1A1D29),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Select directories for ${widget.userName}',
                  style: AppTextStyle.regularStyle.copyWith(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF6B7280),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          // Close Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: searchQuery.isEmpty
                  ? Color(0xFFE5E7EB)
                  : primaryColor.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: searchQuery.isNotEmpty
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextField(
            onChanged: (val) => searchQuery.value = val,
            style: AppTextStyle.regularStyle.copyWith(
              fontSize: 15,
              color: Color(0xFF1A1D29),
              letterSpacing: -0.2,
            ),
            decoration: InputDecoration(
              hintText: "Search directories...",
              hintStyle: TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 15,
                letterSpacing: -0.2,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 16, right: 12),
                child: Icon(
                  Icons.search_rounded,
                  color: searchQuery.isEmpty
                      ? Color(0xFF9CA3AF)
                      : primaryColor.withValues(alpha: 0.7),
                  size: 22,
                ),
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: Color(0xFF9CA3AF),
                        size: 20,
                      ),
                      onPressed: () => searchQuery.value = '',
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
              prefixIconConstraints: BoxConstraints(minWidth: 50),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDirectoryList() {
    return Flexible(
      child: FutureBuilder<List<DirectoryModel>>(
        future: adminDirsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState('No directories where you are admin');
          }

          final allDirs = snapshot.data!;

          return Obx(() {
            final filteredDirs = allDirs
                .where(
                  (dir) =>
                      dir.name.toLowerCase().contains(
                        searchQuery.value.toLowerCase(),
                      ) &&
                      !alreadyMemberDirs.contains(dir.id),
                )
                .toList();

            if (filteredDirs.isEmpty) {
              return _buildEmptyState(
                searchQuery.isEmpty
                    ? '${widget.userName} is already a member of all your directories'
                    : 'No directories found',
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
              itemCount: filteredDirs.length,
              itemBuilder: (context, index) =>
                  _buildDirectoryItem(filteredDirs[index], index),
            );
          });
        },
      ),
    );
  }

  Widget _buildDirectoryItem(DirectoryModel dir, int index) {
    final dirId = dir.id ?? '';

    return Obx(() {
      final isSelected = selectedDirs.contains(dirId);

      return AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (isSelected) {
                selectedDirs.remove(dirId);
              } else {
                selectedDirs.add(dirId);
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.04)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? primaryColor.withValues(alpha: 0.3)
                      : Color(0xFFE5E7EB),
                  width: isSelected ? 2 : 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  // Checkbox Icon
                  AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? primaryColor : Color(0xFFD1D5DB),
                        width: isSelected ? 0 : 2,
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                  SizedBox(width: 14),
                  // Directory Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isSelected
                            ? [
                                primaryColor.withValues(alpha: 0.15),
                                primaryColor.withValues(alpha: 0.08),
                              ]
                            : [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.folder_rounded,
                      color: isSelected ? primaryColor : Color(0xFF6B7280),
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 14),
                  // Directory Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dir.name,
                          style: AppTextStyle.boldTextStyle.copyWith(
                            fontSize: 15,
                            color: Color(0xFF1A1D29),
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.people_rounded,
                              size: 14,
                              color: Color(0xFF9CA3AF),
                            ),
                            SizedBox(width: 4),
                            Text(
                              '${dir.memberCount} members',
                              style: AppTextStyle.regularStyle.copyWith(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Loading directories...',
              style: AppTextStyle.regularStyle.copyWith(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.folder_off_rounded,
                size: 36,
                color: Color(0xFF9CA3AF),
              ),
            ),
            SizedBox(height: 20),
            Text(
              message,
              style: AppTextStyle.mediumTextstyle.copyWith(
                fontSize: 15,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          // Cancel Button
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Color(0xFFE5E7EB), width: 1),
                  ),
                  child: Center(
                    child: Text(
                      'Cancel',
                      style: AppTextStyle.boldTextStyle.copyWith(
                        fontSize: 15,
                        color: Color(0xFF6B7280),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          // Add Button
          Expanded(
            flex: 2,
            child: Obx(() {
              final hasSelection = selectedDirs.isNotEmpty;

              return AnimatedOpacity(
                duration: Duration(milliseconds: 200),
                opacity: hasSelection ? 1.0 : 0.5,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: hasSelection
                        ? () => _addToSelectedDirectories()
                        : null,
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: hasSelection
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  primaryColor,
                                  primaryColor.withValues(alpha: 0.9),
                                ],
                              )
                            : LinearGradient(
                                colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)],
                              ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: hasSelection
                            ? [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            hasSelection
                                ? 'Add to ${selectedDirs.length} ${selectedDirs.length == 1 ? 'Directory' : 'Directories'}'
                                : 'Select Directories',
                            style: AppTextStyle.boldTextStyle.copyWith(
                              fontSize: 15,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _addToSelectedDirectories() async {
    try {
      if (selectedDirs.isEmpty) return;

      Get.back(); // Close dialog

      // // Show elegant loading indicator
      // Get.dialog(
      //   Center(
      //     child: Container(
      //       padding: EdgeInsets.all(24),
      //       decoration: BoxDecoration(
      //         color: Colors.white,
      //         borderRadius: BorderRadius.circular(20),
      //         boxShadow: [
      //           BoxShadow(
      //             color: Colors.black.withValues(alpha: 0.1),
      //             blurRadius: 20,
      //             offset: Offset(0, 10),
      //           ),
      //         ],
      //       ),
      //       child: Column(
      //         mainAxisSize: MainAxisSize.min,
      //         children: [
      //           SizedBox(
      //             width: 40,
      //             height: 40,
      //             child: CircularProgressIndicator(
      //               strokeWidth: 3,
      //               valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
      //             ),
      //           ),
      //           SizedBox(height: 16),
      //           Text(
      //             'Adding to directories...',
      //             style: AppTextStyle.mediumTextstyle.copyWith(
      //               fontSize: 14,
      //               color: Color(0xFF6B7280),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //   ),
      //   barrierDismissible: false,
      // );

      for (final dirId in selectedDirs) {
        await dirCtr.addUserAsViewOnlyMember(
          userId: widget.userId,
          directoryId: dirId,
          userName: widget.userName,
        );
      }

      Get.back(); // Close loading dialog

      // Show success snackbar
      Get.snackbar(
        '',
        '',
        titleText: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Success!',
                    style: AppTextStyle.boldTextStyle.copyWith(
                      fontSize: 15,
                      color: Color(0xFF1A1D29),
                    ),
                  ),
                  Text(
                    '${widget.userName} added to ${selectedDirs.length} ${selectedDirs.length == 1 ? 'directory' : 'directories'}',
                    style: AppTextStyle.regularStyle.copyWith(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        messageText: SizedBox.shrink(),
        backgroundColor: Colors.white,
        borderRadius: 16,
        margin: EdgeInsets.all(16),
        padding: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
        boxShadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      );
    } catch (e) {
      Get.back(); // Close loading dialog if open

      Get.snackbar(
        '',
        '',
        titleText: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.error_rounded, color: Colors.red, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Error',
                    style: AppTextStyle.boldTextStyle.copyWith(
                      fontSize: 15,
                      color: Color(0xFF1A1D29),
                    ),
                  ),
                  Text(
                    'Failed to add to directories',
                    style: AppTextStyle.regularStyle.copyWith(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        messageText: SizedBox.shrink(),
        backgroundColor: Colors.white,
        borderRadius: 16,
        margin: EdgeInsets.all(16),
        padding: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
        boxShadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      );
    }
  }
}
