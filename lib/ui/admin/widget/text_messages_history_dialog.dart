// Updated file: text_messages_history_dialog.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import '../../../network/model/sms_history_model.dart';
import 'controller/text_messages_history_controller.dart';
import 'text_message_dialog.dart';

class TextMessagesHistoryDialog extends StatefulWidget {
  final String eventId;
  final String eventName;

  const TextMessagesHistoryDialog({
    Key? key,
    required this.eventId,
    required this.eventName,
  }) : super(key: key);

  @override
  State<TextMessagesHistoryDialog> createState() =>
      _TextMessagesHistoryDialogState();
}

class _TextMessagesHistoryDialogState extends State<TextMessagesHistoryDialog> {
  late final TextMessagesHistoryController controller;

  @override
  void initState() {
    super.initState();
    // Initialize controller and fetch data
    controller = Get.put(TextMessagesHistoryController());
    controller.initializeData(widget.eventId);
  }

  @override
  void dispose() {
    // Remove controller when dialog is disposed
    Get.delete<TextMessagesHistoryController>();
    super.dispose();
  }

  void _showComposeDialog() {
    // Only allow compose if all data is loaded
    if (!controller.isLoadingComplete) return;

    Navigator.of(context).pop(); // Close current dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TextMessageDialog(
          eventId: widget.eventId,
          allUsers: controller.allUsers.toList(), // Pass the users data
        );
      },
    );
  }

  void _showRecipientsMenu(TapDownDetails details, List<SmsUserModel>? users) {
    if (users == null || users.isEmpty) return;

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      color: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor, width: 1),
      ),
      position: RelativeRect.fromRect(
        details.globalPosition & const Size(20, 20),
        Offset.zero & overlay.size,
      ),
      context: context,
      items: users.map<PopupMenuItem>((user) {
        return PopupMenuItem(
          height: 40,
          child: CustomText(
            text: user.name ?? 'Unknown',
            textColor: whiteColor,
            textSize: 11,
            fontWeight: FontWeight.w500,
          ),
          onTap: () {},
        );
      }).toList(),
    );
  }

  void _showMessageMenu(TapDownDetails details, SmsHistoryModel sms) {
    final users = sms.users ?? [];

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      color: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor, width: 1),
      ),
      position: RelativeRect.fromRect(
        details.globalPosition & const Size(20, 20),
        Offset.zero & overlay.size,
      ),
      context: context,
      items: users.map<PopupMenuItem>((user) {
        return PopupMenuItem(
          height: 50,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: CustomText(
                    text: user.name ?? 'Unknown',
                    textColor: whiteColor,
                    textSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Icon(
                  Icons.done_all,
                  color: pinkColor,
                  size: 18,
                ),
              ],
            ),
          ),
          onTap: () {},
        );
      }).toList(),
    );
  }

  String _getDisplayName(List<SmsUserModel>? users) {
    if (users == null || users.isEmpty) return 'Unknown';

    if (users.length == 1) {
      return users[0].name ?? 'Unknown';
    } else {
      final firstName = users[0].name ?? 'Unknown';
      final otherCount = users.length - 1;
      return '$firstName and $otherCount others';
    }
  }

  String _getSenderName(SenderModel? sender) {
    if (sender == null) return 'Unknown';
    return sender.name ?? 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: pinkColor, width: 2),
      ),
      child: Obx(() => Stack(
            children: [
              Container(
                width: 90.w,
                height: 70.h,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Text Messages",
                          textColor: whiteColor,
                          textSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        CustomText(
                          text: widget.eventName,
                          textColor: whiteColor,
                          textSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // Messages List
                    Expanded(
                      child: controller.smsHistory.isEmpty &&
                              controller.isLoadingComplete
                          ? const Center(
                              child: CustomText(
                                text: "No messages found",
                                textColor: Colors.grey,
                                textSize: 14,
                              ),
                            )
                          : ListView.builder(
                              itemCount: controller.smsHistory.length,
                              itemBuilder: (context, index) {
                                final sms = controller.smsHistory[index];
                                final displayName = _getDisplayName(sms.users);
                                final senderName = _getSenderName(sms.sender);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[900],
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: Colors.grey[700]!),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CustomText(
                                                text: "From: ",
                                                textColor: greyColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              CustomText(
                                                text: senderName,
                                                textColor: whiteColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              CustomText(
                                                text: "To: ",
                                                textColor: greyColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              InkWell(
                                                onTapDown:
                                                    (TapDownDetails details) {
                                                  _showRecipientsMenu(
                                                      details, sms.users);
                                                },
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    CustomText(
                                                      text: displayName,
                                                      textColor: whiteColor,
                                                      textSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    if ((sms.users?.length ??
                                                            0) >
                                                        1)
                                                      Icon(
                                                        Icons.arrow_drop_down,
                                                        color: whiteColor,
                                                        size: 16,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 0.5.h),
                                      CustomText(
                                        text: sms.message ?? '',
                                        textColor: greyColor,
                                        textSize: 12,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),

                    SizedBox(height: 2.h),

                    // Compose button - disabled while loading
                    Align(
                      alignment: Alignment.bottomRight,
                      child: FloatingActionButton.extended(
                        onPressed: controller.isLoadingComplete
                            ? _showComposeDialog
                            : null,
                        backgroundColor: controller.isLoadingComplete
                            ? pinkColor
                            : Colors.grey[600],
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CustomText(
                              text: "Compose",
                              textColor: whiteColor,
                              textSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(width: 1.w),
                            const Icon(
                              Icons.edit,
                              color: whiteColor,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Loading overlay
              if (!controller.isLoadingComplete)
                Container(
                  width: 90.w,
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: pinkColor,
                      strokeWidth: 3,
                    ),
                  ),
                ),
            ],
          )),
    );
  }
}
