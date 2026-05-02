import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/groupChatEvent.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/ui/admin/message/service/create_chat_service.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class NewChatController extends GetxController {
  final MessageController controller = Get.put(MessageController());

  var participants = <Participant>[].obs;

  var addedParticipants = <Participant>[].obs;
  var selectedParticipantIds = <String>{}.obs;

  var selectedEventsId = <String>{}.obs;
  var events = <GroupchateventModel>[].obs;
  var preloadedEvent = <GroupchateventModel>[].obs;

  final NewChatService _newChatService = NewChatService();

  createGroupChat(Map<String, dynamic> jsonData) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().post(ApiUrls.createGroupChats, jsonData).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<GroupChatRoomModel>.fromJson(
          value.data,
          (json) => GroupChatRoomModel.fromJson(json),
        );
        if (response.success ?? false) {
          controller.filteredChatRooms.insert(0, response.data!);
          controller.joinGroupChat([response.data]);
          CustomWidgets.successSnackBar(content: response.message.toString());
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void selectEvent(GroupchateventModel groupchateventModel) {
    addedParticipants.clear();
    selectedParticipantIds.clear();
    selectedEventsId.clear();
    var newList = groupchateventModel.users
        .map((users) => Participant(
            userId: users.userId,
            name: users.name,
            email: users.email,
            userRole: users.userRole,
            profileImage: '',
            isInitiator: false))
        .toList();
    selectedEventsId.add(groupchateventModel.eventId);
    groupchateventModel.users
        .map((user) => selectedParticipantIds.add(user.userId))
        .toList();

    addedParticipants.value = newList;
  }

  void toggleParticipantSelection(String participantId) {
    if (selectedParticipantIds.contains(participantId)) {
      // If the participant is already selected, deselect it
      selectedParticipantIds.remove(participantId);

      // Remove the participant from the addedParticipants list by ID
      addedParticipants
          .removeWhere((participant) => participant.userId == participantId);
    } else {
      // If the participant is not selected, select it
      selectedParticipantIds.add(participantId);

      // Find the participant object by ID and add them to addedParticipants
      Participant? selectedParticipant = participants.firstWhereOrNull(
          (participant) => participant.userId == participantId);
      if (selectedParticipant != null) {
        addedParticipants.add(selectedParticipant);
      }
    }
  }

  bool isParticipantSelected(String id) {
    return selectedParticipantIds.contains(id);
  }

  bool isEventSelected(String id) {
    return selectedEventsId.contains(id);
  }

  Future<void> fetchParticipants(String search) async {
    try {
      // Fetch chat rooms directly as GroupChatRoomModel list
      final List<Participant> fetchedParticipants =
          await _newChatService.fetchParticipants(search);
      participants.value = fetchedParticipants
          // Filter chat rooms
          .toList();
    } catch (e) {
      // log('Error fetching chat rooms: $e');
    }
  }

  // await _newChatService.createGroupChat(jsonData);
  // await _messageController.fetchChatRooms();

  Future<void> fetchEvents({String search = ''}) async {
    final List<GroupchateventModel> fetchedEvents =
        await _newChatService.fetchEventsForChat(search: search);
    events.value = fetchedEvents;
  }

  Future<void> fetchPreloadedEvents() async {
    final List<GroupchateventModel> fetchedEvents =
        await _newChatService.fetchEventsForChat(preloaded: true);
    preloadedEvent.value = fetchedEvents;
  }
}
