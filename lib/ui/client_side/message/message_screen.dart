import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/admin_model/one_to_one.dart';
import 'package:showphaze/network/model/admin_model/search_user_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/message/controller/create_new_chat_controller.dart';
import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/ui/admin/message/widgets/create_chat_modal.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import '../../../widgets/custom_widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_text_field.dart';

class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen>
    with SingleTickerProviderStateMixin {
  final MessageController controller = Get.put(MessageController());
  // final NewChatController _newChatController = Get.put(NewChatController());
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _oneToOneSearchController =
      TextEditingController();
  late TabController tabController;
  String currentUserId = '';
  Timer? debounceTimer;
  bool isLoading = true;
  bool isGroupsLoaded = false;
  bool isOneToOneLoaded = false;
  late final UserModel? userModel;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData();

    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomWidgets.showLoader();
    });

    // Kick off both loads in parallel
    final Future<void> loadGroups = controller.fetchChatRooms().then((_) {
      controller.joinGroupChat(controller.filteredChatRooms);
      if (mounted) {
        setState(() {
          isGroupsLoaded = true;
        });
      }
    });
    final Future<void> loadOneToOne = controller.fetchOneToOneChats().then((_) {
      controller.joinRoom(controller.filteredOneToOneRooms);
      if (mounted) {
        setState(() {
          isOneToOneLoaded = true;
        });
      }
    });

    // Hide loader as soon as ANY list is ready so UI can render quickly
    Future.any([loadGroups, loadOneToOne]).then((_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      CustomWidgets.hideLoader();
    }).catchError((error) {
      log("Error (first load): $error");
      CustomWidgets.hideLoader();
    });

    // Still wait for the other load in background; no loader after first
    Future.wait([loadGroups, loadOneToOne]).catchError((error) {
      log("Error (second load): $error");
    });

    currentUserId = Get.find<Storage>().restoreUserData().id!;
    _oneToOneSearchController.addListener(() {
      if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();

      debounceTimer = Timer(const Duration(seconds: 2), () {
        String searchTerms = _oneToOneSearchController.text.trim();
        if (searchTerms.isNotEmpty) {
          controller.searchAllClientSideUser(search: searchTerms).then((value) {
            setState(() {});
          });
        } else {
          controller.searchedUser.clear();
          setState(() {});
        }
      });
    });

    controller.setup(currentUserId);
    super.initState();
  }

  void onGroupClicked(String chatId) {
    int chatIndex =
        controller.filteredChatRooms.indexWhere((chat) => chat.id == chatId);

    if (chatIndex != -1) {
      var chat = controller.filteredChatRooms[chatIndex];

      var self = chat.participants?.firstWhere(
          (participant) => participant.userId == currentUserId,
          orElse: () => Participant());
      self?.unreadMsgCount = 0;
      controller.filteredChatRooms.refresh();
    }
  }

  void onChatClicked(String chatId) {
    int chatIndex = controller.filteredOneToOneRooms
        .indexWhere((chat) => chat.id == chatId);

    if (chatIndex != -1) {
      var chat = controller.filteredOneToOneRooms[chatIndex];

      var self = chat.participants?.firstWhere(
          (participant) => participant.userId == currentUserId,
          orElse: () => OneToOneChatParticipant());
      self?.unreadMsgCount = 0;
      controller.filteredOneToOneRooms.refresh();
    }
  }

  final NewChatController _newChatController = Get.put(NewChatController());

  @override
  Widget build(BuildContext context) {
    _searchController.addListener(() {
      String searchTerms = _searchController.text.toLowerCase();

      if (searchTerms.isNotEmpty) {
        var newlist = controller.chatRooms
            .where(
                (room) => room.eventName!.toLowerCase().contains(searchTerms))
            .toList();

        controller.filteredChatRooms.value = newlist;
      } else {
        controller.filteredChatRooms.value = controller.chatRooms;
      }
    });
    _oneToOneSearchController.addListener(() {
      String searchTerms = _oneToOneSearchController.text.toLowerCase();

      if (searchTerms.isNotEmpty) {
        var newlist = controller.oneToOneRooms.where((room) {
          // Find the participant whose userId is not your own
          var otherParticipant = room.participants?.firstWhere(
            (participant) => participant.userId != currentUserId,
          );

          // Check if the participant ̀exists and if their name matches the search term
          return otherParticipant!.name!.toLowerCase().contains(searchTerms);
        }).toList();

        controller.filteredOneToOneRooms.value = newlist;
      } else {
        controller.filteredOneToOneRooms.value = controller.oneToOneRooms;
      }
    });
    void onChatClicked(String chatId) {
      int chatIndex = controller.filteredOneToOneRooms
          .indexWhere((chat) => chat.id == chatId);

      if (chatIndex != -1) {
        var chat = controller.filteredOneToOneRooms[chatIndex];

        var self = chat.participants
            ?.firstWhere((participant) => participant.userId == currentUserId);
        self?.unreadMsgCount = 0;

        controller.filteredOneToOneRooms.refresh();
      }
    }

    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: CustomBackgroundContainer(
            child: Column(
              children: [
                CommonHeading(),
                const CustomText(
                  text: "Messages",
                  textColor: whiteColor,
                  textSize: 16,
                ),
                SizedBox(
                  height: 1.h,
                ),

                /*Expanded(
                    child: Center(
                        child: CustomText(
                  text: "No Messages to dispaly",
                  textColor: whiteColor,
                )))*/

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Column(
                      children: [
                        Container(
                          height: 5.5.h,
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor, width: 2),
                              borderRadius: BorderRadius.circular(5)),
                          child: TabBar(
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: TextStyle(
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Kanit"),
                              dividerColor: Colors.transparent,
                              indicator: const BoxDecoration(
                                color: pinkColor,
                              ),
                              labelColor: whiteColor,
                              unselectedLabelColor: whiteColor,
                              controller: tabController,
                              tabs: const [
                                Tab(
                                  text: 'Event Chats',
                                ),
                                Tab(
                                  text: 'Admin',
                                ),
                              ]),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        if (!isLoading)
                          Expanded(
                            child: TabBarView(
                                physics: const NeverScrollableScrollPhysics(),
                                controller: tabController,
                                children: [
                                  Obx(() {
                                    controller.filteredChatRooms.sort((a, b) {
                                      if (a.lastActivityAt != null &&
                                          b.lastActivityAt != null) {
                                        return b.lastActivityAt!
                                            .compareTo(a.lastActivityAt!);
                                      } else {
                                        return 0;
                                      }
                                    });

                                    return RefreshIndicator(
                                      backgroundColor: pinkColor,
                                      color: whiteColor,
                                      onRefresh: () async {
                                        CustomWidgets.showLoader();
                                        try {
                                          await controller
                                              .fetchChatRooms()
                                              .then((_) {
                                            controller.joinGroupChat(
                                                controller
                                                    .filteredChatRooms);
                                          });
                                        } finally {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                              isGroupsLoaded = true;
                                            });
                                          }
                                          CustomWidgets.hideLoader();
                                        }
                                      },
                                      child: Column(
                                        children: [
                                          Column(
                                            children: [
                                              if (userModel?.userRole ==
                                                  "coordinator")
                                                CustomButton(
                                                    onTap: () {
                                                      _newChatController
                                                          .selectedParticipantIds
                                                          .clear();
                                                      _newChatController
                                                          .addedParticipants
                                                          .clear();
                                                      _newChatController
                                                          .selectedEventsId
                                                          .clear();
                                                      showCustomDialog(context);
                                                    },
                                                    color: pinkColor,
                                                    title: "Create New Chat"),
                                              SizedBox(
                                                height: 2.h,
                                              ),
                                              CustomTextField(
                                                underLine: false,
                                                hintText:
                                                    "Type here to search event...",
                                                controller: _searchController,
                                                borderColor: pinkColor,
                                                prefixIcon:
                                                    "assets/images/ic_search.png",
                                              ),
                                              SizedBox(
                                                height: 2.h,
                                              ),
                                            ],
                                          ),
                                          if (!isGroupsLoaded)
                                            const SizedBox.shrink()
                                          else if (controller
                                              .filteredChatRooms.isEmpty)
                                            const Center(
                                                child: Text(
                                              "No Data",
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.white),
                                            )),
                                          Expanded(
                                            child: ListView.builder(
                                              itemCount: controller
                                                  .filteredChatRooms.length,
                                              itemBuilder: (context, index) {
                                                final chatRoom = controller
                                                    .filteredChatRooms[index];

                                                final participantNames =
                                                    chatRoom.participants!
                                                        .map((p) => p.name)
                                                        .join(', ');
                                                final bool hasClient = chatRoom
                                                    .participants!
                                                    .any((p) =>
                                                        p.userRole == "client");

                                                var self = chatRoom.participants
                                                    ?.firstWhere(
                                                        (participant) =>
                                                            participant
                                                                .userId ==
                                                            currentUserId,
                                                        orElse: () =>
                                                            Participant());

                                                return Builder(
                                                    builder:
                                                        (itemContext) =>
                                                            InkWell(
                                                              onTap: () {
                                                                onGroupClicked(
                                                                    chatRoom
                                                                        .id!);
                                                                controller
                                                                    .selectedGroupChat
                                                                    .clear();
                                                                controller
                                                                    .selectGroupChat(
                                                                        chatRoom);
                                                                controller.markGroupMessageRead(
                                                                    roomId:
                                                                        chatRoom
                                                                            .id!);
                                                                Get.toNamed(
                                                                    Routes
                                                                        .eventChatScreen,
                                                                    arguments: {
                                                                      "chatId":
                                                                          chatRoom
                                                                              .id
                                                                    }); // Adjust route as necessary
                                                              },
                                                              child: Container(
                                                                // width: 95.w,
                                                                // height: 10.h,
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical:
                                                                        10),
                                                                margin:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        bottom:
                                                                            10),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          0.6),
                                                                  border: Border.all(
                                                                      color:
                                                                          pinkColor,
                                                                      width: 1),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              5),
                                                                ),
                                                                child: ListTile(
                                                                  minTileHeight:
                                                                      0,
                                                                  // dense: true,
                                                                  minVerticalPadding:
                                                                      4,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  leading:
                                                                      SizedBox(
                                                                    width: 40,
                                                                    child:
                                                                        Center(
                                                                      child: Image
                                                                          .asset(
                                                                        "assets/images/ic_adminuser.png",
                                                                        height:
                                                                            30,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  title: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Expanded(
                                                                        child:
                                                                            CustomText(
                                                                          text: chatRoom.eventName ??
                                                                              "",
                                                                          textColor:
                                                                              nameColor,
                                                                          textSize:
                                                                              12,
                                                                          maxlines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                        ),
                                                                      ),
                                                                      CustomText(
                                                                        text: CustomWidgets.formattedStringDateMonYyyy(chatRoom
                                                                            .createdAt!
                                                                            .toIso8601String()),
                                                                        textSize:
                                                                            10,
                                                                        textColor:
                                                                            pinkColor,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  subtitle:
                                                                      Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      hasClient
                                                                          ? CustomText(
                                                                              text: 'Client Name: ${chatRoom.participants!.firstWhere((p) => p.userRole == "client").name}',
                                                                              textColor: whiteColor,
                                                                              textSize: 8,
                                                                              maxlines: 1,
                                                                              overflow: TextOverflow.ellipsis,
                                                                            )
                                                                          : const CustomText(
                                                                              text: 'No Clients Added',
                                                                              textColor: whiteColor,
                                                                              textSize: 8,
                                                                            ),
                                                                      CustomText(
                                                                        text:
                                                                            '$participantNames and more...',
                                                                        maxlines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                        textColor:
                                                                            whiteColor,
                                                                        textSize:
                                                                            8,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  isThreeLine:
                                                                      true,

                                                                  trailing:
                                                                      Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      InkWell(
                                                                        onTapDown:
                                                                            (tap) {
                                                                          showMenu(
                                                                            context:
                                                                                context,
                                                                            position: RelativeRect.fromLTRB(
                                                                                tap.globalPosition.dx,
                                                                                tap.globalPosition.dy,
                                                                                tap.globalPosition.dx,
                                                                                tap.globalPosition.dy),
                                                                            color:
                                                                                blackColor,
                                                                            menuPadding:
                                                                                EdgeInsets.zero,
                                                                            items: [
                                                                              PopupMenuItem(
                                                                                onTap: () async {
                                                                                  await controller.fetchGroupEventDetail(chatRoom.id!);
                                                                                  if (controller.groupEventDetail.isNotEmpty) {
                                                                                    showViewDetailDialog();
                                                                                  } else {
                                                                                    CustomWidgets.errorSnackBar(content: "No group event details available.");
                                                                                  }
                                                                                },
                                                                                value: 'View Details',
                                                                                child: const CustomText(
                                                                                  text: "View Details",
                                                                                  textColor: whiteColor,
                                                                                  textSize: 11,
                                                                                ),
                                                                              ),
                                                                              // PopupMenuItem(
                                                                              //   onTap: () {
                                                                              //     String newStatus = chatRoom.chatStatus == 'active' ? 'inActive' : 'active';
                                                                              //     controller.updateChatStatus(roomId: chatRoom.id!, chatStatus: newStatus);
                                                                              //   },
                                                                              //   value: 'chatStatus',
                                                                              //   child: CustomText(
                                                                              //     text: chatRoom.chatStatus == 'active' ? 'Deactivate' : 'Activate',
                                                                              //     textColor: whiteColor,
                                                                              //     textSize: 11,
                                                                              //   ),
                                                                              // ),
                                                                            ],
                                                                          );
                                                                        },
                                                                        child:
                                                                            const Icon(
                                                                          Icons
                                                                              .more_vert,
                                                                          color:
                                                                              whiteColor,
                                                                          size:
                                                                              24,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height:
                                                                            8,
                                                                      ),
                                                                      (self?.unreadMsgCount ?? 0) >
                                                                              0
                                                                          ? Expanded(
                                                                              child: Container(
                                                                                // padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                                                decoration: BoxDecoration(
                                                                                  color: pinkColor,
                                                                                  borderRadius: BorderRadius.circular(12),
                                                                                ),
                                                                                height: 25,
                                                                                width: 25,
                                                                                child: Center(
                                                                                  child: Text(
                                                                                    '${self?.unreadMsgCount}',
                                                                                    style: const TextStyle(
                                                                                      color: Colors.white,
                                                                                      fontSize: 12,
                                                                                      fontWeight: FontWeight.bold,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            )
                                                                          : const SizedBox()
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ));
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  RefreshIndicator(
                                    backgroundColor: pinkColor,
                                    color: whiteColor,
                                    onRefresh: () async {
                                      CustomWidgets.showLoader();
                                      try {
                                        await controller
                                            .fetchOneToOneChats()
                                            .then((_) {
                                          controller.joinRoom(controller
                                              .filteredOneToOneRooms);
                                        });
                                      } finally {
                                        if (mounted) {
                                          setState(() {
                                            isLoading = false;
                                            isOneToOneLoaded = true;
                                          });
                                        }
                                        CustomWidgets.hideLoader();
                                      }
                                    },
                                    child: Column(
                                      children: [
                                        CustomTextField(
                                          controller: _oneToOneSearchController,
                                          hintText: 'Type here to search...',
                                          prefixIcon:
                                              "assets/images/ic_search.png",
                                        ),
                                        SizedBox(height: 1.5.h),
                                        Obx(() {
                                          // Sort filteredOneToOneRooms by latest message's createdAt
                                          controller.filteredOneToOneRooms
                                              .sort((a, b) {
                                            if (a.latestMessage != null &&
                                                b.latestMessage != null) {
                                              return b.latestMessage!.createdAt!
                                                  .compareTo(a.latestMessage!
                                                      .createdAt!);
                                            } else {
                                              return 0;
                                            }
                                          });

                                          List<SearchUserModel>
                                              combinedUserList = [];

                                          if (_oneToOneSearchController
                                              .text.isNotEmpty) {
                                            // Find matching users in filteredOneToOneRooms
                                            final filteredRoomsWithMatch =
                                                controller.filteredOneToOneRooms
                                                    .where((room) {
                                              final otherParticipant = room
                                                  .participants
                                                  ?.firstWhere((p) =>
                                                      p.userId !=
                                                      currentUserId);
                                              return otherParticipant?.name
                                                      ?.toLowerCase()
                                                      .contains(
                                                          _oneToOneSearchController
                                                              .text
                                                              .toLowerCase()) ??
                                                  false;
                                            }).toList();

                                            final searchedUsers = controller
                                                .searchedUser
                                                .where((user) {
                                              return user.fullName
                                                      ?.toLowerCase()
                                                      .contains(
                                                          _oneToOneSearchController
                                                              .text
                                                              .toLowerCase()) ??
                                                  false;
                                            }).toList();

                                            final matchedRoomUserIds =
                                                filteredRoomsWithMatch
                                                    .map((room) => room
                                                        .participants
                                                        ?.firstWhere((p) =>
                                                            p.userId !=
                                                            currentUserId)
                                                        .userId)
                                                    .toSet();

                                            final filteredSearchedUsers =
                                                searchedUsers.where((user) {
                                              return !matchedRoomUserIds
                                                  .contains(user.id);
                                            }).toList();

                                            // Add filteredOneToOneRooms at the top
                                            combinedUserList = [
                                              ...filteredRoomsWithMatch
                                                  .map((room) {
                                                final otherParticipant = room
                                                    .participants
                                                    ?.firstWhere((p) =>
                                                        p.userId !=
                                                        currentUserId);
                                                return SearchUserModel(
                                                  id: otherParticipant?.userId,
                                                  fullName:
                                                      otherParticipant?.name,
                                                  profileImage: otherParticipant
                                                      ?.profileImage,
                                                  email: "",
                                                  userRole: otherParticipant
                                                      ?.userRole,
                                                );
                                              }),
                                              ...filteredSearchedUsers
                                            ];
                                          } else {
                                            return Expanded(
                                              child: ListView.builder(
                                                shrinkWrap: true,
                                                itemCount: controller
                                                    .filteredOneToOneRooms
                                                    .length,
                                                itemBuilder: (context, index) {
                                                  final OneToOneChat chat =
                                                      controller
                                                              .filteredOneToOneRooms[
                                                          index];
                                                  var otherParticipant = chat
                                                      .participants
                                                      ?.firstWhere(
                                                    (participant) =>
                                                        participant.userId !=
                                                        currentUserId,
                                                  );
                                                  var self = chat.participants
                                                      ?.firstWhere(
                                                    (participant) =>
                                                        participant.userId ==
                                                        currentUserId,
                                                  );

                                                  return InkWell(
                                                    onTap: () {
                                                      onChatClicked(chat.id!);
                                                      controller.markRead(
                                                          roomId: chat.id!);
                                                      Get.toNamed(
                                                        Routes.adminChatScreen,
                                                        arguments: {
                                                          'chatId': chat.id,
                                                          'chatName':
                                                              otherParticipant
                                                                  ?.name,
                                                          'profileImage':
                                                              otherParticipant
                                                                  ?.profileImage,
                                                          'userRole':
                                                              otherParticipant
                                                                  ?.userRole,
                                                        },
                                                      );
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 10),
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 10),
                                                      decoration: BoxDecoration(
                                                        color: blackColor
                                                            .withOpacity(0.6),
                                                        border: Border.all(
                                                            color: pinkColor,
                                                            width: 1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          CircleAvatar(
                                                            radius: 5.5.h / 2,
                                                            backgroundImage: otherParticipant
                                                                        ?.profileImage !=
                                                                    null
                                                                ? NetworkImage(
                                                                    otherParticipant!
                                                                        .profileImage!)
                                                                : const AssetImage(
                                                                        'assets/images/ic_user_placeholder.png')
                                                                    as ImageProvider,
                                                          ),
                                                          SizedBox(width: 4.w),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                CustomText(
                                                                  text: otherParticipant
                                                                          ?.name ??
                                                                      "",
                                                                  textColor:
                                                                      greenColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  textSize: 12,
                                                                ),
                                                                CustomText(
                                                                  maxlines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  text: chat
                                                                          .latestMessage
                                                                          ?.content ??
                                                                      "N/A",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 10,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          (self?.unreadMsgCount ??
                                                                      0) >
                                                                  0
                                                              ? Container(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          6,
                                                                      vertical:
                                                                          2),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        pinkColor,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            12),
                                                                  ),
                                                                  constraints: const BoxConstraints(
                                                                      minWidth:
                                                                          30,
                                                                      minHeight:
                                                                          30),
                                                                  child: Center(
                                                                    child: Text(
                                                                      '${self?.unreadMsgCount}',
                                                                      style:
                                                                          const TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontSize:
                                                                            12,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                )
                                                              : Container(),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          }

                                          return Expanded(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              itemCount:
                                                  combinedUserList.length,
                                              itemBuilder: (context, index) {
                                                final SearchUserModel user =
                                                    combinedUserList[index];
                                                return InkWell(
                                                  onTap: () {
                                                    // Check if the user exists in filteredOneToOneRooms
                                                    final existingRoom =
                                                        controller
                                                            .filteredOneToOneRooms
                                                            .firstWhereOrNull(
                                                      (room) =>
                                                          room.participants?.any(
                                                              (participant) =>
                                                                  participant
                                                                      .userId ==
                                                                  user.id) ??
                                                          false,
                                                    );

                                                    // Use existing room's chatId if available, else use searched user's ID
                                                    final chatId =
                                                        existingRoom?.id ??
                                                            user.id;

                                                    onChatClicked(chatId!);
                                                    if (existingRoom != null) {
                                                      controller.markRead(
                                                          roomId: chatId);
                                                    }
                                                    // else {
                                                    //   controller.joinNewRoom(user.id!);
                                                    // }

                                                    Get.toNamed(
                                                      Routes.adminChatScreen,
                                                      arguments: {
                                                        'chatId': chatId,
                                                        'chatName':
                                                            user.fullName,
                                                        'profileImage':
                                                            user.profileImage,
                                                        'userRole':
                                                            user.userRole,
                                                      },
                                                    );
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 10),
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    decoration: BoxDecoration(
                                                      color: blackColor
                                                          .withOpacity(0.6),
                                                      border: Border.all(
                                                          color: pinkColor,
                                                          width: 1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: 5.5.h / 2,
                                                          backgroundImage: user
                                                                      .profileImage !=
                                                                  null
                                                              ? NetworkImage(user
                                                                  .profileImage!)
                                                              : const AssetImage(
                                                                      'assets/images/ic_user_placeholder.png')
                                                                  as ImageProvider,
                                                        ),
                                                        SizedBox(width: 4.w),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomText(
                                                                text: user
                                                                    .fullName!,
                                                                textColor:
                                                                    greenColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                textSize: 12,
                                                              ),
                                                              CustomText(
                                                                maxlines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                text:
                                                                    user.email ??
                                                                        "N/A",
                                                                textColor:
                                                                    whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w300,
                                                                textSize: 10,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ]),
                          )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ));
  }

  void showViewDetailDialog() {
    if (controller.groupEventDetail.isEmpty) {
      log('No group event details available.');
      return;
    }

    final groupDetail = controller.groupEventDetail.first;
    final roles =
        groupDetail.participants?.map((p) => p.userRole).toSet().toList() ?? [];
    String? selectedRole;

    showDialog(
      context: Get.context!,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => Dialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CustomText(
                        text: "View Chat Details",
                        textColor: Colors.white,
                      ),
                      const SizedBox(height: 16),

                      // Group Name Display
                      Container(
                        padding: const EdgeInsets.all(8),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/ic_adminuser.png',
                              width: 26,
                              height: 26,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomText(
                                text: groupDetail.eventName ??
                                    groupDetail.groupName ??
                                    "Unnamed Group",
                                textSize: 11,
                                textColor: Colors.white,
                                maxlines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Roles List
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.55,
                        child: ListView.builder(
                          itemCount: roles.length,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            final role = roles[index];
                            bool isSelected = selectedRole ==
                                role; // Check if this role is selected

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedRole = isSelected
                                      ? null
                                      : role; // Toggle selection
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.white, width: 1),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            text: role ?? "",
                                            textSize: 11,
                                            textColor: Colors.white,
                                          ),
                                        ),
                                        Icon(
                                          isSelected
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                  .keyboard_arrow_down_rounded,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                    if (isSelected) // Show participants only if this role is selected
                                      Container(
                                        constraints: const BoxConstraints(
                                            maxHeight: 200),
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: groupDetail.participants
                                                  ?.where(
                                                      (p) => p.userRole == role)
                                                  .length ??
                                              0,
                                          itemBuilder: (BuildContext context,
                                              int index) {
                                            final filteredParticipants =
                                                groupDetail
                                                    .participants!
                                                    .where((p) =>
                                                        p.userRole == role)
                                                    .toList();
                                            final participant =
                                                filteredParticipants[index];

                                            return Container(
                                              margin: const EdgeInsets.all(8),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: Colors.white,
                                                    width: 1),
                                              ),
                                              child: ListTile(
                                                minTileHeight: 0,
                                                leading: CircleAvatar(
                                                  radius: 18,
                                                  backgroundImage: participant
                                                              .profileImage !=
                                                          null
                                                      ? NetworkImage(participant
                                                          .profileImage!)
                                                      : null,
                                                  child: participant
                                                              .profileImage ==
                                                          null
                                                      ? const Icon(Icons.person,
                                                          color: Colors.grey)
                                                      : null,
                                                ),
                                                title: CustomText(
                                                  text: participant.name ??
                                                      'Unknown',
                                                  textColor: Colors.white,
                                                  textSize: 12,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),

                  // Close Button
                  CustomStrokeBtn(
                    onTap: () => Get.back(),
                    title: "Close",
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
