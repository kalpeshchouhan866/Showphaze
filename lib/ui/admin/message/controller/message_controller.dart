import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get.dart' as Get;
import 'package:showphaze/clients/socket_client.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/admin_model/group_event_detail_model.dart';
import 'package:showphaze/network/model/admin_model/group_post_model.dart';
import 'package:showphaze/network/model/admin_model/one_to_one.dart';
import 'package:showphaze/network/model/admin_model/search_user_model.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/message/service/message_service.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class MessageController extends GetxController {
  MessageController() {
    setUpMessageListener();
    setUpEditMessageListener();
    setUpGroupMessageListener();
    setUpGroupEditMessageListener();
    setUpdateGroupStatusListener();
    removedFromGroupChatListener();
    addParticipantsListener();
    groupNameEditListener();
  }
  final _socketClient = SocketClient.instance.socket!;
  var chatRooms = <GroupChatRoomModel>[].obs;
  var filteredChatRooms = <GroupChatRoomModel>[].obs;
  // var clientChatRooms = <GroupChatRoomModel>[].obs;
  final selectedGroupChat = <GroupChatRoomModel>[].obs;

  final oneToOneRooms = <OneToOneChat>[].obs;
  final filteredOneToOneRooms = <OneToOneChat>[].obs;
  final selectedOneToOneChat = <OneToOneChat>[].obs;
  final searchedUser = <SearchUserModel>[].obs;
  final searchedAdminUser = <SearchUserModel>[].obs;
  final oneToOneUserId = ''.obs;

  final groupEventDetail = <GroupEventDetailModel>[].obs;

  var messages = <GroupMessages>[].obs;
  var oneToOneMessages = <OneToOneMessage>[].obs;
  final MessageService _messageService = MessageService();
  String userId = Get.Get.find<Storage>().restoreUserData().id!;
  var unreadMessageCount = 0.obs;
  // var chatStatus = ''.obs;
  var currentUserId = Get.Get.find<Storage>().restoreUserData().id!;

  void setup(String userId) {
    _socketClient.emitWithAck('setup', {
      '_id': userId,
    }, ack: (data) {
      if (data['status'] != 'ok') {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void setUpMessageListener() {
    _socketClient.on('new_message', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        var messageData = data['data'];
        OneToOneMessage message = OneToOneMessage.fromJson(messageData);
        oneToOneMessages.add(message);
        int chatIndex = filteredOneToOneRooms
            .indexWhere((chat) => chat.id == message.chatId);
        if (chatIndex != -1) {
          filteredOneToOneRooms[chatIndex].latestMessage = message;
          var currentUserParticipant = filteredOneToOneRooms[chatIndex]
              .participants!
              .firstWhere((participant) => participant.userId == currentUserId);
          bool isUserSelected = oneToOneUserId.isNotEmpty;
          bool isSameChat =
              isUserSelected && oneToOneUserId.value == message.chatId;
          if (!isUserSelected || !isSameChat) {
            currentUserParticipant.unreadMsgCount =
                (currentUserParticipant.unreadMsgCount ?? 0) + 1;
          }
        }
        filteredOneToOneRooms.refresh();
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void setUpEditMessageListener() {
    _socketClient.on('edit_message', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        var messageData = data['data'];
        OneToOneMessage newMessage = OneToOneMessage.fromJson(messageData);
        final index =
            oneToOneMessages.indexWhere((m) => m.id == messageData['_id']);
        if (index != -1) {
          oneToOneMessages[index] = newMessage;
        } else {}
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void removedFromGroupChatListener() {
    _socketClient.on('removed_from_group_chat', (data) {
      if (data != null && data is List && data.length > 1) {
        String roomId = data[1]['_id'];

        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == roomId);
        if (chatIndex != -1) {
          filteredChatRooms[chatIndex] = data[1];
          filteredChatRooms.refresh();
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void addParticipantsListener() {
    _socketClient.on('new_group_chat', (data) {
      if (data != null) {
        GroupChatRoomModel chat = GroupChatRoomModel.fromJson(data);
        joinGroupChat([chat]);
        filteredChatRooms.add(chat);
        filteredChatRooms.refresh();
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void groupNameEditListener() {
    _socketClient.on('edit_group_chat', (data) {
      if (data != null && data is List && data.length > 1) {
        String roomId = data[1]['_id'];
        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == roomId);
        if (chatIndex != -1) {
          filteredChatRooms[chatIndex].eventName =
              data[1]['groupName'] ?? data[1]['eventName'] ?? "Unknown Event";

          filteredChatRooms.refresh();
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void setUpdateGroupStatusListener() {
    _socketClient.on('update_chat_status', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        var messageData = data['data'];
        String roomId = messageData['_id'];
        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == roomId);
        if (chatIndex != -1) {
          filteredChatRooms[chatIndex].chatStatus = messageData['chatStatus'];
          if (selectedGroupChat.isNotEmpty) {
            selectedGroupChat.first.chatStatus = messageData['chatStatus'];
            selectedGroupChat.refresh();
          }
          filteredChatRooms.refresh();
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void markRead({required String roomId}) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('update_msg_status', {
      'roomId': roomId,
      'token': token,
    }, ack: (data) {
      if (data['status'] != 'ok') {}
    });
  }

  void markGroupMessageRead({required String roomId}) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('update_group_msg_status', {
      'roomId': roomId,
      'token': token,
    }, ack: (data) {
      if (data['status'] != 'ok') {}
    });
  }

  void updateChatStatus({required String roomId, required String chatStatus}) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('update_chat_status', {
      'roomId': roomId,
      'senderToken': token,
      'chatStatus': chatStatus
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data']['data'];
        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == roomId);
        if (chatIndex != -1) {
          filteredChatRooms[chatIndex].chatStatus =
              messageData['chatStatus']; // Update status
          filteredChatRooms.refresh(); // Refresh to update the UI
        }
        // this.chatStatus.value = messageData['chatStatus'];
      }
    });
  }

  void joinRoom(List chatId) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    try {
      List<String> chatRoomIds = chatId
          .map((e) => e.id)
          .where((id) => id != null)
          .cast<String>()
          .toList();
      _socketClient.emitWithAck(
          'join_chat', {'roomIds': chatRoomIds, 'token': token},
          ack: (data) {});
    } catch (e) {
      //CustomWidgets.errorSnackBar(content: "Something went wrong.");
    }
  }
  // void joinNewRoom(String id) {
  //   try {
  //     List<String> chatRoomIds = [id];
  //     _socketClient.emitWithAck('join_chat', {
  //       'roomIds': chatRoomIds,
  //       'token': token
  //     }, ack: (data) {
  //       print("joins $data");
  //       if(data['status'] != 'ok'){
  //         CustomWidgets.errorSnackBar(content: "Something went wrong. 9");
  //       }
  //     });
  //   } catch (e) {
  //     print("Cant join Room");
  //   }
  // }

  void editMessage({
    required String roomId,
    required String messageId,
    required String senderToken,
    required Map<String, dynamic> messagePayload,
  }) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('edit_message', {
      'roomId': roomId,
      'messageId': messageId,
      ...messagePayload,
      'senderToken': token,
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data'];
        OneToOneMessage newMessage = OneToOneMessage.fromJson(messageData);
        final index = oneToOneMessages.indexWhere((m) => m.id == messageId);
        if (index != -1) {
          // If the message exists, update it
          oneToOneMessages[index] = newMessage;
        } else {}
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  // Sending a new message in 1-to-1 chat
  void sendMessage({
    required String userToken,
    required String chatId,
    required Map<String, dynamic> messagePayload,
  }) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('new_message', {
      ...messagePayload,
      'senderToken': token,
      'roomId': chatId,
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data']['data'];
        OneToOneMessage message = OneToOneMessage.fromJson(messageData);
        oneToOneMessages.add(message);
        int chatIndex = filteredOneToOneRooms
            .indexWhere((chat) => chat.id == message.chatId);

        if (chatIndex != -1) {
          // Update latestMessage in the chat room
          filteredOneToOneRooms[chatIndex].latestMessage = message;
          filteredOneToOneRooms.refresh();
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: "Something went wrong message not sent.");
      }
    });
  }

  // Group chat
  void joinGroupChat(List chatId) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    List<String> chatRoomIds = chatId
        .map((e) => e.id)
        .where((id) => id != null)
        .cast<String>()
        .toList();

    // List<String> chatRoomIds = [chatId];
    _socketClient.emitWithAck(
        'join_group_chat', {'roomIds': chatRoomIds, 'token': token},
        ack: (data) {
      if (data['status'] != 'ok') {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void setUpGroupMessageListener() {
    _socketClient.on('new_group_message', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        var messageData = data['data'];
        GroupMessages message = GroupMessages.fromJson(messageData);

        // Handle replies to a parent message
        if (message.parentId != null) {
          int parentIndex =
              messages.indexWhere((msg) => msg.id == message.parentId);

          if (parentIndex != -1) {
            messages[parentIndex].replies ??= [];
            messages[parentIndex].replies!.add(message);
            messages[parentIndex] = messages[parentIndex];
            messages.refresh();
          }
        } else {
          messages.add(message);
          messages.refresh();
        }
        selectedGroupChat.refresh();

        // Find the chat room where the message belongs
        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == message.chatId);
        if (chatIndex != -1) {
          var currentUserParticipant =
              filteredChatRooms[chatIndex].participants!.firstWhere(
                    (participant) => participant.userId == currentUserId,
                    orElse: () => Participant(),
                  );

          // Check the selected group and message IDs
          bool isGroupSelected = selectedGroupChat.isNotEmpty;
          bool isSameGroup =
              isGroupSelected && selectedGroupChat.first.id == message.chatId;

          if (currentUserParticipant.unreadMsgCount != null) {
            // Increment unread count only if group is not selected or IDs don't match
            if (!isGroupSelected || !isSameGroup) {
              currentUserParticipant.unreadMsgCount =
                  (currentUserParticipant.unreadMsgCount ?? 0) + 1;
            }
            DateTime dateTime = DateTime.parse(message.timestamp!);
            filteredChatRooms[chatIndex].lastActivityAt = dateTime;
            filteredChatRooms.refresh();
          }
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void setUpGroupEditMessageListener() {
    _socketClient.on('edit_group_message', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        var messageData = data['data'];
        OneToOneMessage newMessage = OneToOneMessage.fromJson(messageData);
        final index =
            oneToOneMessages.indexWhere((m) => m.id == messageData['_id']);
        if (index != -1) {
          // If the message exists, update it
          oneToOneMessages[index] = newMessage;
        } else {}
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  void sendNewGroupMessage({
    required String chatId,
    required Map<String, dynamic> messagePayload,
  }) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('new_group_message', {
      ...messagePayload,
      'senderToken': token,
      'roomId': chatId,
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        if (messages.isEmpty) {
          fetchMessages(chatId);
        }
        var messageData = data['data']['data'];
        GroupMessages message = GroupMessages.fromJson(messageData);
        messages.add(message);
        int chatIndex =
            filteredChatRooms.indexWhere((chat) => chat.id == message.chatId);
        if (chatIndex != -1) {
          DateTime dateTime = DateTime.parse(message.timestamp!);
          filteredChatRooms[chatIndex].lastActivityAt = dateTime;
          filteredChatRooms.refresh();
        }

        selectedGroupChat.refresh();
      } else {
        CustomWidgets.errorSnackBar(
            content:
                "Something went wrong message not send please try again later.");
      }
    });
  }

  void sendReplyNewGroupMessage({
    required String chatId,
    required String parentId,
    String? postId,
    required Map<String, dynamic> messagePayload,
  }) {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient.emitWithAck('new_group_message', {
      ...messagePayload,
      'senderToken': token,
      'roomId': chatId,
      'parentId': parentId,
      'postId': postId,
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data']['data'];
        GroupMessages message = GroupMessages.fromJson(messageData);

        int parentIndex = messages.indexWhere((msg) => msg.id == parentId);
        if (parentIndex != -1) {
          messages[parentIndex].replies?.add(message);

          messages[parentIndex] = messages[parentIndex];
          messages.refresh();
          int chatIndex =
              filteredChatRooms.indexWhere((chat) => chat.id == message.chatId);
          if (chatIndex != -1) {
            DateTime dateTime = DateTime.parse(message.timestamp!);
            filteredChatRooms[chatIndex].lastActivityAt = dateTime;
            filteredChatRooms.refresh();
          }
        }
        selectedGroupChat.refresh();
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  bool isGroupAlreadyCreated(String id) {
    return chatRooms.any((room) => room.eventId == id);
  }

  // void selectChat(OneToOneChat chat) {
  //   selectedOneToOneChat.clear();
  //   selectedOneToOneChat.add(chat);
  // }

  void selectGroupChat(GroupChatRoomModel chat) {
    selectedGroupChat.clear();
    selectedGroupChat.add(chat);
  }

  Future<void> fetchOneToOneChats({String search = ''}) async {
    List<OneToOneChat> fetchedOneToOneChats =
        await _messageService.fetchOneToOneChats(search: search);
    oneToOneRooms.value = fetchedOneToOneChats;

    filteredOneToOneRooms.value = fetchedOneToOneChats;
  }

  Future<void> searchAllAdminSideUser({required String search}) async {
    CustomWidgets.showLoader();
    String url = "${ApiUrls.getAllUsersAdminSide}?search=$search";
    await DioClient().get(url).then((value) async {
      Get.Get.back();
      if (value != null && value.statusCode == 200) {
        List<SearchUserModel> users = (value.data as List)
            .map((user) => SearchUserModel.fromJson(user))
            .toList();
        searchedAdminUser.clear();
        searchedAdminUser.value = users;
      } else {
        CustomWidgets.errorSnackBar(content: "No user found");
      }
    });
  }

  Future<void> searchAllClientSideUser({required String search}) async {
    CustomWidgets.showLoader();
    String url = "${ApiUrls.getAllUsersClientSide}?search=$search";
    await DioClient().get(url).then((value) async {
      Get.Get.back();
      if (value != null && value.statusCode == 200) {
        List<SearchUserModel> users = (value.data as List)
            .map((user) => SearchUserModel.fromJson(user))
            .toList();
        searchedUser.clear();
        searchedUser.value = users;
      } else {
        CustomWidgets.errorSnackBar(content: "No user found");
      }
    });
  }

  Future<void> fetchMessages(String chatId) async {
    List<GroupMessages> fetchedMessages =
        await _messageService.fetchGroupMessages(chatId);
    messages.value = fetchedMessages;
  }

  Future<void> fetchOneToOneMessages({required String chatId}) async {
    List<OneToOneMessage> fetchedMessages =
        await _messageService.fetchOneToOneMessages(chatId: chatId);
    oneToOneMessages.value = fetchedMessages;
  }

  Future<void> fetchChatRooms({String search = ''}) async {
    try {
      final List<GroupChatRoomModel> fetchedChatRooms =
          await _messageService.fetchChatRooms(search: search);
      chatRooms.value = fetchedChatRooms.toList();
      filteredChatRooms.value = fetchedChatRooms;
    } catch (e) {}
  }

  Future<void> fetchGroupEventDetail(String id) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    await DioClient().get("${ApiUrls.getSingleChatRoom}?id=$id").then((value) {
      Get.Get.back();
      if (value != null) {
        var response = SingleResponse<GroupEventDetailModel>.fromJson(
            value.data, (json) => GroupEventDetailModel.fromJson(json));

        if (response.success ?? false) {
          groupEventDetail.clear();

          var eventDetail = response.data;
          if (eventDetail != null) {
            groupEventDetail.value = [eventDetail];
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  appGroupParticipate(Map<String, dynamic> jsonData, String chatId) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    await DioClient()
        .put("${ApiUrls.updateChatRoom}?chatId=$chatId", jsonData)
        .then((value) {
      Get.Get.back();
      if (value != null) {
        var response = SingleResponse<GroupChatRoomModel>.fromJson(
          value.data,
          (json) => GroupChatRoomModel.fromJson(json),
        );

        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
          int index = filteredChatRooms.indexWhere((room) => room.id == chatId);
          if (index != -1) {
            filteredChatRooms[index] = response.data!;
          } else {
            filteredChatRooms.add(response.data!);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> addOneToOneChats(Map<String, dynamic> jsonData) async {
    await DioClient().post(ApiUrls.addOneToOneChats, jsonData).then((value) {
      if (value != null) {
        var response = SingleResponse<OneToOneChat>.fromJson(
          value.data,
          (json) => OneToOneChat.fromJson(json),
        );

        if (response.success ?? false) {
          filteredOneToOneRooms.add(response.data!);
          fetchOneToOneMessages(chatId: response.data!.id!).then((_) {
            fetchOneToOneChats().then((_) {
              joinRoom([response.data!]);
            });
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> sendQuickReply({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    await _messageService.sendQuickReply(
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
    );
  }
}
