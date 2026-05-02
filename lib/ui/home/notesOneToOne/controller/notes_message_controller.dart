import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/clients/socket_client.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/admin_model/one_on_one_notes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import 'notes_controller.dart';

class NotesMessageController extends GetxController {
  late final io.Socket? _socketClient;
  var roomId = ''.obs;
  NotesMessageController() {
    // Initialize socket and stream
    String userId = Get.find<Storage>().restoreUserData().id ?? "";

    _socketClient = SocketClient.withUserId(userId).socket;

    _setupSocketListeners();
  }

  final ScrollController notesMessageController = ScrollController();
  final _notesController = Get.find<NotesController>();
  final _messageStreamController = StreamController<NotesMessages>.broadcast();
  Stream<NotesMessages> get messageStream => _messageStreamController.stream;
  StreamSubscription? _socketSubscription;

  // Setup socket connection and initial configuration
  // void setup(String userId) {
  //   _socketClient?.emitWithAck('new_chat_setup', {
  //     '_id': userId,
  //   }, ack: (data) {
  //     log("Setup status: $data");
  //     if (data['status'] != 'ok') {
  //       CustomWidgets.errorSnackBar(
  //           content: "Something went wrong during setup.");
  //     }
  //   });
  // }

  // Join notes room for real-time updates
  joinNotesRoom(List chatId, String eventId) {
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    try {
      // List<String> chatRoomIds = chatId
      //     .map((e) => e.id)
      //     .where((id) => id != null)
      //     .cast<String>()
      //     .toList();
      _socketClient?.emitWithAck('join_new_chat', {
        'roomIds': chatId,
        'token': token,
        'eventId': eventId
      }, ack: (data) async {
        // log("Join room response: $data");
        if (chatId[0].isEmpty) {
          roomId.value = data['data']['_id'];
          await joinNotesRoom([roomId.value], eventId);
          await updateChatStatus(roomId: roomId.value);
        }
        if (data['status'] != 'ok') {
          CustomWidgets.errorSnackBar(content: "Failed to join chat room.");
        }
      });
    } catch (e) {
      // CustomWidgets.errorSnackBar(content: "Something went wrong: $e");
    }
  }

  // Setup socket listeners for real-time events
  void _setupSocketListeners() {
    // Listen for new chat messages
    _socketClient?.on('new_chat_message', (data) {
      if (data != null && data['data'] != null) {
        var messageData = data['data'];
        try {
          NotesMessages message = NotesMessages.fromJson(messageData);
          // Sender updatedSender = Sender.fromJson(messageData['senderId']);
          // message = message.copyWith(sender: updatedSender);
          setListenerUpodateMessageStatus();
          if (message.content == null) {
            return;
          } else if (message.isResolved == true &&
              _notesController.showResolved.value == false) {
            return;
          } else if (message.isResolved == false &&
              _notesController.showResolved.value == false) {
            _messageStreamController.add(message);
            _updateNotesController(message);
          } else if (message.isResolved == true &&
              _notesController.showResolved.value == true) {
            _messageStreamController.add(message);
            _updateNotesController(message);
          }
          // updateChatStatus(roomId: roomId)
          // _notesController.getOneOnOneRooms(eventId: eventId);
        } catch (e) {
          log("Error parsing new message: $e");
          CustomWidgets.errorSnackBar(content: "Error processing new message.");
        }
      }
    });

    // Listen for chat status updates
    // _socketClient?.on('update_chat_msg_status', (data) {
    //   if (data != null && data['data'] != null) {
    //     var messageData = data['data'];
    //     try {
    //       NotesMessages message = NotesMessages.fromJson(messageData);
    //       _messageStreamController.add(message);
    //       _updateNotesController(message);
    //     } catch (e) {
    //       log("Error parsing status update: $e");
    //       CustomWidgets.errorSnackBar(
    //           content: "Error processing status update.");
    //     }
    //   }
    // });

    // Listen for note notifications
    _socketClient?.on('trigger_note_notification', (data) {
      if (data != null && data is List) {
        log("Trigger note notification data: $data");

        final String userId = Get.find<Storage>().restoreUserData().id ?? "";

        final dataList = data as List<dynamic>? ?? [];
        final result = dataList.map((e) => Notes.fromJson(e)).toList();
        final Notes userNote = result
            .firstWhere((note) => note.userId == userId, orElse: () => Notes());

        final int noteIndex = _notesController.notesList
            .indexWhere((note) => note.eventId == userNote.eventId);

        if (noteIndex != -1) {
          // Update existing note
          final Notes updatedNote = Notes(
            userId: userNote.userId,
            chatId: userNote.chatId,
            eventId: userNote.eventId,
            eventName: userNote.eventName,
            positionIds: userNote.positionIds,
            unreadMsgCount: userNote.unreadMsgCount,
            newAssigneeNoteCount: userNote.newAssigneeNoteCount,
            lastActivityAt: userNote.lastActivityAt,
          );
          _notesController.notesList[noteIndex] = updatedNote;
        } else {
          // Add new note if it has a valid eventId (optional check)
          if (userNote.eventId != null &&
              (userNote.eventId?.isNotEmpty ?? false)) {
            _notesController.notesList.add(userNote);
          }
        }

        _notesController.updateUnreadNotesCount();
        _notesController.updateNewAssigneetNotesCount();
        _notesController.getUnreadNotesCount();
        _notesController.getNewAssigneeNotesCount();
        _notesController.getUnreadNotesCountByEventId(userNote.eventId ?? "");
        _notesController.getAssigneeNotesCountByEventId(userNote.eventId ?? "");
      }
    });

    // Handle socket connection errors
    // _socketClient?.on('connect_error', (error) {
    //   log("Socket connection error: $error");
    //   CustomWidgets.errorSnackBar(content: "Socket connection failed: $error");
    // });

    // // Handle socket disconnection
    // _socketClient?.on('disconnect', (_) {
    //   log("Socket disconnected");
    //   CustomWidgets.errorSnackBar(
    //       content: "Socket disconnected. Attempting to reconnect...");
    // });
  }

  void setListenerUpodateMessageStatus() {
    _socketClient?.on('update_chat_msg_status', (data) {
      if (data['status'] == 200 && data['data'] != null) {
        try {
          var messageData =
              (data['data'] as List).first as Map<String, dynamic>;
          log("Update chat status response");
          // NotesMessages message = NotesMessages.fromJson(messageData);
          // Sender updatedSender = Sender.fromJson(messageData['senderId']);
          // message = message.copyWith(sender: updatedSender);
          // if (message.isResolved == true &&
          //     _notesController.showResolved.value == false) {
          //   return;
          // } else if (message.isResolved == false &&
          //     _notesController.showResolved.value == false) {
          //   _messageStreamController.add(message);
          //   _updateNotesController(message);
          // } else if (message.isResolved == true &&
          //     _notesController.showResolved.value == true) {
          //   _messageStreamController.add(message);
          //   _updateNotesController(message);
          // }

          // _messageStreamController.add(message);
          // _updateNotesController(message);
        } catch (e) {
          CustomWidgets.errorSnackBar(
              content: "Error processing status update.");
          log("Error parsing status update: $e");
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    });
  }

  // Update NotesController with new message
  void _updateNotesController(NotesMessages message) {
    // Check if a message with the same ID already exists
    int chatIndex = _notesController.oneToOneRoomMessages
        .indexWhere((chat) => chat.id == message.id);
    if (chatIndex == -1) {
      // Message doesn't exist, add it
      _notesController.oneToOneRoomMessages.add(message);
      log("Added new message: ID=${message.id}, Content=${message.content}");
    } else {
      // Message exists, update it
      // _notesController.oneToOneRoomMessages[chatIndex] = message;
      log("Updated message: ID=${message.id}, Content=${message.content}");
    }
    _notesController.oneToOneRoomMessages.refresh();
    log("Current list: ${_notesController.oneToOneRoomMessages.map((m) => 'ID=${m.id}, Content=${m.content}').toList()}");
  }

  // Sending a new message in 1-to-1 chat
  void sendMessage({
    required String userToken,
    required String chatId,
    required String eventId,
    required String content,
    required List<Map<String, String>> assignees,
    required bool isVisibleToClient,
    // required bool isParentNote,
    required bool emailSentToAssignee,
  }) {
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient?.emitWithAck('new_chat_message', {
      'senderToken': token,
      'roomId': chatId.isEmpty ? roomId.value : chatId,
      'eventId': eventId,
      "content": content,
      "assignees": assignees,
      "emailSentToAssignee": emailSentToAssignee,
      "isVisibleToClient": isVisibleToClient,
      "chatStatus": "active",
      // "isParentNote": isParentNote
    }, ack: (data) {
      log("Send message response: $data");
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data']['data'];
        NotesMessages message = NotesMessages.fromJson(messageData);
        if (message.content == null) {
          return;
        } else if (message.isResolved == true &&
            _notesController.showResolved.value == false) {
          return;
        } else if (message.isResolved == false &&
            _notesController.showResolved.value == false) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        } else if (message.isResolved == true &&
            _notesController.showResolved.value == true) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        }
        _notesController.getOneOnOneRooms(eventId: eventId);
        _notesController.contentController.clear();
        _notesController.selectedSenders.clear();
      } else {
        // CustomWidgets.errorSnackBar(
        //     content: "Something went wrong, message not sent.");
      }
    });
  }

  markNoteResolve(
      {required String userToken,
      required String roomId,
      required List<String> notesId,
      required String eventId}) {
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient?.emitWithAck('mark_note_resolved', {
      'token': token,
      'noteIds': notesId,
      'roomId': roomId,
      // "isParentNote": isParentNote
    }, ack: (data) async {
      log("Mark note resolved response: $data");
      if (data['status'] == 'ok' && data['data'] != null) {
        var messageData = data['data'][0];
        NotesMessages message = NotesMessages.fromJson(messageData);
        if (message.content == null) {
          return;
        }
        if (message.isResolved == true &&
            _notesController.showResolved.value == false) {
          return;
        } else if (message.isResolved == false &&
            _notesController.showResolved.value == false) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        } else if (message.isResolved == true &&
            _notesController.showResolved.value == true) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        }
      } else {
        // CustomWidgets.errorSnackBar(
        //     content: "Something went wrong, message not sent.");
      }
    });
  }

  // Update chat status
  updateChatStatus({required String roomId}) {
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    _socketClient?.emitWithAck('update_chat_msg_status', {
      'roomId': roomId,
      'token': token,
    }, ack: (data) {
      if (data['status'] == 'ok' && data['data'] != null) {
        // log("Update chat status response: ${jsonEncode(data)}");
        var messageData = data['data'][0];
        NotesMessages message = NotesMessages.fromJson(messageData);
        Sender updatedSender = Sender.fromJson(messageData['senderId']);
        message = message.copyWith(sender: updatedSender);
        if (message.content == null) {
          return;
        } else if (message.isResolved == true &&
            _notesController.showResolved.value == false) {
          return;
        } else if (message.isResolved == false &&
            _notesController.showResolved.value == false) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        } else if (message.isResolved == true &&
            _notesController.showResolved.value == true) {
          _messageStreamController.add(message);
          _updateNotesController(message);
        }
        // triggerNoteNotifications();
      } else {
        // CustomWidgets.errorSnackBar(content: "Failed to update chat status.");
      }
    });
  }

  // Trigger note notifications
  // void triggerNoteNotifications() {
  //   // Emit the event to request notifications from the server
  //   _socketClient?.emitWithAck('trigger_note_notification', {}, ack: (data) {
  //     if (data != null && data is List) {
  //       log("Trigger note notification data: $data");

  //       final String userId = Get.find<Storage>().restoreUserData().id ?? "";
  //       final List<Notes> noteDataList =
  //           data.map((e) => Notes.fromJson(e)).toList();

  //       final Notes? userNote = noteDataList
  //           .firstWhere((note) => note.userId == userId, orElse: () => Notes());

  //       if (userNote != null) {
  //         final int noteIndex = _notesController.notesList
  //             .indexWhere((note) => note.chatId == userNote.chatId);

  //         if (noteIndex != -1) {
  //           final Notes updatedNote = Notes(
  //             userId: userNote.userId,
  //             chatId: userNote.chatId,
  //             eventId: userNote.eventId,
  //             eventName: userNote.eventName,
  //             positionIds: userNote.positionIds,
  //             unreadMsgCount: userNote.unreadMsgCount,
  //             newAssigneeNoteCount: userNote.newAssigneeNoteCount,
  //             lastActivityAt: userNote.lastActivityAt,
  //           );
  //           _notesController.notesList[noteIndex] = updatedNote;
  //         }
  //       }
  //     }
  //   });
  // }

  @override
  void onInit() {
    super.onInit();
    // Subscribe to the stream for real-time updates
    _socketSubscription = messageStream.listen((message) {
      log("Stream received new message: ${message.content}");
      // The _updateNotesController already handles adding to oneToOneRoomMessages
    });
  }

  @override
  void onClose() {
    // Clean up resources
    _socketSubscription?.cancel();
    _messageStreamController.close();
    _socketClient?.off('new_chat_message');
    _socketClient?.off('update_chat_msg_status');
    _socketClient?.off('trigger_note_notification');
    _socketClient?.off('connect_error');
    _socketClient?.off('disconnect');
    notesMessageController.dispose();
    super.onClose();
  }
}
