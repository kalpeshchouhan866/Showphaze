import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/groupChatEvent.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';

class NewChatService {
  final DioClient _dio = DioClient();

  Future<void> createGroupChat(Map<String, dynamic> jsonData) async {
    try {
      final value = await _dio.post(ApiUrls.createGroupChats, jsonData);
      if (value != null) {
        var response = SingleResponse<GroupChatRoomModel>.fromJson(
          value.data,
          (json) => GroupChatRoomModel.fromJson(json),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: 'Error Creating Custom Group $e');
    }
  }

  Future<List<Participant>> fetchParticipants(String search) async {
    String url = ApiUrls.getAllUsersAdminSide;

    // Append search query if not empty
    if (search.isNotEmpty) {
      url = '$url?search=$search';
    }

    List<Participant> participants = [];

    try {
      // Make the API call using Dio
      final response = await _dio.get(url);

      // Hide loader

      // Check response
      if (response != null && response.statusCode == 200) {
        var responseData = response.data;

        if (responseData != null) {
          // Map response data to GroupChatRoomModel instances
          participants = List<Participant>.from(
            responseData.map((p) => Participant.fromJson(p)),
          );
        }
      }
    } catch (e) {
      // Handle error
      Get.back();
      CustomWidgets.errorSnackBar(content: 'Error fetching Participants $e');
      rethrow;
    }

    return participants;
  }

  //FETCHING EVENTS FOR CREATE EVENT GROUP

  Future<List<GroupchateventModel>> fetchEventsForChat(
      {String search = '', bool? preloaded}) async {
    final UserModel user = Get.find<Storage>().restoreUserData();

    String url = user.userRole == 'coordinator'
        ? ApiUrls.getAllEventsOfCoordinator
        : ApiUrls.getAllEventsForChat;

    if (preloaded == true) {
      url = '$url?topEvents=10';
    } else if (search.isNotEmpty) {
      url = '$url?eventName=$search';
    }

    List<GroupchateventModel> events = [];
    try {
      final response = await _dio.get(url);

      if (response != null && response.statusCode == 200) {
        var responseData = response.data['data']['events'];
        if (responseData != null) {
          // Map response data to GroupchateventModel instances
          events = List<GroupchateventModel>.from(
            responseData
                .map((chatRoom) => GroupchateventModel.fromMap(chatRoom)),
          );
        } else {
          CustomWidgets.errorSnackBar(content: 'No Events found');
        }
      } else {
        CustomWidgets.errorSnackBar(content: 'Failed to Get Events');
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: 'Error fetching Events $e');
      rethrow;
    }
    return events;
  }
}
