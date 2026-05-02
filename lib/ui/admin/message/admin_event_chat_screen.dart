import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/admin_model/group_post_model.dart';
import 'package:showphaze/storage/get_storage.dart';
// Import your MessageController

import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class AdminEventChatScreen extends StatefulWidget {
  const AdminEventChatScreen({super.key});

  @override
  State<AdminEventChatScreen> createState() => _AdminEventChatScreenState();
}

class _AdminEventChatScreenState extends State<AdminEventChatScreen> {
  // GroupChatRoomModel roomModel = GroupChatRoomModel(
  //     id: '',
  //     eventId: '',
  //     eventName: '',
  //     chatStatus: '',
  //     participants: [],
  //     deletedParticipants: [],
  //     isEvent: false,
  //     isArchived: false,
  //     lastActivityAt: DateTime.now(),
  //     createdAt: DateTime.now(),
  //     updatedAt: DateTime.now(),
  //     latestMessage: '',
  //     eventStart: DateTime.now(),
  //     eventEnd: DateTime.now());
  final TextEditingController _messageTextController = TextEditingController();
  final TextEditingController _replyMessageTextController =
      TextEditingController();

  Map<String, dynamic> arguments = Get.arguments;

  final Map<String, bool> _isExpanded = {};

  final ScrollController _scrollController = ScrollController();
  bool isLoading = true;
  String currentUserId = '';

  String? chatId;
  String? replyingMessageId;
  final MessageController _messageController = Get.put(MessageController());

  @override
  void initState() {
    chatId = arguments['chatId'] as String?;
    currentUserId = Get.find<Storage>().restoreUserData().id!;

    // roomModel = _messageController.selectedGroupChat.first;
    _messageController.fetchMessages(chatId!).then((_) {
      setState(() {
        isLoading = false;
      });
    });
    _messageController.messages.listen((messages) {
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
        _messageController.selectedGroupChat.clear();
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
                    _messageController.selectedGroupChat.clear();
                    Get.back();
                  }),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: RefreshIndicator(
                      backgroundColor: pinkColor,
                      color: whiteColor,
                      onRefresh: () async {
                        await _messageController
                            .fetchMessages(chatId!)
                            .then((_) {
                          setState(() {
                            isLoading = false;
                          });
                        });
                        _messageController.messages.listen((messages) {
                          _scrollToBottom();
                        });
                      },
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        child: Column(
                          children: [
                            _buildGroupInfo(),
                            SizedBox(height: 1.h),

                            // Message List
                            if (!isLoading)
                              Obx(() {
                                return ListView.builder(
                                  shrinkWrap: true,
                                  reverse: false,
                                  itemCount: _messageController.messages.length,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final message =
                                        _messageController.messages[index];
                                    final List<Participants> pat =
                                        message.chatId?.participants ?? [];
                                    final List deletedPat =
                                        message.chatId?.deletedParticipants ??
                                            [];
                                    return buildMessageItem(
                                        message, pat, deletedPat);
                                  },
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ((_messageController.messages.isNotEmpty &&
                              _messageController.messages.first.chatId
                                      ?.deletedParticipants !=
                                  null &&
                              _messageController
                                  .messages.first.chatId!.deletedParticipants!
                                  .any((participant) =>
                                      participant.userId == currentUserId)) ||
                          _messageController.selectedGroupChat.isNotEmpty &&
                              _messageController.selectedGroupChat.first
                                      .deletedParticipants !=
                                  null &&
                              _messageController
                                  .selectedGroupChat.first.deletedParticipants!
                                  .any((participant) =>
                                      participant.userId == currentUserId))
                      ? const CustomText(
                          text: 'You are no longer a participant in this group',
                          textColor: whiteColor,
                          textSize: 12,
                        )
                      : (_messageController.messages.isNotEmpty &&
                                  _messageController.messages.first.chatId?.chatStatus ==
                                      'active') ||
                              (_messageController.selectedGroupChat.isNotEmpty &&
                                  _messageController.selectedGroupChat.first.chatStatus ==
                                      'active')
                          // : _messageController.messages.isNotEmpty &&
                          //         _messageController
                          //                 .messages.first.chatId?.chatStatus ==
                          //             'active'
                          ? CustomTextField(
                              controller: _messageTextController,
                              hintText: "Start a new chat",
                              suffixIcon: "assets/images/ic_sent.png",
                              onTapSurfix: () {
                                if (_messageTextController.text.isNotEmpty) {
                                  _messageController.sendNewGroupMessage(
                                    chatId: chatId!,
                                    messagePayload: {
                                      'content': _messageTextController.text
                                    },
                                  );
                                  _messageTextController.clear();
                                }
                              },
                            )
                          : const CustomText(
                              text: "The chat is inactive",
                              textColor: whiteColor,
                              textSize: 12,
                            )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget to build the group info
  Widget _buildGroupInfo() {
    return Obx(() {
      if (_messageController.messages.isEmpty &&
          _messageController.selectedGroupChat.isEmpty) {
        return const CustomText(
          text: 'No group information available',
          textColor: whiteColor,
          textSize: 12,
        );
      }

      final roomModel = _messageController.messages.isNotEmpty
          ? _messageController.messages.first.chatId
          : null;

      final selectedRoom = _messageController.selectedGroupChat.isNotEmpty
          ? _messageController.selectedGroupChat.first
          : null;

      if (roomModel == null && selectedRoom == null) {
        return const CustomText(
          text: 'No group information available',
          textColor: whiteColor,
          textSize: 12,
        );
      }

      final eventName = roomModel?.eventName ?? selectedRoom?.eventName ?? '';

      final eventStart = roomModel?.eventId?.eventStart ??
          selectedRoom?.eventStart.toString() ??
          '';

      final eventEnd = roomModel?.eventId?.eventEnd ??
          selectedRoom?.eventEnd.toString() ??
          '';

      final participants =
          roomModel?.participants ?? selectedRoom?.participants ?? [];

      final coordinatorNames = participants
          .where((dynamic e) => e.userRole == 'coordinator')
          .map((dynamic e) => e.name)
          .join(', ');

      return Container(
        width: 95.w,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: eventName,
                    style: TextStyle(
                      color: nameColor,
                      fontWeight: FontWeight.w400,
                      fontSize: isTab() ? 10.sp : 14,
                    ),
                  ),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text:
                        '(${CustomWidgets.formattedStringDateMonthDayYear(eventStart)} - ${CustomWidgets.formattedStringDateMonthDayYear(eventEnd)})',
                    style: TextStyle(
                      color: pinkColor,
                      fontWeight: FontWeight.w400,
                      fontSize: isTab() ? 6.sp : 12,
                    ),
                  ),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.visible,
            ),

            // Coordinator
            CustomText(
              text:
                  "Co-Ordinator: ${coordinatorNames.isEmpty ? "Not Assigned" : coordinatorNames}",
              textAlign: TextAlign.center,
              textColor: whiteColor,
              fontWeight: FontWeight.w400,
              textSize: 11,
            ),

            // Total Members
            CustomText(
              text: "Total Members: ${participants.length}",
              textSize: 12,
              textColor: Colors.grey,
            ),
          ],
        ),
      );
    });
  }

  Widget buildMessageItem(GroupMessages message, List<dynamic> participants,
      List<dynamic> deletedParticipants) {
    final totalParticipants = [...participants, ...deletedParticipants];
    Participants? sender = totalParticipants.firstWhere(
      (participant) => participant.userId == message.senderId,
      orElse: () => Participants(),
    );
    // Safeguard against null values in message fields
    return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: blackColor.withOpacity(0.6),
          border: Border.all(color: greenColor, width: 1),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMessageHeader(message, sender),
            Divider(color: greenColor.withOpacity(.5), height: 3.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: CustomText(
                text: message.content ?? '',
                textColor: whiteColor,
                fontWeight: FontWeight.w400,
                textSize: 10,
              ),
            ),
            if (message.replies != null && message.replies!.isNotEmpty)
              _buildReplies(message, totalParticipants),
            if (_messageController.filteredChatRooms.any((chatRoom) =>
                chatRoom.id == chatId && chatRoom.chatStatus == 'active'))
              Padding(
                padding: const EdgeInsets.all(10),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      replyingMessageId = message.id;
                    });
                  },
                  child: replyingMessageId == message.id
                      ? CustomTextField(
                          controller: _replyMessageTextController,
                          hintText: "Reply...",
                          suffixIcon: "assets/images/ic_sent.png",
                          onTapSurfix: () {
                            if (_replyMessageTextController.text.isNotEmpty) {
                              _messageController.sendReplyNewGroupMessage(
                                postId: message.postId,
                                parentId: message.id!,
                                chatId: chatId!,
                                messagePayload: {
                                  'content': _replyMessageTextController.text
                                },
                              );
                              _replyMessageTextController.clear();
                              setState(() {
                                replyingMessageId = null;
                              });
                            }
                          },
                        )
                      : Row(
                          children: [
                            Image(
                              image: const AssetImage(
                                  'assets/images/ic_reply.png'),
                              height: 3.h,
                            ),
                            const CustomText(
                              text: '  Reply',
                              textColor: whiteColor,
                              fontWeight: FontWeight.w400,
                              textSize: 10,
                            ),
                          ],
                        ),
                ),
              ),
          ],
        ));
  }

  Widget _buildMessageHeader(GroupMessages message, Participants? sender) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, top: 10, right: 10),
      child: Row(
        children: [
          ClipOval(
            child: message.postDetails?.first.profileImage != null ||
                    sender?.profileImage != null &&
                        sender!.profileImage!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: message.postDetails?.first.profileImage != null
                        ? message.postDetails!.first.profileImage!
                        : sender!.profileImage!,
                    height: 5.h,
                    width: 5.h,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      "assets/images/ic_user_placeholder.png",
                      height: 5.h,
                      width: 5.h,
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    "assets/images/ic_user_placeholder.png",
                    height: 5.h,
                    width: 5.h,
                    fit: BoxFit.cover,
                  ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: message.postDetails?.first.createdBy ?? 'Unknown',
                  // Show sender's name or "Unknown"
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 12,
                ),
                CustomText(
                  text:
                      "${CustomWidgets.formattedStringDateMonthDayYear(message.timestamp!).toString()} ${CustomWidgets.formattedStringTime(message.timestamp!)}",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w400,
                  textSize: 9,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplies(GroupMessages message, List<dynamic> participants) {
    int replyCount = message.replies?.length ?? 0;
    bool isExpanded = _isExpanded[message.id] ?? false;

    List<GroupMessages> displayedReplies;
    if (isExpanded || replyCount <= 3) {
      displayedReplies = message.replies!;
    } else {
      displayedReplies = [
        ...message.replies!.take(1),
        ...message.replies!.skip(replyCount - 2),
      ];
    }

    return Column(
      children: [
        Column(
          children: [
            ...displayedReplies.take(1).map((reply) {
              Participants? replySender = participants.firstWhere(
                  (participant) => participant.userId == reply.senderId,
                  orElse: () => Participants());
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: greenColor.withOpacity(.5), height: 2.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipOval(
                          child: message.postDetails?.first.profileImage !=
                                      null ||
                                  replySender?.profileImage != null &&
                                      replySender!.profileImage!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: message.postDetails?.first
                                              .profileImage !=
                                          null
                                      ? message.postDetails!.first.profileImage!
                                      : replySender!.profileImage!,
                                  height: 5.h,
                                  width: 5.h,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      CupertinoActivityIndicator(
                                    color: whiteColor,
                                    radius: 15,
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    "assets/images/ic_user_placeholder.png",
                                    height: 5.h,
                                    width: 5.h,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Image.asset(
                                  "assets/images/ic_user_placeholder.png",
                                  height: 5.h,
                                  width: 5.h,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CustomText(
                                    text:
                                        '${message.postDetails?.first.createdBy ?? replySender?.name ?? "Unknown"} ',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 12,
                                  ),
                                  CustomText(
                                    text:
                                        "${CustomWidgets.formattedStringDateMonthDayYear(reply.timestamp!).toString()} ${CustomWidgets.formattedStringTime(reply.timestamp!)}",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                              CustomText(
                                text: reply.content ?? '',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 10,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            if (replyCount > 3 && !isExpanded)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded[message.id!] = true;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: CustomText(
                    text: "${replyCount - 3} more messages...",
                    textColor: greenColor,
                    fontWeight: FontWeight.w400,
                    textSize: 10,
                  ),
                ),
              ),
            ...displayedReplies.skip(1).map((reply) {
              Participants? replySender = participants.firstWhere(
                  (participant) => participant.userId == reply.senderId,
                  orElse: () => Participants());
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: greenColor.withOpacity(.5), height: 2.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipOval(
                          child: reply.profileImage != null &&
                                  reply.profileImage!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: reply.profileImage!,
                                  height: 4.h,
                                  width: 4.h,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    "assets/images/ic_user_placeholder.png",
                                    height: 4.h,
                                    width: 4.h,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Image.asset(
                                  "assets/images/ic_user_placeholder.png",
                                  height: 4.h,
                                  width: 4.h,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CustomText(
                                    text: '${replySender?.name} ',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 12,
                                  ),
                                  CustomText(
                                    text:
                                        "${CustomWidgets.formattedStringDateMonthDayYear(reply.timestamp!).toString()} ${CustomWidgets.formattedStringTime(reply.timestamp!)}",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                              CustomText(
                                text: reply.content ?? '',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 10,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        if (isExpanded && replyCount > 3)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded[message.id!] = false;
              });
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: CustomText(
                text: "Collapse messages",
                textColor: greenColor,
                fontWeight: FontWeight.w400,
                textSize: 10,
              ),
            ),
          ),
      ],
    );
  }
}
