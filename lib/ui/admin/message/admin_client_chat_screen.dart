import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/one_to_one.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class AdminClientChatScreen extends StatefulWidget {
  const AdminClientChatScreen({super.key});

  @override
  State<AdminClientChatScreen> createState() => _AdminClientChatScreenState();
}

class _AdminClientChatScreenState extends State<AdminClientChatScreen> {
  final MessageController controller = Get.put(MessageController());
  String currentUserId = '';
  bool isSendingMessage = false;
  String messageId = '';
  bool isEditing = false;
  String currentUserProfileImage = '';
  List<OneToOneMessage> messageList = [];
  String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String chatId = '';
  String chatName = '';
  String? profileImage = '';
  String? userRole;
  Map<String, dynamic> arguments = Get.arguments;

  bool isLoading = true;

  @override
  void initState() {
    // String? chatId = controller.selectedOneToOneChat.first.id;
    chatId = arguments['chatId'] as String;
    controller.oneToOneUserId.value = chatId;
    chatName = arguments['chatName'] as String;
    if (arguments['userRole'] != null) {
      profileImage = arguments['userRole'] as String;
    }
    if (arguments['userRole'] != null) {
      profileImage = arguments['userRole'] as String;
    }
    if (arguments['profileImage'] != null) {
      profileImage = arguments['profileImage'] as String;
    }
    controller.fetchOneToOneMessages(chatId: chatId).then((_) {
      setState(() {
        isLoading = false;
      });
    });

    currentUserId = Get.find<Storage>().restoreUserData().id!;
    controller.oneToOneMessages.listen((messages) {
      _scrollToBottom();
    });
    super.initState();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (_, __) {
        controller.oneToOneUserId.value = '';
      },
      child: Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: Colors.transparent,
        body: CustomBackgroundContainer(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  CommonToolBar(onBackClick: () {
                    controller.oneToOneUserId.value = '';
                    Get.back();
                  }),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: Obx(() {
                      final messages = controller.oneToOneMessages;
                      return RefreshIndicator(
                        backgroundColor: pinkColor,
                        color: whiteColor,
                        onRefresh: () async {
                          await controller
                              .fetchOneToOneMessages(chatId: chatId)
                              .then((_) {
                            setState(() {
                              isLoading = false;
                            });
                          });
                          controller.oneToOneMessages.listen((messages) {
                            _scrollToBottom();
                          });
                        },
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 15),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xff2A2A2A).withOpacity(.8),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 5.h / 2,
                                      backgroundImage: (profileImage == null ||
                                              profileImage!.isEmpty ||
                                              !Uri.tryParse(profileImage!)!
                                                  .hasAbsolutePath)
                                          ? const AssetImage(
                                              "assets/images/ic_user_placeholder.png")
                                          : NetworkImage(profileImage!)
                                              as ImageProvider,
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomText(
                                            text: chatName,
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w500,
                                            textSize: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 1.h),

                              // Messages List
                              ListView.builder(
                                shrinkWrap: true,
                                reverse: false,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final message = messages[index];
                                  final isSender =
                                      message.senderId == currentUserId;

                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (!isSender) ...[
                                        Column(
                                          children: [
                                            CircleAvatar(
                                              radius: 5.h / 2,
                                              backgroundImage: (profileImage ==
                                                          null ||
                                                      profileImage!.isEmpty ||
                                                      !Uri.tryParse(
                                                              profileImage!)!
                                                          .hasAbsolutePath)
                                                  ? const AssetImage(
                                                      "assets/images/ic_user_placeholder.png")
                                                  : NetworkImage(profileImage!)
                                                      as ImageProvider,
                                            ),
                                            SizedBox(height: 0.5.h),
                                            CustomText(
                                              text: CustomWidgets
                                                  .formattedStringTime(message
                                                      .timestamp!
                                                      .toIso8601String()),
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w400,
                                              textSize: 9,
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 2.w),
                                      ],
                                      Expanded(
                                        child: Builder(
                                          builder: (BuildContext context) {
                                            return InkWell(
                                              onLongPress: isSender
                                                  ? () {
                                                      final RenderBox
                                                          renderBox =
                                                          context.findRenderObject()
                                                              as RenderBox;
                                                      final Offset offset =
                                                          renderBox
                                                              .localToGlobal(
                                                                  Offset.zero);

                                                      // Calculate the position for the popup menu
                                                      final RelativeRect
                                                          position =
                                                          RelativeRect.fromLTRB(
                                                              offset.dx +
                                                                  renderBox.size
                                                                      .width -
                                                                  120,
                                                              offset.dy +
                                                                  renderBox.size
                                                                      .height,
                                                              offset.dx +
                                                                  renderBox.size
                                                                      .width,
                                                              offset.dy +
                                                                  renderBox.size
                                                                      .height);

                                                      showMenu(
                                                        context: context,
                                                        position: position,
                                                        color: blackColor,
                                                        items: [
                                                          const PopupMenuItem(
                                                            value: 'Edit',
                                                            child: CustomText(
                                                              text: "Edit",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                            ),
                                                          ),
                                                        ],
                                                      ).then((selectedOption) {
                                                        // Handle menu selection
                                                        if (selectedOption ==
                                                            'Edit') {
                                                          setState(() {
                                                            _messageController
                                                                .text = message
                                                                    .content ??
                                                                "N/A";
                                                            isEditing = true;
                                                            messageId =
                                                                message.id!;
                                                          });
                                                        }
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: blackColor
                                                      .withOpacity(0.6),
                                                  border: Border.all(
                                                    color: isSender
                                                        ? greenColor
                                                        : pinkColor,
                                                    width: 1,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    topLeft: isSender
                                                        ? const Radius.circular(
                                                            10)
                                                        : const Radius.circular(
                                                            0),
                                                    topRight: isSender
                                                        ? const Radius.circular(
                                                            0)
                                                        : const Radius.circular(
                                                            10),
                                                    bottomLeft:
                                                        const Radius.circular(
                                                            10),
                                                    bottomRight:
                                                        const Radius.circular(
                                                            10),
                                                  ),
                                                ),
                                                child: SizedBox(
                                                  width: 90.w,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              message.content ??
                                                                  "N/A",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 12,
                                                          textAlign:
                                                              TextAlign.left,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      if (isSender) ...[
                                        SizedBox(width: 2.w),
                                        Column(
                                          children: [
                                            CircleAvatar(
                                              radius: 5.h / 2,
                                              backgroundImage: currentUserProfileImage
                                                      .isEmpty
                                                  ? const AssetImage(
                                                      "assets/images/ic_user_placeholder.png")
                                                  : NetworkImage(
                                                          currentUserProfileImage)
                                                      as ImageProvider,
                                            ),
                                            SizedBox(height: 0.5.h),
                                            CustomText(
                                              text: CustomWidgets
                                                  .formattedStringTime(message
                                                      .timestamp!
                                                      .toIso8601String()),
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w400,
                                              textSize: 9,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(children: [
                      Expanded(
                        flex: 7,
                        child: CustomTextField(
                          controller: _messageController,
                          hintText: "Start a new chat",
                          suffixIcon: isEditing
                              ? "assets/images/tick.png"
                              : "assets/images/ic_sent.png",
                          onTapSurfix: () {
                            if (controller.oneToOneMessages.isEmpty) {
                              Map<String, dynamic> chatData = {
                                "participants": [
                                  {
                                    "userId": chatId,
                                    "name": chatName,
                                    "userRole": userRole ?? 'client'
                                  }
                                ],
                                "content": _messageController.text,
                                "chatStatus": "active"
                              };
                              controller.addOneToOneChats(chatData);
                              _messageController.clear();
                            } else {
                              if (isEditing) {
                                if (_messageController.text.isNotEmpty &&
                                    messageId.isNotEmpty) {
                                  controller.editMessage(
                                      roomId: chatId,
                                      messageId: messageId,
                                      senderToken: token,
                                      messagePayload: {
                                        'content': _messageController.text
                                      });
                                  setState(() {
                                    _messageController.text = '';
                                    isEditing = false;
                                    messageId = '';
                                  });
                                }
                              } else {
                                if (_messageController.text.isNotEmpty) {
                                  controller.sendMessage(
                                      userToken: token,
                                      chatId: controller
                                          .oneToOneMessages.first.chatId!,
                                      messagePayload: {
                                        'content': _messageController.text
                                      });
                                  _messageController.text = '';
                                }
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      isEditing
                          ? Expanded(
                              flex: 3,
                              child: CustomButton(
                                  onTap: () {
                                    setState(() {
                                      isEditing = false;
                                      _messageController.text = '';
                                    });
                                  },
                                  color: pinkColor,
                                  title: "Cancel"))
                          : const SizedBox()
                    ]),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
