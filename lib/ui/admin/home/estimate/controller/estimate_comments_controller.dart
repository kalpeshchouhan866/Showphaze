import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class EstimateCommentsController extends GetxController {
  //Data Lists
  var newRequestEstimateCommentModel = <EstimateChat>[].obs;
  final commentTextController = TextEditingController().obs;
  RxBool isLoading = false.obs;
  RxBool isSending = false.obs;

  hitGetNewRequestEstimateCommentApi({String? eventId}) async {
    isLoading.value = true;
    await DioClient()
        .get("${ApiUrls.getEstimateComments}/$eventId")
        .then((value) {
      if (value != null) {
        var response = SingleResponse<EstimateComment>.fromJson(
          value.data,
          (json) => EstimateComment.fromJson(json),
        );
        newRequestEstimateCommentModel.value =
            response.data?.estimateChat ?? [];
      }
    }).catchError((error) {
      // Handle error if needed
      CustomWidgets.errorSnackBar(content: "Failed to load comments");
    }).whenComplete(() {
      isLoading.value = false;
    });
  }

  hitAddNewEstimateCommentApi({String? eventId}) async {
    if (commentTextController.value.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter comment");
      return;
    }

    isSending.value = true;
    UserModel userModel = Get.find<Storage>().restoreUserData();

    var formData = {
      "estimateChat": [
        {
          "comment": commentTextController.value.text,
          "name": userModel.firstName,
          "adminId": "",
          "clientId": userModel.id
        }
      ]
    };

    await DioClient()
        .put("${ApiUrls.addEstimateComment}/$eventId", formData)
        .then((value) {
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          commentTextController.value.clear();
          hitGetNewRequestEstimateCommentApi(eventId: eventId);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((error) {
      // Handle error if needed
      CustomWidgets.errorSnackBar(content: "Failed to add comment");
    }).whenComplete(() {
      isSending.value = false;
    });
  }
}
