import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/network/model/assigned_user_model.dart';

import 'controller/text_message_dialog_controller.dart';

class TextMessageDialog extends StatefulWidget {
  final String eventId;
  final List<AssignedUserModel>? allUsers;
  final bool? isContractorUser;

  const TextMessageDialog(
      {Key? key, required this.eventId, this.allUsers, this.isContractorUser})
      : super(key: key);

  @override
  State<TextMessageDialog> createState() => _TextMessageDialogState();
}

class _TextMessageDialogState extends State<TextMessageDialog> {
  late final TextMessageDialogController controller;

  @override
  void initState() {
    super.initState();
    // Initialize controller
    controller = Get.put(TextMessageDialogController());

    // Use post frame callback to ensure proper initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isContractorUser ?? false) {
        controller.initializeContractorUsers(widget.eventId,
            existingUsers: widget.allUsers);
      } else {
        controller.initializeUsers(widget.eventId,
            existingUsers: widget.allUsers);
      }
    });
  }

  @override
  void dispose() {
    // Remove controller when dialog is disposed
    Get.delete<TextMessageDialogController>();
    super.dispose();
  }

  void _showUserAlreadySelectedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Error",
                  style: TextStyle(
                    color: pinkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "This user is already added to list",
                  style: TextStyle(color: whiteColor, fontSize: 14),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dimGray,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "Close",
                      style: TextStyle(color: whiteColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleUserSelection(AssignedUserModel user) {
    final success = controller.selectUser(user);
    if (!success) {
      _showUserAlreadySelectedDialog();
    }
  }

  Future<void> _handleSendMessage() async {
    final result = await controller.sendMessage(widget.eventId);
    if (result['success']) {
      _showSuccessDialog(result['message']);
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Container(
            width: 80.w,
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              // Add scrolling for long content
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Success",
                    style: TextStyle(
                      color: pinkColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Render HTML content
                  Html(
                    data: message,
                    style: {
                      "body": Style(
                        color: whiteColor,
                        fontSize: FontSize(14),
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                      "p": Style(
                        color: whiteColor,
                        fontSize: FontSize(14),
                      ),
                      "strong": Style(
                        color: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                      "li": Style(
                        color: whiteColor,
                        fontSize: FontSize(13),
                      ),
                      "ol": Style(
                        color: whiteColor,
                      ),
                      "ul": Style(
                        color: whiteColor,
                      ),
                    },
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close success dialog
                        Get.back(); // Close main dialog
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dimGray,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Close",
                        style: TextStyle(color: whiteColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserGroup(
      String groupName, List<AssignedUserModel> usersToDisplay) {
    final bool isSingleContractor =
        (widget.isContractorUser ?? false) && usersToDisplay.length == 1;
    final String label = isSingleContractor
        ? "Recipient:"
        : "Selected $groupName: ${usersToDisplay.length}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: whiteColor, fontSize: 14),
        ),
        SizedBox(height: 0.5.h),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: usersToDisplay.map((user) {
            if (widget.isContractorUser ?? false) {
              return CustomText(
                text: user.name ?? '',
                textColor: whiteColor,
                textSize: 14,
                fontWeight: FontWeight.w600,
              );
            }
            return Chip(
              backgroundColor: pinkColor,
              deleteIconColor: whiteColor,
              label: Text(
                user.name ?? '',
                style: const TextStyle(color: whiteColor, fontSize: 12),
              ),
              onDeleted: () => controller.removeUser(user.id ?? ''),
            );
          }).toList(),
        ),
        SizedBox(height: 1.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: pinkColor, width: 2),
      ),
      child: Container(
        width: 90.w,
        height: (widget.isContractorUser ?? false) ? null : 70.h,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (widget.isContractorUser ?? false)
                  ? 0
                  : 65.h, // Ensure minimum height
            ),
            child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CustomText(
                      text: "Send Text Message",
                      textColor: whiteColor,
                      textSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 2.h),

                    if (!(widget.isContractorUser ?? false)) ...[
                      // User type selection
                      const CustomText(
                        text: "Select recipients to send SMS:",
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(height: 1.h),

                      Wrap(
                        spacing: 8,
                        children:
                            controller.selectedUserTypes.keys.map((userType) {
                          final count = controller.getUserCountByType(userType);

                          return FilterChip(
                            label: Text("$userType ($count)"),
                            selected: controller.selectedUserTypes[userType]!,
                            onSelected: (_) =>
                                controller.toggleUserType(userType),
                            selectedColor: Colors.black,
                            backgroundColor: Colors.black,
                            checkmarkColor: whiteColor,
                            labelStyle: const TextStyle(
                              color: pinkColor,
                            ),
                            side: const BorderSide(
                              color: pinkColor,
                            ),
                          );
                        }).toList(),
                      ),

                      SizedBox(height: 2.h),

                      // Search field
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: whiteColor, width: 1),
                        ),
                        child: TextField(
                          controller: controller.searchController,
                          focusNode: controller.searchFocusNode,
                          style: const TextStyle(color: whiteColor),
                          decoration: InputDecoration(
                            hintText: "Search users",
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            filled: true,
                            fillColor: Colors.black,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // User list (only show when search is focused)
                    if (controller.showUserList.value) ...[
                      SizedBox(height: 1.h),
                      Container(
                        height: 30.h,
                        child: controller.isLoading.value
                            ? const Center(
                                child:
                                    CircularProgressIndicator(color: pinkColor))
                            : Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[600]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: controller.filteredUsers.length,
                                  itemBuilder: (context, index) {
                                    final user =
                                        controller.filteredUsers[index];

                                    return ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: pinkColor,
                                        child: Text(
                                          user.name
                                                  ?.substring(0, 1)
                                                  .toUpperCase() ??
                                              'U',
                                          style: const TextStyle(
                                              color: whiteColor),
                                        ),
                                      ),
                                      title: Text(
                                        user.name ?? '',
                                        style:
                                            const TextStyle(color: whiteColor),
                                      ),
                                      subtitle: Text(
                                        user.email ?? '',
                                        style:
                                            TextStyle(color: Colors.grey[400]),
                                      ),
                                      onTap: () => _handleUserSelection(user),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],

                    // Selected users section (only show when not searching)
                    if (!controller.showUserList.value) ...[
                      SizedBox(height: 1.h),
                      if (controller.selectedUsers.isNotEmpty) ...[
                        if (!(widget.isContractorUser ?? false)) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Selected Users: ${controller.selectedUsers.length}",
                                style: const TextStyle(
                                    color: whiteColor, fontSize: 14),
                              ),
                              if (!(widget.isContractorUser ?? false))
                                GestureDetector(
                                  onTap: controller.removeAllUsers,
                                  child: const Text(
                                    "Remove all",
                                    style: TextStyle(
                                        color: pinkColor, fontSize: 14),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                        ],

                        // Group users only for SELECTED chips
                        ...(() {
                          final displayedUserIds = <String>{};
                          final availableUsers = List<AssignedUserModel>.from(
                              controller.selectedUsers);

                          final activeGroups = [
                            'Not HR Approved',
                            'Not Payroll Approved',
                            'Admin',
                            'Client',
                            'Contractor',
                            'Coordinator',
                          ].where((type) {
                            return controller.selectedUserTypes[type] == true;
                          }).toList();

                          final List<Widget> groupWidgets =
                              activeGroups.map((groupName) {
                            final allUsersInGroup =
                                controller.getSelectedUsersByRole(groupName);
                            final usersToDisplay = allUsersInGroup
                                .where((user) =>
                                    !displayedUserIds.contains(user.id))
                                .toList();
                            if (usersToDisplay.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            displayedUserIds
                                .addAll(usersToDisplay.map((u) => u.id ?? ''));
                            return _buildUserGroup(groupName, usersToDisplay);
                          }).toList();

                          final remainingUsers = availableUsers
                              .where((u) => !displayedUserIds.contains(u.id))
                              .toList();

                          if (remainingUsers.isNotEmpty) {
                            final roleGroups = [
                              'Admin',
                              'Client',
                              'Contractor',
                              'Coordinator'
                            ];
                            for (var role in roleGroups) {
                              final usersInRole = remainingUsers
                                  .where((u) =>
                                      u.userRole?.toLowerCase() ==
                                      role.toLowerCase())
                                  .toList();
                              if (usersInRole.isNotEmpty) {
                                groupWidgets
                                    .add(_buildUserGroup(role, usersInRole));
                                displayedUserIds
                                    .addAll(usersInRole.map((u) => u.id ?? ''));
                              }
                            }
                          }

                          return groupWidgets;
                        })(),
                      ],
                    ],

                    // Message field
                    if (!controller.showUserList.value) ...[
                      SizedBox(height: 2.h),
                      const CustomText(
                        text: "Message:",
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: whiteColor, width: 1),
                        ),
                        child: TextField(
                          controller: controller.messageController,
                          focusNode: controller.messageFocusNode,
                          style: const TextStyle(color: whiteColor),
                          maxLines: 4,
                          onTap: () {
                            controller.showMessageList.value = true;
                            if (controller.previousMessages.isEmpty) {
                              controller.fetchPreviousMessages();
                            }
                          },
                          decoration: InputDecoration(
                            hintText: "Write your message here",
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            filled: true,
                            fillColor: Colors.black,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      if (controller.showMessageList.value) ...[
                        SizedBox(height: 1.h),
                        Container(
                          constraints: BoxConstraints(maxHeight: 20.h),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[600]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black,
                          ),
                          child: controller.isLoadingMessages.value
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(20.0),
                                    child: CircularProgressIndicator(
                                        color: pinkColor),
                                  ),
                                )
                              : controller.previousMessages.isEmpty
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: CustomText(
                                          text: "No previous messages found",
                                          textColor: whiteColor,
                                          textSize: 12,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      itemCount:
                                          controller.previousMessages.length,
                                      itemBuilder: (context, index) {
                                        final message =
                                            controller.previousMessages[index];
                                        final messageText =
                                            message['message'] ?? '';

                                        return Container(
                                          margin:
                                              const EdgeInsets.only(bottom: 8),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[900],
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            border: Border.all(
                                                color: Colors.grey[700]!),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () {
                                                    controller.selectMessage(
                                                        messageText);
                                                  },
                                                  child: CustomText(
                                                    text: messageText,
                                                    textColor: whiteColor,
                                                    textSize: 12,
                                                    fontWeight: FontWeight.w400,
                                                    maxlines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 2.w),
                                              InkWell(
                                                onTap: () {
                                                  controller.selectMessage(
                                                      messageText);
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                        color: whiteColor),
                                                  ),
                                                  child: const Icon(
                                                    Icons.close,
                                                    color: whiteColor,
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                        ),
                      ],
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              title: "Close",
                              onTap: () => Get.back(),
                              color: Colors.grey[600]!,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: CustomButton(
                              title: "Send",
                              onTap: _handleSendMessage,
                              color: pinkColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                )),
          ),
        ),
      ),
    );
  }
}
