import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SubmitContractors extends GetxController {
  var getAllContractorsList = <Contractor>[].obs;
  var getAllContractorsSearchList = <Contractor>[].obs;
  var getAllContractorsListSearchEnable = false.obs;

  var getAllContractorsModel = Contractor().obs;

  hitGetAllContractorsApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getAllContractors;
    } else {
      url = "${ApiUrls.getAllContractors}?search=$search";
    }
    getAllContractorsSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          if (search.isEmpty) {
            getAllContractorsList.value = response.data ?? [];
          } else {
            getAllContractorsSearchList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetContractorsById({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.getContractor}/${Id}").then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          getAllContractorsModel.value = response.data ?? Contractor();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitDeleteContractorsInfoApi({Id}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.deleteContractors}/$Id",
      {},
    ).then((value) {
      Get.back();
      Get.back(result: 'hit api');
      hitGetAllContractorsApi();
    });
  }

  hitUpdateContractorsInfoApi(
      {id,
      firstName,
      lastName,
      email,
      mobile,
      mailingAddress,
      city,
      state,
      zipCode,
      country,
      companyName,
      einNumber}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.updateContractor}/$id",
      {
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "mobile": mobile,
        "mailingAddress": mailingAddress,
        "city": city,
        "state": state,
        "zipCode": zipCode,
        "country": country,
        "companyName": companyName,
        "einNumber": einNumber,
      },
    ).then((value) {
      Get.back();
    });
  }

  hitUpdateContractorsPersonalInfoApi(
      {id,
      rolesWorked,
      preferredPiecesOfGear,
      certificatesAccreditations}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addRoleInformation}$id",
      {
        "rolesWorked": rolesWorked,
        "preferredPiecesOfGear": preferredPiecesOfGear,
        "certificatesAccreditations": certificatesAccreditations,
      },
    ).then((value) {
      Get.back();
    });
  }

  hitUpdateContractorsHighlightsGoalsInfoApi(
      {id, careerHighlights, professionalGoals}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addCareerGoals}$id",
      {
        "careerHighlights": careerHighlights,
        "professionalGoals": professionalGoals,
      },
    ).then((value) {
      Get.back();
    });
  }

  hitUpdateContractorsRolesExperienceInfoApi({id,roleExperience}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addRoleExperience}$id",
      {
        "roleExperience": roleExperience,
      },
    ).then((value) {
      Get.back();
    });
  }
}
