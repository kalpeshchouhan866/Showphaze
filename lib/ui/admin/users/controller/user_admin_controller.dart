import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_model/event.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SubmitUserAdmin extends GetxController{

  ///AdminUser
  var getAllAdminUsersList = <UserData>[].obs;
  var getAllAdminUserSearchList = <UserData>[].obs;
  var getAllAdminUsersListSearchEnable = false.obs;

  var getAllAdminUsersModel = UserData().obs;

  hitGetAllAdminApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getAllAdminUsers;
    } else {
      url = "${ApiUrls.getAllAdminUsers}?search=$search";
    }
    getAllAdminUserSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          if(search.isEmpty){
            getAllAdminUsersList.value = response.data ?? [];
          } else {
            getAllAdminUserSearchList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());

        }
      }
    });
  }

  hitGetAdminUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getAdminUser}/${Id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllAdminUsersModel.value = response.data ?? UserData();

        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Clients
  var getAllAdminClientList = <UserData>[].obs;
  var getAllAdminClientSearchList = <UserData>[].obs;
  var getAllAdminClientListSearchEnable = false.obs;
  var getAllClientsModel = UserData().obs;

  hitGetAllClientApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getAllClients;
    } else {
      url = "${ApiUrls.getAllClients}?search=$search";
    }
    getAllAdminClientSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          if(search.isEmpty){
            getAllAdminClientList.value = response.data ?? [];
          } else {
            getAllAdminClientSearchList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());

        }
      }
    });
  }

  hitGetClientsUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getClient}/${Id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllClientsModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Coordinators
  var getAllAdminCoordinatorsList = <UserData>[].obs;
  var getAllAdminCoordinatorsSearchList = <UserData>[].obs;
  var getAllAdminCoordinatorsListSearchEnable = false.obs;
  var getAllCoordinatorsModel = UserData().obs;

  var getAllEventList = <Event>[].obs;
  var eventId = "".obs;
  var eventIds = "".obs;

  hitGetAllCoordinatorsApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getAllCoordinators;
    } else {
      url = "${ApiUrls.getAllCoordinators}?search=$search";
    }
    getAllAdminCoordinatorsSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          if(search.isEmpty){
            getAllAdminCoordinatorsList.value = response.data ?? [];
            eventIds.value = response.data?.first.createdBy ?? "";
          } else {
            getAllAdminCoordinatorsSearchList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());

        }
      }
    });
  }

  hitGetCoordinatorsUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getCoordinator}/${Id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
              (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllCoordinatorsModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future hitGetEventApi({hideLoader = false}) async {
    await DioClient()
        .get(
        "${ApiUrls.getAssignedEventsOfCoordinator}/${"66a286345c8cb0b66fa64156"}")
        .then((value) {
      if (value != null) {
        var response = ListResponse<Event>.fromJson(
          value.data,
              (json) => Event.fromJson(json),
        );
        if (response.success ?? false) {
          eventId.value = response.data?.first.id ?? "";
          getAllEventList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}