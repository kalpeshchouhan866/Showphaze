import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../routes/Routes.dart';
import '../../../widgets/custom_widgets.dart';

class HomeController extends GetxController {
  var pageIndex = 0.obs;

  var notRespondingList = <OpportunitiesModel>[].obs;
  var appliedList = <OpportunitiesModel>[].obs;
  var opportunitiesList = <OpportunitiesModel>[].obs;

  var sessionId = "".obs;
  var opportunitiesId = "".obs;
  var id = "".obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;

  RxBool isLoadingMore = false.obs;

  var isLoading = false.obs;

  hitGetOpportunitiesApi() async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.viewOpportunities}/${userModel.id}")
        .then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = ListResponse<OpportunitiesModel>.fromJson(
          value.data,
          (json) => OpportunitiesModel.fromJson(json),
        );
        if (response.success ?? false) {
          notRespondingList.clear();
          appliedList.clear();
          List<OpportunitiesModel> opportunitiesList = response.data ?? [];
          for (var element in opportunitiesList) {
            if (element.response?.pending ?? false) {
              notRespondingList.add(element);
            }
            if (element.response?.applied ?? false) {
              appliedList.add(element);
            }
            if (element.response?.declined ?? false) {
              appliedList.add(element);
            }
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // Future<void> updateUserProfile() async {
  //   try {
  //     final value = await DioClient().get(ApiUrls.getUserProfile);
  //     if (value != null && value.statusCode == 200) {
  //       // Get existing user data
  //       final storage = Get.find<Storage>();
  //       final existingUser = storage.restoreUserData();

  //       // New data from server
  //       final newUser = UserModel.fromJson(value.data['data']);

  //       // Merge: update fields from newUser, keep others from existingUser
  //       final mergedUser = existingUser.copyWithNonNull(newUser);

  //       // Store merged user data
  //       storage.storeUserData(mergedUser);
  //     }
  //   } catch (e) {

  //   }
  // }

  // hitGetAppliedOpportunitiesApi() async {
  //   isLoading.value = true;
  //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //     CustomWidgets.showLoader();
  //   });

  //   // UserModel userModel = Get.find<Storage>().restoreUserData();

  //   await DioClient()
  //       .get(
  //           "${ApiUrls.getAppliedOpportunities}?page=${page.value}&limit=${limit.value}")
  //       .then((value) {
  //     isLoading.value = false;
  //     Get.back();
  //     if (value != null) {
  //       var response = ListResponse<OpportunitiesModel>.fromJson(
  //         value.data,
  //         (json) => OpportunitiesModel.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         // notRespondingList.clear();
  //         // appliedList.clear();
  //         List<OpportunitiesModel> opportunitiesList = response.data ?? [];
  //         totalPages.value = response.meta!.totalPages ?? 1;

  //         if (page.value == 1) {
  //           appliedList.clear();
  //         }
  //         for (var element in opportunitiesList) {
  //           if (element.response?.pending ?? false) {
  //             notRespondingList.add(element);
  //           }
  //           if (element.response?.applied ?? false) {
  //             appliedList.add(element);
  //           }
  //           if (element.response?.declined ?? false) {
  //             appliedList.add(element);
  //           }
  //         }
  //         update();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }

  // Future<void> loadMoreContractors() async {
  //   if (!isLoadingMore.value) {
  //     isLoadingMore.value = true;
  //     page.value += 1;
  //     await hitGetAppliedOpportunitiesApi();
  //     isLoadingMore.value = false;
  //   }
  // }

  hitGetOpportunitiesByIdApi() async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    UserModel userModel = Get.find<Storage>().restoreUserData();
    await DioClient()
        .get(
            "${ApiUrls.getOpportunityById}?sessionId=${sessionId.value}&id=${id.value}&opportunityId=${opportunitiesId.value}&contractorId=${userModel.id ?? ""}")
        .then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = SingleResponse<OpportunitiesModel>.fromJson(
          value.data,
          (json) => OpportunitiesModel.fromJson(json),
        );
        if (response.success ?? false) {
          OpportunitiesModel model = response.data ?? OpportunitiesModel();
          Get.toNamed(Routes.opportunitiesDetailScreen,
              arguments: model.toJson());
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
