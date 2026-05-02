import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/admin_model/one_to_one.dart';
import 'package:showphaze/network/model/admin_model/search_user_model.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/message/controller/create_new_chat_controller.dart';
import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/ui/admin/message/widgets/create_chat_modal.dart';
import 'package:showphaze/ui/admin/message/widgets/participant_tile.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import '../../../widgets/custom_widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_text_field.dart';

class AdminMessageScreen extends StatefulWidget {
  const AdminMessageScreen({super.key});

  @override
  State<AdminMessageScreen> createState() => _AdminMessageScreenState();
}

class _AdminMessageScreenState extends State<AdminMessageScreen>
    with SingleTickerProviderStateMixin {
  final MessageController controller = Get.put(MessageController());
  final NewChatController _newChatController = Get.put(NewChatController());
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _oneToOneSearchController =
      TextEditingController();
  String currentUserId = '';
  late TabController tabController;
  Timer? debounceTimer;

  bool isLoading = true;

  @override
  void initState() {
    currentUserId = Get.find<Storage>().restoreUserData().id!;

    controller.setup(currentUserId);
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    _loadInitialData();

    _searchController.addListener(() {
      String searchTerms = _searchController.text.toLowerCase();
      controller.filteredChatRooms.value = searchTerms.isNotEmpty
          ? controller.chatRooms
              .where(
                  (room) => room.eventName!.toLowerCase().contains(searchTerms))
              .toList()
          : controller.chatRooms;
    });
    _oneToOneSearchController.addListener(() {
      if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();

      debounceTimer = Timer(const Duration(seconds: 2), () {
        String searchTerms = _oneToOneSearchController.text.trim();
        if (searchTerms.isNotEmpty) {
          controller.searchAllAdminSideUser(search: searchTerms).then((value) {
            if (mounted) {
              setState(() {});
            }
          });
        } else {
          controller.searchedAdminUser.clear();
          if (mounted) {
            setState(() {});
          }
        }
      });
    });

    super.initState();
  }

  Future<void> _loadInitialData() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      await Future.wait<void>([
        controller.fetchChatRooms().then((_) {
          if (mounted) {
            controller.joinGroupChat(controller.filteredChatRooms);
          }
        }),
        controller.fetchOneToOneChats().then((_) {
          if (mounted) {
            controller.joinRoom(controller.filteredOneToOneRooms);
          }
        }),
      ]);

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (error) {
      log("Error $error");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        CustomWidgets.errorSnackBar(
          content: "Failed to load data. Please try again.",
        );
      }
    }
  }

  @override
  void dispose() {
    _oneToOneSearchController.dispose();
    _searchController.dispose();
    debounceTimer?.cancel();
    super.dispose();
  }

  void onChatClicked(String chatId) {
    int chatIndex = controller.filteredOneToOneRooms
        .indexWhere((chat) => chat.id == chatId);

    if (chatIndex != -1) {
      var chat = controller.filteredOneToOneRooms[chatIndex];

      var self = chat.participants!
          .firstWhere((participant) => participant.userId == currentUserId);
      self.unreadMsgCount = 0;
      controller.filteredOneToOneRooms.refresh();
    }
  }

  void onGroupClicked(String chatId) {
    int chatIndex =
        controller.filteredChatRooms.indexWhere((chat) => chat.id == chatId);

    if (chatIndex != -1) {
      var chat = controller.filteredChatRooms[chatIndex];

      var self = chat.participants!.firstWhere(
        (participant) => participant.userId == currentUserId,
        orElse: () => Participant(),
      );

      self.unreadMsgCount = 0;
      controller.filteredChatRooms.refresh();
    }
  }

  bool isViewDetailOpen = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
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
            Expanded(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(children: [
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
                          text: 'Event Chat',
                        ),
                        Tab(
                          text: 'Chat',
                        ),
                      ]),
                ),
                SizedBox(
                  height: 2.h,
                ),
                SizedBox(
                  height: 2.h,
                ),
                Expanded(
                    child: isLoading
                        ? CustomWidgets.cupertino()
                        : TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: tabController,
                            children: [
                                RefreshIndicator(
                                  backgroundColor: pinkColor,
                                  color: whiteColor,
                                  onRefresh: () async {
                                    await controller.fetchChatRooms().then((_) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                      controller.joinGroupChat(
                                          controller.filteredChatRooms);
                                    });
                                  },
                                  child: Column(
                                    children: [
                                      Column(
                                        children: [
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
                                            hintText: "Search here",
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
                                      Obx(() {
                                        controller.filteredChatRooms
                                            .sort((a, b) {
                                          if (a.lastActivityAt != null &&
                                              b.lastActivityAt != null) {
                                            return b.lastActivityAt!
                                                .compareTo(a.lastActivityAt!);
                                          } else {
                                            return 0;
                                          }
                                        });
                                        return Expanded(
                                          child: ListView.builder(
                                            itemCount: controller
                                                .filteredChatRooms.length,
                                            itemBuilder: (context, index) {
                                              final chatRoom = controller
                                                  .filteredChatRooms[index];
                                              final participantNames = chatRoom
                                                  .participants!
                                                  .map((p) => p.name)
                                                  .join(', ');
                                              var self = chatRoom.participants
                                                  ?.firstWhere(
                                                      (participant) =>
                                                          participant.userId ==
                                                          currentUserId,
                                                      orElse: () =>
                                                          Participant());

                                              final bool hasClient = chatRoom
                                                  .participants!
                                                  .any((p) =>
                                                      p.userRole == "client");
                                              return Builder(
                                                builder: (itemContext) =>
                                                    InkWell(
                                                  onTap: () {
                                                    onGroupClicked(
                                                        chatRoom.id!);
                                                    controller.selectedGroupChat
                                                        .clear();
                                                    controller.selectGroupChat(
                                                        chatRoom);
                                                    controller
                                                        .markGroupMessageRead(
                                                            roomId:
                                                                chatRoom.id!);
                                                    Get.toNamed(
                                                      Routes
                                                          .adminEventChatScreen,
                                                      arguments: {
                                                        "chatId": chatRoom.id
                                                      },
                                                    );
                                                  },
                                                  child: Container(
                                                    // width: 95.w,
                                                    // height: 10.h,  
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 10),
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(0.6),
                                                      border: Border.all(
                                                          color: pinkColor,
                                                          width: 1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    child: ListTile(
                                                      minTileHeight: 0,
                                                      // dense: true,
                                                      minVerticalPadding: 4,
                                                      contentPadding:
                                                          EdgeInsets.zero,
                                                      leading: SizedBox(
                                                        width: 40,
                                                        child: Center(
                                                          child: Image.asset(
                                                            "assets/images/ic_adminuser.png",
                                                            height: 30,
                                                          ),
                                                        ),
                                                      ),
                                                      title: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: CustomText(
                                                              text: chatRoom
                                                                      .eventName ??
                                                                  "",
                                                              textColor:
                                                                  nameColor,
                                                              textSize: 12,
                                                              maxlines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateYy(
                                                                    chatRoom
                                                                        .createdAt!
                                                                        .toIso8601String()),
                                                            textSize: 10,
                                                            textColor:
                                                                pinkColor,
                                                          ),
                                                        ],
                                                      ),
                                                      subtitle: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          hasClient
                                                              ? CustomText(
                                                                  text:
                                                                      'Client Name: ${chatRoom.participants!.firstWhere((p) => p.userRole == "client").name}',
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize: 8,
                                                                  maxlines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                )
                                                              : const CustomText(
                                                                  text:
                                                                      'No Clients Added',
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize: 8,
                                                                ),
                                                          CustomText(
                                                            text:
                                                                '$participantNames and more...',
                                                            maxlines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          ),
                                                        ],
                                                      ),
                                                      isThreeLine: true,

                                                      trailing: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          InkWell(
                                                            onTapDown: (tap) {
                                                              showMenu(
                                                                context:
                                                                    context,
                                                                position: RelativeRect.fromLTRB(
                                                                    tap.globalPosition
                                                                        .dx,
                                                                    tap.globalPosition
                                                                        .dy,
                                                                    tap.globalPosition
                                                                        .dx,
                                                                    tap.globalPosition
                                                                        .dy),
                                                                color:
                                                                    blackColor,
                                                                menuPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                items: [
                                                                  PopupMenuItem(
                                                                    value:
                                                                        'Edit',
                                                                    onTap:
                                                                        () async {
                                                                      await controller
                                                                          .fetchGroupEventDetail(
                                                                              chatRoom.id!);
                                                                      if (controller
                                                                          .groupEventDetail
                                                                          .isNotEmpty) {
                                                                        showEditDetailDialog(
                                                                            chatRoom.id!);
                                                                      } else {
                                                                        CustomWidgets.errorSnackBar(
                                                                            content:
                                                                                "No group event details available.");
                                                                      }
                                                                    },
                                                                    child:
                                                                        const CustomText(
                                                                      text:
                                                                          "Edit",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          11,
                                                                    ),
                                                                  ),
                                                                  PopupMenuItem(
                                                                    onTap:
                                                                        () async {
                                                                      await controller
                                                                          .fetchGroupEventDetail(
                                                                              chatRoom.id!);
                                                                      if (controller
                                                                          .groupEventDetail
                                                                          .isNotEmpty) {
                                                                        showViewDetailDialog();
                                                                      } else {
                                                                        CustomWidgets.errorSnackBar(
                                                                            content:
                                                                                "No group event details available.");
                                                                      }
                                                                    },
                                                                    value:
                                                                        'View Details',
                                                                    child:
                                                                        const CustomText(
                                                                      text:
                                                                          "View Details",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          11,
                                                                    ),
                                                                  ),
                                                                  PopupMenuItem(
                                                                    onTap: () {
                                                                      String newStatus = chatRoom.chatStatus ==
                                                                              'active'
                                                                          ? 'inActive'
                                                                          : 'active';
                                                                      controller.updateChatStatus(
                                                                          roomId: chatRoom
                                                                              .id!,
                                                                          chatStatus:
                                                                              newStatus);
                                                                    },
                                                                    value:
                                                                        'chatStatus',
                                                                    child:
                                                                        CustomText(
                                                                      text: chatRoom.chatStatus ==
                                                                              'active'
                                                                          ? 'Deactivate'
                                                                          : 'Activate',
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          11,
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                            child: const Icon(
                                                              Icons.more_vert,
                                                              color: whiteColor,
                                                              size: 24,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          if ((self?.unreadMsgCount ??
                                                                  0) >
                                                              0)
                                                            Expanded(
                                                              child: Container(
                                                                // padding: const EdgeInsets
                                                                //     .symmetric(
                                                                //     horizontal: 6,
                                                                //     vertical: 2),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color:
                                                                      pinkColor,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                height: 25,
                                                                width: 25,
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
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                        ],
                                                      ),
                                                    ),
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
                                RefreshIndicator(
                                  backgroundColor: pinkColor,
                                  color: whiteColor,
                                  onRefresh: () async {
                                    await controller
                                        .fetchOneToOneChats()
                                        .then((_) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                      controller.joinRoom(
                                          controller.filteredOneToOneRooms);
                                    });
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
                                                .compareTo(a
                                                    .latestMessage!.createdAt!);
                                          } else {
                                            return 0;
                                          }
                                        });

                                        List<SearchUserModel> combinedUserList =
                                            [];

                                        if (_oneToOneSearchController
                                            .text.isNotEmpty) {
                                          // Find matching users in filteredOneToOneRooms
                                          final filteredRoomsWithMatch =
                                              controller.filteredOneToOneRooms
                                                  .where((room) {
                                            final otherParticipant = room
                                                .participants
                                                ?.firstWhere((p) =>
                                                    p.userId != currentUserId);
                                            return otherParticipant?.name
                                                    ?.toLowerCase()
                                                    .contains(
                                                        _oneToOneSearchController
                                                            .text
                                                            .toLowerCase()) ??
                                                false;
                                          }).toList();

                                          // Filter searchedAdminUser by search term
                                          final searchedUsers = controller
                                              .searchedAdminUser
                                              .where((user) {
                                            return user.fullName
                                                    ?.toLowerCase()
                                                    .contains(
                                                        _oneToOneSearchController
                                                            .text
                                                            .toLowerCase()) ??
                                                false;
                                          }).toList();

                                          // Exclude already matched users from searchedAdminUser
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
                                                userRole:
                                                    otherParticipant?.userRole,
                                              );
                                            }),
                                            ...filteredSearchedUsers
                                          ];
                                        } else {
                                          return Expanded(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: controller
                                                  .filteredOneToOneRooms.length,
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
                                                      Routes
                                                          .adminClientChatScreen,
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
                                                          BorderRadius.circular(
                                                              5),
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
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                constraints:
                                                                    const BoxConstraints(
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
                                                                          FontWeight
                                                                              .bold,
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
                                            itemCount: combinedUserList.length,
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
                                                    Routes
                                                        .adminClientChatScreen,
                                                    arguments: {
                                                      'chatId': chatId,
                                                      'chatName': user.fullName,
                                                      'profileImage':
                                                          user.profileImage,
                                                      'userRole': user.userRole,
                                                    },
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                                  margin: const EdgeInsets.only(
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
                                                              text: CustomWidgets
                                                                          .getDisplayEmail(
                                                                              user.email)
                                                                      .isEmpty
                                                                  ? "N/A"
                                                                  : user.email!,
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
                                )
                              ]))
              ]),
            ))
          ],
        ),
      ),
    );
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
                                          itemCount: groupDetail.participants
                                                  ?.where(
                                                      (p) => p.userRole == role)
                                                  .length ??
                                              0,
                                          shrinkWrap: true,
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
                                                  radius: isTab() ? 30 : 20,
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

  void showEditDetailDialog(String id) {
    if (controller.groupEventDetail.isEmpty) {
      log('No group event details available.');
      return;
    }
    TextEditingController memberSearchController = TextEditingController();
    List<Participant> filteredParticipants = [];
    bool showDropdown = false;
    bool isSearching = false;
    final NewChatController newChatController = Get.put(NewChatController());

    final groupDetail = controller.groupEventDetail.first;
    final roles =
        groupDetail.participants?.map((p) => p.userRole).toSet().toList() ?? [];
    String? selectedRole;
    TextEditingController groupNameController = TextEditingController(
        text: groupDetail.eventName ?? groupDetail.groupName);

    final isCustomGroup = groupDetail.groupName == null;
    showDialog(
      context: Get.context!,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          memberSearchController.addListener(() {
            if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();
            debounceTimer = Timer(const Duration(milliseconds: 300), () {
              String searchTerm = memberSearchController.text.trim();

              setState(() {
                filteredParticipants = [];
                showDropdown = false;
                isSearching = searchTerm.isNotEmpty;
              });

              if (searchTerm.isNotEmpty) {
                newChatController.fetchParticipants(searchTerm).then((_) {
                  setState(() {
                    filteredParticipants = newChatController.participants
                        .where((participant) => participant.name!
                            .toLowerCase()
                            .contains(searchTerm.toLowerCase()))
                        .toList();
                    showDropdown = filteredParticipants.isNotEmpty;
                    isSearching = false;
                  });
                });
              } else {
                setState(() {
                  filteredParticipants = [];
                  showDropdown = false;
                  isSearching = false;
                });
              }
            });
          });

          return Dialog(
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
              child: SingleChildScrollView(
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

                        isCustomGroup
                            ? Container(
                                padding: const EdgeInsets.all(8),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.white, width: 1),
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
                              )
                            : CustomTextField(
                                underLine: false,
                                maxLines: 1,
                                controller: groupNameController,
                                borderColor: pinkColor,
                                prefixIcon: 'assets/images/ic_adminuser.png',
                              ),
                        SizedBox(
                          height: 2.h,
                        ),

                        CustomTextField(
                          underLine: false,
                          maxLines: 1,
                          hintText: "Add new member",
                          controller: memberSearchController,
                          borderColor: pinkColor,
                          prefixIcon: "assets/images/ic_search.png",
                        ),
                        const SizedBox(height: 16),
                        if (showDropdown && filteredParticipants.isNotEmpty)
                          Container(
                            height: 25.h,
                            width: 95.w,
                            decoration: BoxDecoration(
                              color: blackColor.withOpacity(0.6),
                              border: Border.all(color: pinkColor, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListView.builder(
                              itemCount: filteredParticipants.length,
                              itemBuilder: (context, index) {
                                Participant participant =
                                    filteredParticipants[index];
                                bool isSelected = newChatController
                                    .isParticipantSelected(participant.userId!);

                                return buildParticipantTile(
                                  filteredParticipants[index],
                                  index,
                                  isSelected,
                                  () {
                                    setState(() {
                                      newChatController
                                          .toggleParticipantSelection(
                                              participant.userId!);
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        if (isSearching)
                          Container(
                            height: 5.h,
                            width: 95.h,
                            decoration: BoxDecoration(
                                color: blackColor.withOpacity(0.6),
                                border: Border.all(color: pinkColor, width: 2),
                                borderRadius: BorderRadius.circular(12)),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: pinkColor,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Roles List
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.48,
                          child: ListView.builder(
                            itemCount: roles.length,
                            physics: const NeverScrollableScrollPhysics(),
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
                                    border: Border.all(
                                        color: Colors.white, width: 1),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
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
                                                ? Icons
                                                    .keyboard_arrow_up_rounded
                                                : Icons
                                                    .keyboard_arrow_down_rounded,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                                      if (isSelected)
                                        Container(
                                          constraints: const BoxConstraints(
                                              maxHeight: 200),
                                          child: ListView.builder(
                                            shrinkWrap: true,
                                            // physics:
                                            //     const NeverScrollableScrollPhysics(),
                                            itemCount: groupDetail.participants
                                                    ?.where((p) =>
                                                        p.userRole == role)
                                                    .length ??
                                                0,
                                            itemBuilder: (BuildContext context,
                                                int index) {
                                              final filteredParticipants =
                                                  groupDetail.participants!
                                                      .where((p) =>
                                                          p.userRole == role)
                                                      .toList();
                                              final participant =
                                                  filteredParticipants[index];

                                              return Container(
                                                margin: const EdgeInsets.all(8),
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: Colors.white,
                                                      width: 1),
                                                ),
                                                child: ListTile(
                                                  minVerticalPadding: 0,
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  leading: CircleAvatar(
                                                    radius: isTab() ? 30 : 20,
                                                    backgroundImage: participant
                                                                .profileImage !=
                                                            null
                                                        ? NetworkImage(
                                                            participant
                                                                .profileImage!)
                                                        : const AssetImage(
                                                                'assets/images/ic_user_placeholder.png')
                                                            as ImageProvider,
                                                  ),
                                                  title: CustomText(
                                                    text: participant.name ??
                                                        'Unknown',
                                                    textColor: Colors.white,
                                                    textSize: 12,
                                                  ),
                                                  trailing: InkWell(
                                                    onTap: () {
                                                      Map<String, dynamic>
                                                          jsonData = {
                                                        "removeParticipants": [
                                                          {
                                                            "userId":
                                                                participant
                                                                    .userId
                                                          }
                                                        ]
                                                      };
                                                      showDeletePositionDialog(
                                                          jsonData,
                                                          id,
                                                          index,
                                                          setState);
                                                    },
                                                    child: Image(
                                                      image: const AssetImage(
                                                          "assets/images/ic_delete_admin.png"),
                                                      height: 3.5.h,
                                                    ),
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
                    Row(
                      children: [
                        Expanded(
                          child: CustomStrokeBtn(
                            isElevation: 2.0,
                            onTap: () {
                              Get.back();
                            },
                            title: "Close",
                          ),
                        ),
                        const SizedBox(
                            width:
                                8), // Add some space between the buttons if needed
                        Expanded(
                          child: CustomButton(
                            onTap: () async {
                              bool isGroupNameChanged =
                                  groupNameController.text !=
                                      groupDetail.groupName;

                              if (memberSearchController.text.isEmpty &&
                                  !isCustomGroup &&
                                  !isGroupNameChanged) {
                                CustomWidgets.errorSnackBar(
                                    content: "Please Select An Event");
                              } else {
                                List<Participant> selectedParticipants =
                                    newChatController.addedParticipants;

                                // Prepare the JSON data
                                Map<String, dynamic> eventData = {
                                  "addParticipants":
                                      selectedParticipants.map((participant) {
                                    return {
                                      "userId": participant.userId,
                                      "name": participant.name,
                                      "email": participant.email,
                                      "userRole": participant.userRole,
                                      "profileImage": participant.profileImage,
                                    };
                                  }).toList(),
                                };
                                if (!isCustomGroup) {
                                  eventData["groupName"] =
                                      groupNameController.text;
                                }
                                controller.appGroupParticipate(eventData, id);
                                Get.back();
                              }
                            },
                            color: pinkColor,
                            title: "Save",
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  void showDeletePositionDialog(Map<String, dynamic> jsonData, String id,
      int index, void Function(void Function()) setState) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to remove this user?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            // controller.appGroupParticipate(eventData, id);
                            Get.back();
                            CustomWidgets.showLoader();
                            await DioClient()
                                .put("${ApiUrls.updateChatRoom}?chatId=$id",
                                    jsonData)
                                .then((value) async {
                              Get.back();
                              if (value != null) {
                                var response =
                                    SingleResponse<GroupChatRoomModel>.fromJson(
                                  value.data,
                                  (json) => GroupChatRoomModel.fromJson(json),
                                );
                                if (response.success ?? false) {
                                  CustomWidgets.successSnackBar(
                                      content: response.message.toString());
                                  setState(() {
                                    // Remove the participant from the group detail
                                    controller
                                        .groupEventDetail.first.participants
                                        ?.removeAt(index);
                                  });
                                  controller.groupEventDetail.refresh();
                                }
                              }
                            });
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
