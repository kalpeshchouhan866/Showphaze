import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/clients/socket_client.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/admin_model/group_post_model.dart';
import 'package:showphaze/network/model/admin_model/one_to_one.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class MessageService {
  final DioClient _dio = DioClient();
  static bool _hasEmittedOneToOneSocket = false;
  static bool _hasEmittedGroupChatSocket = false;

  Future<List<OneToOneChat>> fetchOneToOneChats({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = ApiUrls.getOneToOneChatRooms;
    debugPrint('[MessageService] GET (one-to-one rooms) => ' + url);

    List<OneToOneChat> chatRooms = [];
    try {
      // Make the API call using Dio
      final response = await _dio.get(url);

      // Hide loader
      // Get.back();
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.hideLoader();
      });

      // Check response
      if (response != null && response.statusCode == 200) {
        var responseData = response.data['data'];

        if (responseData != null) {
          // Map response data to GroupChatRoomModel instances
          chatRooms = List<OneToOneChat>.from(
            responseData.map((chatRoom) => OneToOneChat.fromJson(chatRoom)),
          );
          debugPrint('[MessageService] Fetched one-to-one rooms: ' +
              chatRooms.length.toString() +
              ' from ' +
              url);

          // Emit socket only once and only when search is empty (initial load)
          if (!_hasEmittedOneToOneSocket && search.isEmpty) {
            _emitNewMessageSocket(chatRooms);
            _hasEmittedOneToOneSocket = true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: 'No One To One rooms found');
        }
      } else {
        CustomWidgets.errorSnackBar(content: 'Failed to One to One chat rooms');
      }
    } catch (e) {
      // Handle error
      CustomWidgets.errorSnackBar(
          content: 'Error fetching One to One rooms: $e');
      rethrow;
    }

    return chatRooms;

    // Append search query if not empty
  }

  void _emitNewMessageSocket(List<OneToOneChat> chatRooms) {
    try {
      final socket = SocketClient.instance.socket;
      if (socket != null && socket.connected) {
        // Create payload with array of IDs
        List<Map<String, String>> payload = chatRooms
            .where((chat) => chat.id != null)
            .map((chat) => {"id": chat.id!})
            .toList();

        debugPrint(
            '[MessageService] Emitting new_message socket with $payload chat room IDs');
        socket.emit('message_delivered', payload);
      } else {
        debugPrint(
            '[MessageService] Socket not connected, skipping new_message emission');
      }
    } catch (e) {
      debugPrint('[MessageService] Error emitting new_message socket: $e');
    }
  }

  void _emitNewGroupMessageSocket(List<GroupChatRoomModel> chatRooms) {
    try {
      final socket = SocketClient.instance.socket;
      if (socket != null && socket.connected) {
        // Create payload with array of IDs
        List<Map<String, String>> payload = chatRooms
            .where((chat) => chat.id != null)
            .map((chat) => {"id": chat.id!})
            .toList();

        debugPrint(
            '[MessageService] Emitting new_group_message socket with $payload chat room IDs');
        socket.emit('group_message_delivered', payload);
      } else {
        debugPrint(
            '[MessageService] Socket not connected, skipping new_group_message emission');
      }
    } catch (e) {
      debugPrint(
          '[MessageService] Error emitting new_group_message socket: $e');
    }
  }

  Future<List<GroupChatRoomModel>> fetchChatRooms({String search = ''}) async {
    // Show loader
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    String url = ApiUrls.getGroupChatRooms;

    // Append search query if not empty
    if (search.isNotEmpty) {
      url = '$url?name=$search';
    }
    debugPrint('[MessageService] GET (group chat rooms) => ' + url);

    List<GroupChatRoomModel> chatRooms = [];

    try {
      // Make the API call using Dioa
      final response = await _dio.get(url);
      // Get.back();

      if (response != null && response.statusCode == 200) {
        var responseData = response.data['data'];

        if (responseData != null) {
          // Map response data to GroupChatRoomModel instances
          chatRooms = List<GroupChatRoomModel>.from(
            responseData
                .map((chatRoom) => GroupChatRoomModel.fromJson(chatRoom)),
          );
          debugPrint('[MessageService] Fetched group chat rooms: ' +
              chatRooms.length.toString() +
              ' from ' +
              url);

          // Emit socket only once and only when search is empty (initial load)
          if (!_hasEmittedGroupChatSocket && search.isEmpty) {
            _emitNewGroupMessageSocket(chatRooms);
            _hasEmittedGroupChatSocket = true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: 'No chat rooms found');
        }
      } else {
        // CustomWidgets.errorSnackBar(content: 'Failed to load chat rooms');
      }
    } catch (e) {
      // Handle error
      CustomWidgets.errorSnackBar(content: 'Error fetching chat rooms: $e');
      rethrow;
    }

    return chatRooms; // Return the list of chat room models
  }

  Future<List<GroupMessages>> fetchGroupMessages(String chatId) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    String url = '${ApiUrls.getGroupMessages}?chatId=$chatId';
    debugPrint('[MessageService] GET (group messages) => ' + url);
    List<GroupMessages> messages = [];

    try {
      final response = await _dio.get(url);
      if (response?.statusCode == 200) {
        List data = response?.data['data'];

        List<GroupMessages> mainMessages = [];
        Map<String, List<GroupMessages>> replyMap = {};

        for (var item in data) {
          if (item['parentId'] == null) {
            // This is a main message
            mainMessages.add(GroupMessages.fromJson(item));
          } else {
            // This is a reply
            GroupMessages reply = GroupMessages.fromJson(item);
            String parentId = item['parentId'];

            if (!replyMap.containsKey(parentId)) {
              replyMap[parentId] = [];
            }
            replyMap[parentId]?.add(reply);
          }
        }

        // Add replies to the corresponding main message
        for (var message in mainMessages) {
          if (replyMap.containsKey(message.id)) {
            message.replies = replyMap[message.id]!;
          }
        }

        messages = mainMessages;
        debugPrint('[MessageService] Loader stop. Group messages fetched: ' +
            messages.length.toString() +
            ' from ' +
            url);
      }
    } catch (e) {
      // CustomWidgets.errorSnackBar(content: "Failed to load messages $e");
      rethrow;
    } finally {
      debugPrint('[MessageService] hideLoader() called for ' + url);
      CustomWidgets.hideLoader();
    }

    return messages;
  }

  Future<List<OneToOneMessage>> fetchOneToOneMessages(
      {required String chatId}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    String url = '${ApiUrls.getOneToOneMessages}?chatId=$chatId';
    debugPrint('[MessageService] GET (one-to-one messages) => ' + url);

    List<OneToOneMessage> messages = [];

    try {
      // Send GET request to the API
      final response = await _dio.get(url);

      // Close the loader

      // Check if the response is successful (status code 200)
      if (response!.statusCode == 200) {
        // Parse the response body to JSON
        final data = response.data['data'] as List;

        // Map each JSON object to OneToOneMessage model and add it to the list
        messages = data
            .map((messageJson) => OneToOneMessage.fromJson(messageJson))
            .toList();
        debugPrint(
            '[MessageService] Loader stop. One-to-one messages fetched: ' +
                messages.length.toString() +
                ' from ' +
                url);
      } else {
        // If the status code is not 200, show error snackbar
        CustomWidgets.errorSnackBar(
            content:
                "Failed to fetch messages. Status: ${response.statusCode}");
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Can't get Messages: $e");
    } finally {
      debugPrint('[MessageService] hideLoader() called for ' + url);
      CustomWidgets.hideLoader();
    }

    // Return the list of messages
    return messages;
  }

  Future<void> sendQuickReply({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    try {
      final payload = {
        "chatId": chatId,
        "senderId": senderId,
        "receiverId": receiverId,
        "content": content,
      };
      await _dio.put(ApiUrls.sendQuickReply, payload);
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to send quick reply: $e");
    }
  }
}
