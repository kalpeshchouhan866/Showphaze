import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as border;
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/admin_model/contractor_agreements_model.dart';

import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/bulk_edit_results_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:sizer/sizer.dart';

import '../../../network/model/agreement_document_model.dart';

class SubmitContractors extends GetxController {
  var getAllContractorsList = <Contractor>[].obs;
  var getAllContractorsSearchList = <Contractor>[].obs;

  RxList<Map<String, String>> selectedPlaces = <Map<String, String>>[].obs;
  RxList<Airport> localAirports = RxList(<Airport>[]);
  RxList<Airport> additionalAirports = RxList(<Airport>[]);
  var lat = "".obs;
  var long = "".obs;

  var getAllContractorsListSearchEnable = false.obs;
  ScrollController contractorsScroll = ScrollController();

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;

  var positionsList = <Positions>[].obs;
  final RxList<Positions> selectedPositions = <Positions>[].obs;
  RxBool isLoadingMore = false.obs;
  RxBool otherStatus = false.obs;
  RxBool isAddCertificate = false.obs;

  var selectedContractorTypeFilters = <String>[].obs;

  RxSet<String> selectedContractorIds = <String>{}.obs;
  RxBool isMultiSelectMode = false.obs;

  var getAllContractorsModel = Contractor().obs;
  var contractorAgreementsModel = ContractorAgreementsModel().obs;

  Future<Map<String, dynamic>?> hitBulkEditContractorsApi({
    required List<Map<String, dynamic>> payload,
    bool showResultDialog = true,
    bool showLoader = true,
  }) async {
    if (showLoader) CustomWidgets.showLoader();
    try {
      final response = await DioClient().put(
        ApiUrls.bulkEditContractors,
        {"payload": payload},
      );

      if (showLoader) CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        if (response.data['success'] == true) {
          isMultiSelectMode.value = false;
          selectedContractorIds.clear();

          if (showResultDialog) {
            // Show Detailed Dialog Output
            await BulkEditResultsDialog.show(response.data);

            // Refresh list
            getAllContractorsList.clear();
            getAllContractorsSearchList.clear();
            page.value = 1;
            hitGetAllContractorsApi(showLoader: true);
          }
          return response.data as Map<String, dynamic>;
        } else {
          CustomWidgets.errorSnackBar(
              content: response.data['message'] ?? "Something went wrong");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to update contractors");
      }
    } catch (error) {
      if (showLoader) Get.back(); // Hide loader if caught in error
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
    return null;
  }

  var availableAgreementDocuments = <AgreementDocumentModel>[].obs;
  RxBool isAgreementsLoading = false.obs;

  Future<void> hitToggleContractorFlag(
      {required String id, String? remark}) async {
    CustomWidgets.showLoader();
    try {
      Map<String, dynamic> payload = {};
      if (remark != null && remark.isNotEmpty) {
        payload['remark'] = remark;
      }

      var url = ApiUrls.flagContractor;

      final response = await DioClient().put(
        // Changed from patch to put
        "$url?contractorId=$id",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);
        updateContractorFromResponse(response.data['data']);
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.statusMessage ?? "Failed to update flag status");
      }
    } catch (error) {
      Get.back(); // Hide loader
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<void> hitToggleContractorRestrict(
      {required String id, String? remark}) async {
    CustomWidgets.showLoader();
    try {
      Map<String, dynamic> payload = {};
      if (remark != null && remark.isNotEmpty) {
        payload['remark'] = remark;
      }

      var url = ApiUrls.restrictContractor;

      final response = await DioClient().put(
        // Changed from patch to put
        "$url?contractorId=$id",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);
        updateContractorFromResponse(response.data['data']);
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.statusMessage ?? "Failed to update flag status");
      }
    } catch (error) {
      Get.back(); // Hide loader
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<void> hitToggleContractorUnRestrict(
      {required String id, String? remark}) async {
    CustomWidgets.showLoader();
    try {
      Map<String, dynamic> payload = {};
      if (remark != null && remark.isNotEmpty) {
        payload['remark'] = remark;
      }

      var url = ApiUrls.unRestrictContractor;

      final response = await DioClient().put(
        // Changed from patch to put
        "$url?contractorId=$id",
        payload,
      );

      CustomWidgets.hideLoader();
      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);
        updateContractorFromResponse(response.data['data']);
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.statusMessage ?? "Failed to update flag status");
      }
    } catch (error) {
      Get.back(); // Hide loader
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<void> hitToggleOnboardingContractor(
      {required String contractorId}) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().put(
        "${ApiUrls.toggleOnboardingContractor}?contractorId=$contractorId",
        {},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);
        updateContractorFromResponse(response.data['data']);

        // Update the current contractor details
        getAllContractorsModel.value =
            Contractor.fromJson(response.data['data']);
        getAllContractorsModel.refresh();

        // Refresh the contractors list in background
        page.value = 1;
        hitGetAllContractorsApi();
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.statusMessage ??
                "Failed to toggle onboarding status");
      }
    } catch (error) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<void> hitResendCredentialsApi({required String id}) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().put(
        "${ApiUrls.resendCredentials}?id=$id",
        {},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        if (response.data['success'] == true) {
          CustomWidgets.successSnackBar(content: response.data['message']);
        } else {
          CustomWidgets.errorSnackBar(
              content: response.data['message'] ?? "Something went wrong");
        }
      }
    } catch (error) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<void> hitToggleContractorUnFlag({required String id}) async {
    CustomWidgets.showLoader();
    try {
      var url = ApiUrls.unFlagContractor;

      final response = await DioClient().put(
        "$url?contractorId=$id",
        {},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);
        updateContractorFromResponse(response.data['data']);
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.statusMessage ?? "Failed to unflag contractor");
      }
    } catch (error) {
      Get.back(); // Hide loader
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  hitGetAllContractorsApi({
    String? search,
    String? filter,
    bool? isContractorFlagged,
    String? contractorType,
    bool? isAgreementAccepted,
    bool? isAgreementPending,
    bool? isSMSAccepted,
    bool? isSMSPending,
    bool? workBookId,
    bool showLoader = false,
  }) async {
    final airportFilterController = Get.put(AirportFilterController());

    if (showLoader) {
      await Future.delayed(const Duration(milliseconds: 100));
      CustomWidgets.showLoader();
    }

    final allAirports = [
      ...airportFilterController.preferredSelectedAirport,
      ...airportFilterController.otherSelectedAirport,
    ];
    final airportSet = allAirports.map((e) => e.airportName).toSet().toList();

    // Encode each airport name individually and replace spaces with +
    final encodedAirports = airportSet
        .map((name) => Uri.encodeComponent(name ?? "").replaceAll('%20', '+'))
        .join(',');

    final hasAirports = airportSet.isNotEmpty;
    String url = ApiUrls.getAllContractors;

    String extraParams = "";
    if (isContractorFlagged != null) {
      extraParams += "&isContractorFlagged=$isContractorFlagged";
    }
    if (contractorType != null) {
      extraParams += "&contractorType=$contractorType";
    }
    if (isAgreementAccepted != null) {
      extraParams += "&isAgreementAccepted=$isAgreementAccepted";
    }
    if (isAgreementPending != null) {
      extraParams += "&isAgreementPending=$isAgreementPending";
    }
    if (isSMSAccepted != null) extraParams += "&isSMSAccepted=$isSMSAccepted";
    if (isSMSPending != null) extraParams += "&isSMSPending=$isSMSPending";
    if (workBookId == true) extraParams += "&workBookId=true";

    // When workBookId filter is active, always force searchBy to workBookId
    final effectiveFilter = (workBookId == true) ? 'workBookId' : filter;

    if (search != null && search.isNotEmpty) {
      url = "$url?search=$search&searchBy=$effectiveFilter$extraParams";
      if (hasAirports) {
        url +=
            "&searchAirport=$encodedAirports&radius=${airportFilterController.airportRadius.value}";
      }
    } else {
      url =
          "$url?page=${page.value}&limit=${limit.value}&searchBy=$effectiveFilter$extraParams";
      if (hasAirports) {
        url +=
            "&searchAirport=$encodedAirports&radius=${airportFilterController.airportRadius.value}";
      }
    }
    print("hellourl $url");
    getAllContractorsSearchList.clear();
    try {
      final value = await DioClient().get(url);

      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          if (search == null) {
            if (page.value == 1) {
              getAllContractorsList.clear();
            }
            getAllContractorsList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllContractorsSearchList.clear();
            }
            getAllContractorsSearchList.addAll(response.data ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      debugPrint("Error fetching contractors: $e");
    } finally {
      if (showLoader) {
        await Future.delayed(const Duration(milliseconds: 200));
        CustomWidgets.hideLoader();
      }
    }
  }

  Future<void> loadMoreContractors() async {
    if (!isLoadingMore.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllContractorsApi();
      isLoadingMore.value = false;
    }
  }

  void updateContractorFromResponse(Map<String, dynamic> responseData) {
    final String contractorId = responseData['_id'];

    // Update main list
    int index = getAllContractorsList.indexWhere(
      (contractor) => contractor.id == contractorId,
    );

    if (index != -1) {
      final updatedContractor = Contractor.fromJson(responseData);
      getAllContractorsList[index] = updatedContractor;
      getAllContractorsList.refresh();
    }

    // Update search list
    int searchIndex = getAllContractorsSearchList.indexWhere(
      (contractor) => contractor.id == contractorId,
    );

    if (searchIndex != -1) {
      final updatedContractor = Contractor.fromJson(responseData);
      getAllContractorsSearchList[searchIndex] = updatedContractor;
      getAllContractorsSearchList.refresh();
    }

    // Safely update AdminApprovedEventAndPositionsController if it exists
    try {
      if (Get.isRegistered<AdminApprovedEventAndPositionsController>()) {
        final adminController =
            Get.find<AdminApprovedEventAndPositionsController>();
        adminController.sessionPositions.forEach((sessionId, positions) {
          for (int i = 0; i < positions.length; i++) {
            if (positions[i].assignedContractor?.id == contractorId) {
              positions[i].assignedContractor?.isContractorFlagged =
                  responseData['isContractorFlagged'];
              adminController.sessionPositions.refresh();
            }
          }
        });
      }
    } catch (e) {
      // Silently handle the error - AdminController might not be available
      log('AdminApprovedEventAndPositionsController not available: $e');
    }
  }

  hitGetContractorsById({dynamic Id = '', bool isFromProfile = false}) async {
    if (!isFromProfile) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
    }
    await DioClient().get("${ApiUrls.getContractorById}/$Id").then((value) {
      if (!isFromProfile) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          getAllContractorsModel.value = response.data ?? Contractor();
          getAllContractorsModel.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetContractorAgreementsById({required String contractorId}) async {
    isAgreementsLoading.value = true;
    print("${ApiUrls.getContractorAgreementsById}?contractorId=$contractorId");
    await DioClient()
        .get(
            "${ApiUrls.getContractorAgreementsById}?contractorId=$contractorId")
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<ContractorAgreementsModel>.fromJson(
          value.data,
          (json) => ContractorAgreementsModel.fromJson(json),
        );
        if (response.success ?? false) {
          contractorAgreementsModel.value =
              response.data ?? ContractorAgreementsModel();
          contractorAgreementsModel.refresh();

          // Fetch available documents to ensure we show the correct ones for the current contractorType
          await hitGetAgreementDocuments();
        }
      }
      isAgreementsLoading.value = false;
    }).catchError((e) {
      isAgreementsLoading.value = false;
    });
  }

  hitGetAgreementDocuments() async {
    await DioClient().get(ApiUrls.getAgreementDocumentsForMobile).then((value) {
      if (value != null) {
        var response = ListResponse<AgreementDocumentModel>.fromJson(
          value.data,
          (json) => AgreementDocumentModel.fromJson(json),
        );
        if (response.success ?? false) {
          availableAgreementDocuments.value = response.data ?? [];
          availableAgreementDocuments.refresh();
        }
      }
    });
  }

  hitToggleGustoContractor({value}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.toggleGustoContractor}?contractorId=$value",
      {},
    ).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        if (value.data['success'] == true) {
          // hitGetContractorsById(Id: value);
          CustomWidgets.successSnackBar(content: value.data['message'] ?? "");

          updateContractorFromResponse(value.data['data']);
          // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          //   hitGetAllContractorsApi();
          //   Get.back();
          // });
          // hitGetAllContractorsApi();
        } else {
          CustomWidgets.errorSnackBar(content: value.data['message']);
        }
      }
    });
  }

  hitToggleADP({value}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.toggleADP}?contractorId=$value",
      {},
    ).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        if (value.data['success'] == true) {
          // CustomWidgets.successSnackBar(content: value.data['message'] ?? "");
          updateContractorFromResponse(value.data['data']);
        } else {
          CustomWidgets.errorSnackBar(content: value.data['message']);
        }
      }
    });
  }

  Future<void> hitUpdateContractorsIsApproveApi({id}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.approveContractor}/$id",
        {},
      );

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);

        updateContractorFromResponse(response.data['data']);
      } else {
        CustomWidgets.errorSnackBar(content: response!.statusMessage!);
      }
    } catch (error) {
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  hitUpdateContractorsIsActiveApi({value, id}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/$id",
      {"isActive": value},
    ).then((value) async {
      CustomWidgets.hideLoader();
      if (value?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(content: value?.data['message'] ?? "");

        updateContractorFromResponse(value?.data['data']);

        // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        //   hitGetAllContractorsApi();
        //   Get.back();
        // });
      } else {
        CustomWidgets.errorSnackBar(content: value?.data['message'] ?? "");
      }

      // submittedContractorsController.hitGetContractorsById(Id: id);
    });
  }

  hitDeleteContractorsInfoApi({Id}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.deleteContractors}/$Id",
      {},
    ).then((value) {
      CustomWidgets.hideLoader();
      // Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            hitGetAllContractorsApi();
            // Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: value?.data['message'] ?? "Something went wrong");
      }
    });
  }

  Future<void> emptyCertificateFilesApi(String id, formData) async {
    CustomWidgets.showLoader();
    await DioClient()
        .patch(
      "${ApiUrls.emptyCertificateFiles}?contractorId=$id",
      formData,
    )
        .then((value) {
      Get.back();
      Get.back();
      if (value != null) {
        var response = SingleResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(value.data),
        );
        if (response.success ?? false) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            CustomWidgets.successSnackBar(content: response.message.toString());
            hitGetContractorsById(Id: id);
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: value!.statusMessage!);
      }
    });
  }

  Future<void> hitToggleContractorTypeApi(
      {required String id,
      required String value,
      String? contractorsId,
      bool triggerEmail = false}) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.toggleContractorType}?id=$id",
        {"value": value, "triggerEmail": triggerEmail},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        CustomWidgets.successSnackBar(content: response.data['message']);

        await Future.delayed(const Duration(milliseconds: 700));
        page.value = 1;
        if (contractorsId != null) {
// getAllContractorsModel.value.contractorType = response.data["contractorType"];
          WidgetsBinding.instance.addPostFrameCallback((_) {
            hitGetContractorsById(Id: contractorsId);
            hitGetAllContractorsApi();

            Get.back();
          });
        } else {
          getAllContractorsList.clear();
          getAllContractorsSearchList.clear();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            hitGetAllContractorsApi();
            if (contractorsId == null) {
              Get.back();
            }
          });
        }
      } else {
        CustomWidgets.errorSnackBar(content: response!.statusMessage!);
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  Future<bool> hitUpdateContractorsInfoApi({
    id,
    firstName,
    lastName,
    middleName,
    email,
    mobile,
    mailingAddress,
    city,
    state,
    zipCode,
    country,
    companyName,
    einNumber,
    preferredName,
    additionalAiports,
    localAirports,
    dateOfBirth,
    age,
    emergencyContactName,
    emergencyContactNumber,
    profileId,
    contractorType,
    workBookId,
    sendOnBoardingLink,
  }) async {
    // CustomWidgets.showLoader();
    var map = {
      "firstName": firstName,
      "lastName": lastName,
      "middleName": middleName,
      "email": CustomWidgets.sanitizeEmail(email),
      "mobile": mobile.toString().replaceAll("-", "").trim(),
      "mailingAddress": mailingAddress,
      "city": city,
      "state": state,
      "zipCode": zipCode,
      "country": country,
      "companyName": companyName,
      "einNumber": einNumber,
      "preferredAirportIds": localAirports,
      "additionalAirportIds": additionalAiports,
      "preferredName": preferredName,
      "dateOfBirth": dateOfBirth,
      "age": age,
      "emergencyContactName": emergencyContactName,
      "emergencyContactNumber":
          emergencyContactNumber.toString().replaceAll("-", "").trim(),
      "profileId": profileId,
      if (workBookId != null &&
          workBookId.isNotEmpty &&
          (contractorType == '1099' || contractorType == 'V.C.'))
        "workBookId": workBookId,
      if (contractorType != null && contractorType.isNotEmpty)
        "contractorType": contractorType,
      "sendOnBoardingLink": sendOnBoardingLink,
    };
    final value = await DioClient().put(
      "${ApiUrls.updateContractor}/$id",
      map,
      skipError: true,
    );

    // CustomWidgets.hideLoader();

    if (value != null && value.data['success'] == true) {
      return true;
    } else if (value?.statusCode == 400) {
      CustomAlertDialog.showAlertDialog(
          onTap: () {
            Get.back();
          },
          title: "Alert",
          subTitle: value?.data['message'],
          btnText: "Ok",
          color: pinkColor);
      return false;
    } else if (value?.data['success'] == false) {
      CustomWidgets.errorSnackBar(
          content: value?.data['message'] ?? "Something went wrong");
      return false;
    }

    return false; // Default fallback
  }

  Future<bool> hitAddContractorEmailApi({
    required String contractorId,
    required String email,
  }) async {
    print("${ApiUrls.addContractorEmail}$contractorId");
    try {
      final response = await DioClient().put(
        "${ApiUrls.addContractorEmail}$contractorId",
        {"email": CustomWidgets.sanitizeEmail(email)},
      );

      if (response != null && response.data['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error adding contractor email: $e");
      return false;
    }
  }

  hitUpdateContractorsPersonalInfoApi(
      {id,
      rolesWorked,
      preferredPiecesOfGear,
      certificatesAccreditations,
      roleExperience}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addRoleInformation}$id",
      {
        "rolesWorked": rolesWorked,
        // "preferredPiecesOfGear": preferredPiecesOfGear,
        "roleExperience": roleExperience
// "certificatesAccreditations": certificatesAccreditations,
      },
    ).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        final response = value.data;
        if (response["success"] ?? false) {
          CustomWidgets.successSnackBar(content: response["message"]);
          hitGetContractorsById(Id: id);
        } else {
          CustomWidgets.errorSnackBar(content: response["message"]);
        }
      }
    });
  }

  hitUploadCertificateFileApi(formData, String id) async {
    CustomWidgets.showLoader();
    await DioClient()
        .putMultipart(
      "${ApiUrls.uploadCertificateFile}?contractorId=$id",
      formData,
    )
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message!);
          getAllContractorsModel.value = response.data ?? Contractor();
          getAllContractorsModel.refresh();
// update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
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
      CustomWidgets.hideLoader();
    });
  }

  hitUpdateContractorsRolesExperienceInfoApi({id, roleExperience}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addRoleExperience}$id",
      {
        "roleExperience": roleExperience,
      },
    ).then((value) {
      CustomWidgets.hideLoader();
    });
  }

  Future<Dio.MultipartFile?> downloadImageByUrl(
      {required String imageUrl}) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
// CustomWidgets.showLoader();
    });

    try {
// Check if the URL is valid
      if (!imageUrl.startsWith('http')) {
        throw Exception('Invalid URL: $imageUrl');
      }

// Hit the GET request
// final response = await http.get(Uri.parse(imageUrl));

      await DioClient().get(imageUrl).then((value) async {
        if (value != null) {
// Get.back(); // Dismiss the loader

          if (value.statusCode == 200) {
// Save the image to a temporary file
            final tempDir = Directory.systemTemp;
            final tempFile = File('${tempDir.path}/downloaded_image.jpg');
            await tempFile.writeAsBytes(value.data.bodyBytes);

// Return as a MultipartFile
            return Dio.MultipartFile.fromFile(tempFile.path,
                filename: tempFile.path.split('/').last);
          } else {
            CustomWidgets.errorSnackBar(
                content: 'Failed to download image: ${value.statusCode}');
            return null;
          }
        }
      });
    } catch (e) {
//  Get.back(); // Ensure loader is dismissed
      CustomWidgets.errorSnackBar(content: 'Error: $e');
      return null;
    }
    return null;
  }

  Future<void> uploadCsv() async {
    try {
      String deviceToken = await NotificationServices().getDeviceToken();
      UserModel userModel = Get.find<Storage>().restoreUserData();

      // Step 1: Open the file picker
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx'], // Allow both CSV and Excel files
      );

      if (result == null) {
        log('No file selected');
        return;
      }

      // Step 2: Read the selected file
      File file = File(result.files.single.path!);
      List<List<dynamic>> fileRows = [];

      // Check if the file is a CSV
      if (file.path.endsWith('.csv')) {
        try {
          log("Processing CSV file");
          var fileBytes = await file.readAsBytes();
          String fileContent = utf8.decode(fileBytes);
          fileRows = const CsvToListConverter().convert(fileContent);
        } catch (e) {
          log('Error reading CSV file: $e');
          CustomWidgets.errorSnackBar(content: 'Failed to read CSV file.');
          return;
        }
      }
      // Check if the file is an Excel file
      else if (file.path.endsWith('.xlsx')) {
        try {
          log("Processing Excel file");
          var bytes = await file.readAsBytes();
          var excel = Excel.decodeBytes(bytes);

          for (var table in excel.tables.keys) {
            var rows = excel.tables[table]?.rows ?? [];
            for (var row in rows) {
              fileRows.add(row.map((cell) => cell?.value ?? "").toList());
            }
            break; // Process only the first sheet
          }
        } catch (e) {
          log('Error reading Excel file: $e');
          CustomWidgets.errorSnackBar(content: 'Failed to read Excel file.');
          return;
        }
      } else {
        log('Unsupported file format');
        CustomWidgets.errorSnackBar(content: 'Unsupported file format.');
        return;
      }

      // Step 3: Validate the rows
      List<String> errorMessages = [];
      for (int i = 1; i < fileRows.length; i++) {
        List<dynamic> row = fileRows[i];
        String errors = validateRow(row, i + 1);
        if (errors.isNotEmpty) {
          errorMessages.add(errors);
        }
      }

      // If there are validation errors, show them
      if (errorMessages.isNotEmpty) {
        CustomAlertDialog.showAlertError(
          title: "Errors",
          subTitle: errorMessages,
        );
        return;
      }
      CustomAlertDialog.showAlertDialog(
          onTap: () async {
            Get.back();
            List<Map<String, dynamic>> contractors = [];

            for (int i = 1; i < fileRows.length; i++) {
              List<dynamic> row = fileRows[i];

              int? experience;
              String experienceValue = row[12].toString().trim();

              if (experienceValue.isNotEmpty) {
                // Only parse if a value is provided
                try {
                  experience = int.parse(experienceValue);
                } catch (e) {
                  log('Error parsing experience at row $i: $experienceValue');
                  experience = null; // Or handle invalid value as needed
                }
              }
              var roleExperience = [
                {
                  "role": row[11].toString(),
                  "experience": experience,
                }
              ];

              contractors.add({
                'firstName': row[0].toString().trim().split(" ")[0],
                'lastName': row[0].toString().trim().split(" ").length > 1
                    ? row[0].toString().trim().split(" ")[1]
                    : '',
                'mobile': row[1].toString().replaceAll("-", "").trim(),
                'email': CustomWidgets.sanitizeEmail(row[2].toString()),
                'mailingAddress': row[3].toString(),
                'city': row[4].toString(),
                'state': row[5].toString(),
                'zipCode': row[6].toString(),
                'companyName': row[7].toString(),
                'contractorType': row[8].toString(),
                'deviceToken': deviceToken,
                'isApproved': row[9].toString().toLowerCase() == 'true',
                'isActive': row[10].toString().toLowerCase() == 'true',
                'roleExperience': jsonEncode(roleExperience),
              });
            }

            // Convert contractors to Dio-compatible map
            final Map<String, dynamic> dataMap = {
              'contractors': contractors.map((contractor) {
                return contractor;
              }).toList(),
            };

            // Create FormData for submission
            Dio.FormData formData = Dio.FormData.fromMap({
              ...dataMap,
            });

            CustomWidgets.showLoader();

            var response =
                await DioClient().post(ApiUrls.personalInfoV3, formData);

            CustomWidgets.hideLoader();

            if (response != null) {
              // Get.back();
              CustomWidgets.hideLoader();

              if (response.data['errors'] != null &&
                  response.data['errors'] is List) {
                List<dynamic> serverErrors = response.data['errors'];
                List<String> formattedErrors = serverErrors.map((error) {
                  String email = error['email'] ?? 'Unknown Email';
                  String message = error['message'] ?? 'Error occurred';
                  return '$email: $message';
                }).toList();

                String errorMessage = formattedErrors.join('\n');
                showAlertError(
                  title: "Errors!",
                  subTitle: [errorMessage],
                );
                return;
              }

              // Success message
              CustomWidgets.successSnackBar(
                  content: "Bulk upload successfully");
              await Future.delayed(const Duration(seconds: 2));
              hitGetAllContractorsApi();
              Get.back();
              update();
            }
          },
          title: "Alert",
          subTitle: "Are you sure you want to upload the data?",
          btnText: "Ok");
      // Step 4: Prepare data for submission
    } catch (e) {
      log('Error occurred: $e');
      CustomWidgets.errorSnackBar(content: e.toString());
      CustomWidgets.hideLoader();
    }
  }

  void showAlertError(
      {required String title,
      required List<String> subTitle,
      String? btnText}) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Wrap(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: border.Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  CustomText(
                    text: title,
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomText(
                    text: subTitle.join('\n'),
                    textColor: whiteColor,
                    textAlign: TextAlign.start,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 2.5.h,
                  ),
                  CustomStrokeBtn(
                      onTap: () {
                        Get.back();
                      },
                      title: "Cancel")
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String validateRow(List<dynamic> row, int rowIndex) {
    List<String> errors = [];

    // Check required fields
    if (row[0].toString().trim().isEmpty) {
      errors.add("Row $rowIndex: Name is required.");
    }
    // if (row[1].toString().trim().isEmpty) {
    //   errors.add("Row $rowIndex: Mobile number is required.");
    // }
    if (row[2].toString().trim().isEmpty) {
      errors.add("Row $rowIndex: Email is required.");
    }
    if (row[8].toString().trim().isEmpty) {
      errors.add("Row $rowIndex: Contractor Type is required.");
    }

    if (row[8].toString() != '1099' &&
        row[8].toString() != 'N/A' &&
        row[8].toString() != 'w2' &&
        row[8].toString() != 'V.C.') {
      errors.add(
          "Row $rowIndex: Contractor Type must be of the types: 1099, N/A, w2, V.C.");
    }

    if (row[8].toString() == 'V.C.' && row[7].toString().trim().isEmpty) {
      errors.add(
          "Row $rowIndex: Company name is required when contractor type is V.C.");
    }

    if (!CustomWidgets.validateEmail(row[2].toString().trim())) {
      errors.add("Row $rowIndex: Email must be a valid email address.");
    }
    if (row[9].toString().trim().isEmpty) {
      errors.add("Row $rowIndex: HR Approved is required.");
    }
    if (row[10].toString().trim().isEmpty) {
      errors.add("Row $rowIndex: Status is required.");
    }
    if (row[11].toString().trim().isNotEmpty &&
        row[12].toString().trim().isEmpty) {
      errors.add(
          "Row $rowIndex: Total position names and experience have to be equal!");
    }
    if (row[12].toString().trim().isNotEmpty &&
        row[11].toString().trim().isEmpty) {
      errors.add(
          "Row $rowIndex: Total position names and experience have to be equal!");
    }
    String phoneNumber = row[1].toString().trim();

    if (phoneNumber.isNotEmpty) {
      String? formattedPhone = validateAndFormatPhoneNumber(phoneNumber);

      if (formattedPhone != null &&
          formattedPhone.startsWith('Phone number must')) {
        errors.add("Row $rowIndex: $formattedPhone");
      } else {
        row[1] = formattedPhone;
      }
    }

    return errors.join("\n");
  }

  String? validateAndFormatPhoneNumber(String phoneNumber) {
    RegExp pattern1 = RegExp(r'^\+1 \d{3}[-\s]?\d{3}[-\s]?\d{4}$');
    RegExp pattern2 = RegExp(r'^\d{10}$');

    String cleanedPhone = phoneNumber.replaceAll(RegExp(r'[\s\-]'), '');

    if (pattern1.hasMatch(phoneNumber)) {
      return phoneNumber;
    } else if (pattern2.hasMatch(cleanedPhone)) {
      String formattedNumber =
          '+1 ${cleanedPhone.substring(0, 3)}-${cleanedPhone.substring(3, 6)}-${cleanedPhone.substring(6)}';
      return formattedNumber;
    } else {
      return 'Phone number must be of 10 digits or in a valid format (+1 123-123-1234, +1 123 123 1234, or 1234567890)';
    }
  }

  @override
  void onInit() {
    contractorsScroll.addListener(() {
      if (getAllContractorsListSearchEnable.value != true) {
        if (contractorsScroll.position.pixels ==
            contractorsScroll.position.maxScrollExtent) {
          loadMoreContractors();
        }
      }
    });
    super.onInit();
  }
}
