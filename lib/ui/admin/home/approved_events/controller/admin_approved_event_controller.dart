import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/assign_contractors_of_opportunity.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/invoice_submitted_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/network/model/reimbursement_amount_model.dart';
import 'package:showphaze/network/model/repoted_issues_admin_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/freelance_ec/controller/freelance_events_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../../network/model/admin_model/non_taxable_charge_model.dart';
import '../../../../../network/model/admin_model/reimbursement_deduction_model.dart'
    show CategoryModel;
import '../../../../../utils/calculator.dart';

class AdminApprovedEventController extends GetxController
    with GetTickerProviderStateMixin {
  // var nonTaxableCharges = <NonTaxableChargeModel>[].obs;
  // var isNonTaxableChargesLoading = false.obs;
  // RxBool isDataModified = false.obs;

  // var nonTaxableCategories = <String>[].obs;
  // var nonTaxableCategoriesData = <CategoryModel>[].obs;
  var isLoading = false.obs;
  var isContractorLoading = false.obs;
  var isAllContractor = true.obs;
  final selectedInvoiceType = "perPosition".obs;
  final estimatepoNumberController = TextEditingController();

  var halfDayPriceIncrementAmount = 3.0.obs;

  var isHourlyRate = false.obs;
  var isSOWPOPerCAState = false.obs;

  var reportedIssuesList = <ReportedIssuesAdmin>[].obs;
  RxString contractorName = "".obs;
  var dataModel = ReportedIssueAdminModel().obs;
  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;
  var invoiceGeneratedConfigureModel = ConfiguredEstimate().obs;

  var isHalfDay = false.obs;

  var reimbursementAmountList = <ReimbursementAmount>[].obs;
  var selectedConfigIndex = 0.obs;
  var selectedInvoiceConfigIndex = 0.obs;
  Configuration? get currentConfig {
    final configs = submittedConfiguredEstimateModel.value.configurations;
    final index = selectedConfigIndex.value;

    if (configs != null &&
        configs.isNotEmpty &&
        index >= 0 &&
        index < configs.length) {
      return configs[index];
    }
    return null;
  }

  Configuration? get currentInvoiceConfig => invoiceGeneratedConfigureModel
      .value.configurations?[selectedInvoiceConfigIndex.value];
  TabController? configuredEstimateTabController;
  late TabController configuredInvoiceTabController;

  var isHalfDayPriceIncrement = false.obs;
  final buildYourEventController = Get.put(BuildYourEventController());

  var contractorsOfOpportunityList = <AssignContractorsOfOpportunity>[].obs;
  var assignedContractorsOfPositionsList = <ContractorDetails>[].obs;
  var assignedContractorsCombineList = <AssignContractorsOfOpportunity>[].obs;
  var getAllContractorsList = <Contractor>[].obs;
  var getSearchContractorsList = <Contractor>[].obs;
  var holdDownBookingList = <HoldDownAndScheduleContractor>[].obs;
  var alreadyAssignedList = <HoldDownAndScheduleContractor>[].obs;
  var scheduledConflictList = <HoldDownAndScheduleContractor>[].obs;
  var reimbursementAttached = <HoldDownAndScheduleContractor>[].obs;
  var reimbursementAttachedToContractorsList =
      <HoldDownAndScheduleContractor>[].obs;
  var backupConflictContractorsList = <HoldDownAndScheduleContractor>[].obs;
  var restrictedContractorsList = <HoldDownAndScheduleContractor>[].obs;
  var warningContractor = <WarningContractor>[].obs;
  var selectedContractor = "".obs;
  TextEditingController responseController = TextEditingController();
  // SubmittedEventsController submittedEventsController =
  //     Get.put(SubmittedEventsController());
  // AdminApprovedEventAndPositionsController submittedEventsController =
  //     Get.put(AdminApprovedEventAndPositionsController());
  hitGetReportedIssuesApi(
      String sessionId, String positionId, String contractorId) async {
    isLoading.value = true;
    await DioClient()
        .get(
            "${ApiUrls.getReportedIssueByContractorId}?sessionId=$sessionId&positionId=$positionId&contractorId=$contractorId")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = SingleResponse<ReportedIssueAdminModel>.fromJson(
          value.data,
          (json) => ReportedIssueAdminModel.fromJson(json),
        );
        if (response.success ?? false) {
          contractorName.value = response.data!.contractorName ?? "";
          reportedIssuesList.value = response.data?.reportedIssues ?? [];
          dataModel.value = response.data ?? ReportedIssueAdminModel();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitResponseIssue(sessionId, contractorId, positionId) async {
    if (responseController.text.toString().isEmpty) {
      return;
    }
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var map = {
      "contractorId": contractorId ?? "",
      "adminId": userModel.id ?? "",
      "adminResponse": responseController.text.trim()
    };
    // print("${ApiUrls.addIssues}?sessionId=$sessionId&positionId=$positionId");
    print("positionId $positionId");
    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.addIssues}?sessionId=$sessionId&positionId=$positionId",
            map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.statusCode == 200) {
          Get.back();
          //   CustomWidgets.successSnackBar(
          //       content: "Issue Reported");
        }
      }
    });
  }

  toggleContractoInitials(String? eventId,
      {bool? showContractorInitials}) async {
    await DioClient().patch(
      "${ApiUrls.toggleContractorsInitials}/${eventId ?? ""}",
      {"showContractorInitials": showContractorInitials},
    ).then((value) async {
      if (value != null && value.statusCode == 200) {
        // Add Delete Log
        // UserModel userModel =
        //     Get.find<Storage>().restoreUserData();
        // await DioClient().put("${ApiUrls.addLog}/${event.sId}", {
        //   "actionById": userModel.id,
        //   "description": "${event.eventName} event is approved.",
        // });

        //  submittedEventsController.newRequestList.removeAt(index);
        // Optionally, refetch session data if needed
      }
    });
  }

  void updateTabIndex(int index) {
    selectedConfigIndex.value = index;
    // Add any additional logic needed when changing tabs
  }

  void updateConfiguration({
    required String eventId,
    required Configuration config,
    required String newName,
    required List<String> newSessionIds,
    required bool isFromEditConfig,
  }) {
    config.estimateName = newName;
    config.sessionId = newSessionIds;

    if (isFromEditConfig) {
      editConfigEstimate(
          estimateName: newName,
          sessionIds: newSessionIds,
          eventId: eventId,
          configurationId: config.id ?? "");
    }
    update();
  }

  void deleteConfiguration(
      {required Configuration config, required String eventId}) {
    deleteConfigEstimate(
        eventId: eventId, configurationId: config.id ?? "", config: config);
    update();
  }

  void initializeTabController() {
    configuredEstimateTabController = TabController(
      length:
          submittedConfiguredEstimateModel.value.configurations?.length ?? 0,
      vsync: this,
      initialIndex: selectedConfigIndex.value,
    );
    configuredEstimateTabController?.addListener(() {
      if (configuredEstimateTabController!.indexIsChanging) {
        updateTabIndex(configuredEstimateTabController!.index);
      }
      final poNumber = currentConfig?.PONumber ?? "";
      estimatepoNumberController.text = poNumber;
    });
  }

  void refreshTabController() {
    configuredEstimateTabController?.dispose();
    configuredEstimateTabController = TabController(
      length:
          submittedConfiguredEstimateModel.value.configurations?.length ?? 0,
      vsync: this,
      initialIndex: selectedConfigIndex.value >
              (submittedConfiguredEstimateModel.value.configurations?.length ??
                      0) -
                  1
          ? 0
          : selectedConfigIndex.value,
    );
    update(); // Notify UI to rebuild
  }

  Color getTabColor(Configuration config) {
    if ((config.isEstimateApproved ?? false) &&
        (config.isEstimateSubmitted ?? false)) {
      return darkGreen;
    }
    if (config.isEstimateSubmitted ?? false) return yelloShade.withOpacity(0.8);
    return pinkColor;
  }

//   Future<void> fetchNonTaxableCharges({
//     required String eventId,
//     bool showLoader = true,
//   }) async {
//     if (showLoader) {
//       // isNonTaxableChargesLoading.value = true;
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.showLoader();
//       });
//     }

//     try {
//       final response = await DioClient().get(
//         "${ApiUrls.getReimbursementDeductionsForEvent}?eventId=$eventId",
//       );

//       if (response != null && response.statusCode == 200) {
//         final data = response.data;

//         if (data['success'] == true) {
//           List<NonTaxableChargeModel> charges = [];

//           if (data['nonTaxableCharges'] != null) {
//             for (var item in data['nonTaxableCharges']) {
//               charges.add(NonTaxableChargeModel.fromJson(item));
//             }
//           }

//           nonTaxableCharges.value = charges;
//           log('Successfully fetched ${charges.length} non-taxable charges');
//         }
//       }
//     } catch (e, stackTrace) {
//       log('Error fetching non-taxable charges: $e\n$stackTrace');
//     } finally {
//       // isNonTaxableChargesLoading.value = false;
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.hideLoader();
//       });
//     }
//   }

//   Future<bool> addNonTaxableCharge({
//     required String eventId,
//     String? contractorId,
//     required String categoryType,
//     required String date,
//     required String amount,
//     required String notes,
//   }) async {
//     try {
//       CustomWidgets.showLoader();

//       Map<String, dynamic> payload = {
//         'nonTaxableCategoryType': categoryType,
//         'nonTaxableDate': date,
//         'nonTaxableAmount': amount,
//         'nonTaxableNotes': notes,
//         'deductionFromClientInvoice': false,
//       };

//       String url;
//       if (contractorId != null && contractorId.isNotEmpty) {
//         url =
//             "${ApiUrls.nonTaxableChargesAddedByAdmin}?eventId=$eventId&contractorId=$contractorId";
//       } else {
//         url = "${ApiUrls.nonTaxableChargesAddedByAdmin}?eventId=$eventId";
//       }

//       final response = await DioClient().put(url, payload);

//       CustomWidgets.hideLoader();
//       isDataModified.value = false;

//       if (response != null) {
//         final data = response.data;

//         if (data['success'] == true) {
//           CustomWidgets.successSnackBar(
//             content: data['message'] ?? 'Non-taxable charge added successfully',
//           );

//           // Refresh the list
//           await fetchNonTaxableCharges(
//             eventId: eventId,
//             showLoader: true,
//           );

//           log('Successfully added non-taxable charge');
//           return true;
//         } else {
//           CustomWidgets.errorSnackBar(
//             content: data['message'] ?? 'Failed to add non-taxable charge',
//           );
//           return false;
//         }
//       }
//       return false;
//     } catch (e, stackTrace) {
//       CustomWidgets.hideLoader();
//       log('Error adding non-taxable charge: $e\n$stackTrace');
//       CustomWidgets.errorSnackBar(
//         content: "Error: ${e.toString()}",
//       );
//       return false;
//     }
//   }

// // Delete non-taxable charge
//   Future<bool> deleteNonTaxableCharge({
//     required String chargeId,
//     required String eventId,
//   }) async {
//     try {
//       CustomWidgets.showLoader();

//       final response = await DioClient().put(
//         ApiUrls.deleteReimbursementDeduction,
//         {
//           "ids": [
//             {"id": chargeId}
//           ]
//         },
//       );

//       CustomWidgets.hideLoader();
//       isDataModified.value = false;

//       if (response != null && response.statusCode == 200) {
//         final data = response.data;

//         if (data['success'] == true) {
//           CustomWidgets.successSnackBar(
//             content: data['message'] ?? 'Deleted successfully',
//           );

//           // Refresh the list
//           await fetchNonTaxableCharges(
//             eventId: eventId,
//             showLoader: true,
//           );

//           log('Successfully deleted non-taxable charge');
//           return true;
//         } else {
//           CustomWidgets.errorSnackBar(
//             content: data['message'] ?? 'Failed to delete',
//           );
//           return false;
//         }
//       }
//       return false;
//     } catch (e, stackTrace) {
//       CustomWidgets.hideLoader();
//       log('Error deleting non-taxable charge: $e\n$stackTrace');
//       CustomWidgets.errorSnackBar(
//         content: "Error: ${e.toString()}",
//       );
//       return false;
//     }
//   }

//   Future<void> fetchNonTaxableCategories() async {
//     try {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.showLoader();
//       });

//       final response = await DioClient().get(
//         "${ApiUrls.getReimbursementDeductionCategories}?type=non-taxable-charges",
//       );

//       if (response != null && response.statusCode == 200) {
//         final data = response.data;

//         if (data['success'] == true) {
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             CustomWidgets.hideLoader();
//           });
//           List<CategoryModel> categoriesData = [];
//           List<String> categoryNames = [];

//           for (var item in data['data']) {
//             final categoryName = item['nonTaxableCategoryType'] ?? '';
//             if (categoryName.isNotEmpty) {
//               categoriesData.add(CategoryModel(
//                 id: item['_id'] ?? '',
//                 name: categoryName,
//               ));
//               categoryNames.add(categoryName);
//             }
//           }

//           nonTaxableCategoriesData.value = categoriesData;
//           nonTaxableCategories.value = categoryNames;

//           log('Successfully fetched non-taxable categories: ${categoriesData.length} items');
//         }
//       }
//     } catch (e, stackTrace) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.hideLoader();
//       });
//       log('Error fetching non-taxable categories: $e\n$stackTrace');
//     }
//   }

//   // Add method to delete non-taxable category
//   Future<bool> deleteNonTaxableCategory({
//     required String categoryId,
//   }) async {
//     try {
//       CustomWidgets.showLoader();

//       final response = await DioClient().put(
//         "${ApiUrls.deleteReimbursementDeductionCategory}?id=$categoryId",
//         {},
//       );

//       CustomWidgets.hideLoader();

//       if (response != null && response.statusCode == 200) {
//         final data = response.data;

//         if (data['success'] == true) {
//           CustomWidgets.successSnackBar(
//             content: data['message'] ?? 'Category deleted successfully',
//           );

//           // Refresh categories list
//           await fetchNonTaxableCategories();

//           return true;
//         } else {
//           CustomWidgets.errorSnackBar(
//             content: data['message'] ?? 'Failed to delete category',
//           );
//           return false;
//         }
//       }
//       return false;
//     } catch (e, stackTrace) {
//       CustomWidgets.hideLoader();
//       log('Error deleting non-taxable category: $e\n$stackTrace');
//       CustomWidgets.errorSnackBar(
//         content: "Error: ${e.toString()}",
//       );
//       return false;
//     }
//   }

  Future<void> createEstimate({
    required String eventId,
    required String estimateName,
    required List<String> sessionIds,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addConfiguredEstimate}?eventId=$eventId",
      {
        "estimateName": estimateName,
        "sessionIds": sessionIds,
      },
    ).then((value) async {
      Get.back();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        CustomWidgets.successSnackBar(content: value?.data['message']);
        Future.delayed(const Duration(milliseconds: 700), () {});

        // Refresh the configured estimates list after creating a new estimate

        Get.back();

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        refreshTabController();
        // });

        update();
      }
    });
  }

  Future<void> editConfigEstimate({
    required String eventId,
    required String configurationId,
    required String estimateName,
    required List<String> sessionIds,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.editConfiguredEstimate}?eventId=$eventId&configurationId=$configurationId",
      {
        "estimateName": estimateName,
        "sessionIds": sessionIds,
      },
    ).then((value) async {
      Get.back();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        // Refresh the configured estimates list after creating a new estimate
        CustomWidgets.successSnackBar(content: value?.data['message']);
        Future.delayed(const Duration(milliseconds: 700), () {});

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        Get.back();
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        refreshTabController();
        // });

        update();
      }
    });
  }

  Future<void> deleteConfigEstimate({
    required String eventId,
    required String configurationId,
    required Configuration config,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.deleteConfiguredEstimate}?eventId=$eventId&configurationId=$configurationId",
      {},
    ).then((value) async {
      Get.back();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        CustomWidgets.successSnackBar(content: value?.data['message']);

        Future.delayed(const Duration(milliseconds: 700), () {});

        // Refresh the configured estimates list after creating a new estimate
        submittedConfiguredEstimateModel.value.configurations?.remove(config);
        refreshTabController();
        updateConfiguration(
            eventId: eventId ?? "",
            config: config,
            newName: config.estimateName ?? "",
            newSessionIds: config.sessionId ?? [],
            isFromEditConfig: false);
        submittedConfiguredEstimateModel.refresh();
        update();
        Get.back();

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        // });

        update();
      }
    });
  }

  Future<void> updateConfiguredEstimateSubmission(
      {required String eventId,
      required String configurationId,
      required Configuration config,
      Map<String, dynamic>? payload}) async {
    CustomWidgets.showLoader();
    await DioClient()
        .put(
      "${ApiUrls.updateConfiguredEstimateSubmission}?eventId=$eventId&configurationId=$configurationId",
      payload,
    )
        .then((value) async {
      Get.back();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        UserModel userModel = Get.find<Storage>().restoreUserData();

        CustomWidgets.successSnackBar(content: value?.data['message']);

        Future.delayed(const Duration(milliseconds: 700), () {});

        // Extract updated data from the response
        final responseData = value?.data['data'];
        final configurationData = responseData['configuration'];
        final configNew = Configuration.fromJson(configurationData);
        final String newName = configurationData['estimateName'];
        final List<String> newSessionIds =
            List<String>.from(configurationData['sessionId']);
        final String eventIdFromResponse = responseData['eventId'];

        // Update configuration using response data
        config = configNew;
        updateConfiguration(
          eventId: eventIdFromResponse,
          config: configNew,
          newName: newName,
          newSessionIds: newSessionIds,
          isFromEditConfig: false,
        );

        // Refresh the UI and models
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        // refreshTabController();
        submittedConfiguredEstimateModel.refresh();

        await DioClient().put("${ApiUrls.addEditLog}/$eventId", {
          "actionById": userModel.id,
          "description": "Estimate generated for ${config.estimateName}",
        });
        update();
        // Get.back();
      }
    });
  }

  Future<void> updateConfigureInvoiceType(
      {required String eventId,
      required String configurationId,
      required Configuration config,
      required String invoiceType}) async {
    // CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addInvoiceType}?eventId=$eventId&configurationId=$configurationId",
      {"invoiceType": invoiceType},
    ).then((value) async {
      // Get.back();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(
            value?.data['message'] ?? "Failed to update invoiceType");
      } else {
        // CustomWidgets.successSnackBar(content: value?.data['message']);

        // Future.delayed(const Duration(milliseconds: 700), () {});

        // Extract updated data from the response
        final responseData = value?.data['data'];
        final configurationData = responseData['configuration'];
        final configNew = Configuration.fromJson(configurationData);
        final String newName = configurationData['estimateName'];
        final List<String> newSessionIds =
            List<String>.from(configurationData['sessionId']);
        final String eventIdFromResponse = responseData['eventId'];

        // Update configuration using response data
        config = configNew;
        updateConfiguration(
          eventId: eventIdFromResponse,
          config: configNew,
          newName: newName,
          newSessionIds: newSessionIds,
          isFromEditConfig: false,
        );
        selectedInvoiceType.value = invoiceType;
        // Refresh the UI and models
        await hitGetSubmittedConfiguredEstimateApi(eventId, false, true);
        // refreshTabController();
        submittedConfiguredEstimateModel.refresh();

        update();
        // Get.back();
      }
    });
  }

  hitGetSubmittedConfiguredEstimateApi(eventIds,
      [bool initialState = false, bool hideLoader = false]) async {
    if (hideLoader) {
      if (initialState) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = true;
          CustomWidgets.showLoader();
        });
      } else {
        //  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        isLoading.value = true;
        CustomWidgets.showLoader();
        // });
      }
    }

    // UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getSubmittedConfiguredEstimate}?eventId=${eventIds.toString()}")
        .then((value) {
      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<ConfiguredEstimate>.fromJson(
          value.data,
          (json) => ConfiguredEstimate.fromJson(json),
        );
        if (response.success ?? false) {
          submittedConfiguredEstimateModel.value =
              response.data ?? ConfiguredEstimate();
          // print(
          //     "Submitted Configured Estimate: ${submittedConfiguredEstimateModel.value.configurations}");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).whenComplete(CustomWidgets.hideLoader);
  }

  hitGetReimbursementAmountApi(eventIds,
      [bool initialState = false, bool hideLoader = false]) async {
    if (hideLoader) {
      if (initialState) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = true;
          CustomWidgets.showLoader();
        });
      } else {
        //  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        isLoading.value = true;
        CustomWidgets.showLoader();
        // });
      }
    }

    // UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getReimbursementAmount}?eventId=${eventIds.toString()}")
        .then((value) {
      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = ListResponse<ReimbursementAmount>.fromJson(
          value.data,
          (json) => ReimbursementAmount.fromJson(json),
        );
        if (response.success ?? false) {
          reimbursementAmountList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<bool> hitAddContractorAPi(Map<String, dynamic> payload, String eventId,
      {bool isFromFreelance = false,
      String? sessionId,
      bool isProvisional = false}) async {
    CustomWidgets.showLoader();

    return await DioClient().post(ApiUrls.addContractor, payload).then((value) {
      CustomWidgets.hideLoader();
      if (!(payload['assignToPositions'] == true &&
          value != null &&
          value.data['success'] == true)) {}
      if (value != null) {
        var responseData = value.data;
        if (responseData['success'] == true) {
          // Clear existing lists
          String? contractorId = responseData['data']?['_id'] ??
              responseData['data']?['contractorId'];
          reimbursementAttached.clear();
          reimbursementAttachedToContractorsList.clear();

          // Check for assignData object
          var assignData = responseData['assignData'];

          HoldDownAndScheduleBooking? reimbursementAttachedPositions;
          HoldDownAndScheduleBooking? reimbursementAttachedToContractors;

          // Parse reimbursement conflicts from assignData
          if (assignData != null) {
            if (assignData['reimbursementAttachedPositions'] != null &&
                assignData['reimbursementAttachedPositions']
                    is Map<String, dynamic>) {
              reimbursementAttachedPositions =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedPositions'],
              );
            }

            if (assignData['reimbursementAttachedToContractors'] != null &&
                assignData['reimbursementAttachedToContractors']
                    is Map<String, dynamic>) {
              reimbursementAttachedToContractors =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedToContractors'],
              );
            }
          }

          final hasReimbursementAttachedPositions =
              reimbursementAttachedPositions?.contractors?.isNotEmpty ?? false;

          final hasReimbursementAttachedToContractors =
              reimbursementAttachedToContractors?.contractors?.isNotEmpty ??
                  false;

          if (reimbursementAttachedPositions?.contractors != null) {
            reimbursementAttached
                .addAll(reimbursementAttachedPositions?.contractors ?? []);
          }
          if (reimbursementAttachedToContractors?.contractors != null) {
            reimbursementAttachedToContractorsList
                .addAll(reimbursementAttachedToContractors?.contractors ?? []);
          }

          if (hasReimbursementAttachedPositions ||
              hasReimbursementAttachedToContractors) {
            final List<dynamic> positions = payload['positions'] ?? [];

            final newPayload = {
              "Ids": positions.map((pos) {
                return {
                  "sessionId": pos["sessionId"],
                  "positionId": pos["positionId"],
                  "Id": pos["Id"],
                  "contractorId": contractorId, // This is critical!
                };
              }).toList(),
            };
            WidgetsBinding.instance.addPostFrameCallback((_) {
              CustomAlertDialog.showAssignContractorConflictAlert(
                  eventId: eventId,
                  onTap: () {
                    Get.back();
                    hitSendOpportunityAnywayMulPosition(
                        eventId: eventId,
                        payload: newPayload,
                        sessionId: sessionId ?? "",
                        isFromFreelance: isFromFreelance);
                  },
                  reimbursementAttachedPositions:
                      reimbursementAttachedPositions,
                  reimbursementAttachedToContractors:
                      reimbursementAttachedToContractors,
                  isOnlyWarning: false,
                  isFreelanceEC: isFromFreelance);
            });
            return true;
          }

          var message = responseData['message'] ?? "";
          CustomWidgets.successSnackBar(content: message);

          // Check if we need to auto-assign to positions
          // if (payload['assignToPositions'] == true &&
          //     responseData['data'] != null) {
          //   String? newContractorId = responseData['data']['_id'] ??
          //       responseData['data']['contractorId'];

          //   if (newContractorId != null && payload['positions'] != null) {
          //     UserModel userModel = Get.find<Storage>().restoreUserData();

          //     final assignPayload = {
          //       "Ids": (payload['positions'] as List)
          //           .map((pos) => {
          //                 "Id": pos['Id'],
          //                 "assignedBy": userModel.id,
          //                 "contractorId": newContractorId,
          //                 "positionId": pos['positionId'],
          //                 "sessionId": pos['sessionId'],
          //               })
          //           .toList(),
          //     };

          //     // Call assignment API after contractor creation
          //     hitAssignMultipleContractorsApi(eventId, assignPayload,
          //         isFromNewContractor: true);
          //     return;
          //   }
          // }
          CustomWidgets.successSnackBar(content: message);
          // Clear selections and uncheck checkboxes after successful assignment
          buildYourEventController.positionsSelection.clear();
          buildYourEventController.isAllPositionEnable.value = false;
          if (isFromFreelance) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<FreelanceEventsController>()
                  .getSessionPositionDetails(sessionId!);
            });
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .fetchSessionPositions(eventIds: eventId ?? "");
            });
          }
          return true;
        } else {
          CustomWidgets.errorSnackBar(content: responseData['message']);
          return false;
        }
      }
      return false;
    });
  }

  Future<void> hitAddProvisionalContractorApi(
      Map<String, dynamic> payload, String eventId,
      {bool isFromFreelance = false, String? sessionId}) async {
    CustomWidgets.showLoader();

    await DioClient()
        .post(ApiUrls.addProvisionalContractor, payload)
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var responseData = value.data;
        if (responseData['success'] == true) {
          String? contractorId = responseData['data']?['_id'] ??
              responseData['data']?['contractorId'];
          reimbursementAttached.clear();
          reimbursementAttachedToContractorsList.clear();

          var assignData = responseData['assignData'];

          HoldDownAndScheduleBooking? reimbursementAttachedPositions;
          HoldDownAndScheduleBooking? reimbursementAttachedToContractors;

          if (assignData != null) {
            if (assignData['reimbursementAttachedPositions'] != null &&
                assignData['reimbursementAttachedPositions']
                    is Map<String, dynamic>) {
              reimbursementAttachedPositions =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedPositions'],
              );
            }

            if (assignData['reimbursementAttachedToContractors'] != null &&
                assignData['reimbursementAttachedToContractors']
                    is Map<String, dynamic>) {
              reimbursementAttachedToContractors =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedToContractors'],
              );
            }
          }

          final hasReimbursementAttachedPositions =
              reimbursementAttachedPositions?.contractors?.isNotEmpty ?? false;

          final hasReimbursementAttachedToContractors =
              reimbursementAttachedToContractors?.contractors?.isNotEmpty ??
                  false;

          if (reimbursementAttachedPositions?.contractors != null) {
            reimbursementAttached
                .addAll(reimbursementAttachedPositions?.contractors ?? []);
          }
          if (reimbursementAttachedToContractors?.contractors != null) {
            reimbursementAttachedToContractorsList
                .addAll(reimbursementAttachedToContractors?.contractors ?? []);
          }

          if (hasReimbursementAttachedPositions ||
              hasReimbursementAttachedToContractors) {
            final List<dynamic> positions = payload['positions'] ?? [];

            final newPayload = {
              "Ids": positions.map((pos) {
                return {
                  "sessionId": pos["sessionId"],
                  "positionId": pos["positionId"],
                  "Id": pos["Id"],
                  "contractorId": contractorId,
                };
              }).toList(),
            };
            WidgetsBinding.instance.addPostFrameCallback((_) {
              CustomAlertDialog.showAssignContractorConflictAlert(
                  eventId: eventId,
                  onTap: () {
                    Get.back();
                    hitSendOpportunityAnywayMulPosition(
                        eventId: eventId,
                        payload: newPayload,
                        sessionId: sessionId ?? "",
                        isFromFreelance: isFromFreelance);
                  },
                  reimbursementAttachedPositions:
                      reimbursementAttachedPositions,
                  reimbursementAttachedToContractors:
                      reimbursementAttachedToContractors,
                  isOnlyWarning: false,
                  isFreelanceEC: isFromFreelance);
            });
            return;
          }

          var message = responseData['message'] ?? "";
          CustomWidgets.successSnackBar(content: message);
          if (isFromFreelance) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<FreelanceEventsController>()
                  .getSessionPositionDetails(sessionId!);
            });
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .fetchSessionPositions(eventIds: eventId ?? "");
            });
          }
        } else {
          CustomWidgets.errorSnackBar(content: responseData['message']);
        }
      }
    });
  }

  Future<bool> hitAddOutsourcedContractorApi(
      Map<String, dynamic> payload, String eventId,
      {bool isFromFreelance = false, String? sessionId}) async {
    try {
      var formData = {
        "firstName": payload["firstName"],
        "lastName": payload["lastName"],
        "mobile": payload["mobile"]?.replaceAll("-", ""),
        "email": payload["email"],
        "city": payload["city"],
        "state": payload["state"],
        "userRole": payload["userRole"],
        "companyName": payload["companyName"],
        "thirdPartyContractorId": payload["thirdPartyContractorId"],
        "isInviteContractor": payload['isInviteContractor'],
        "positionIds": payload['positionIds'],
        "assignToPositions": payload['assignToPositions'],
        "contractorType": payload['contractorType'],
        "sessionId": payload['sessionId'],
        "eventId": eventId,
        "positions": payload['positions'],
      };

      CustomWidgets.showLoader();

      final response =
          await DioClient().post(ApiUrls.addOutsourcedContractor, payload);

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        var responseData = response.data;
        String? contractorId = responseData['data']?['_id'] ??
            responseData['data']?['contractorId'] ??
            responseData['data']?['id'];
        if (responseData['success'] == true) {
          // Clear existing lists
          reimbursementAttached.clear();
          reimbursementAttachedToContractorsList.clear();

          // Check for assignData object
          var assignData = responseData['assignData'];

          HoldDownAndScheduleBooking? reimbursementAttachedPositions;
          HoldDownAndScheduleBooking? reimbursementAttachedToContractors;

          // Parse reimbursement conflicts from assignData
          if (assignData != null) {
            if (assignData['reimbursementAttachedPositions'] != null &&
                assignData['reimbursementAttachedPositions']
                    is Map<String, dynamic>) {
              reimbursementAttachedPositions =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedPositions'],
              );
            }

            if (assignData['reimbursementAttachedToContractors'] != null &&
                assignData['reimbursementAttachedToContractors']
                    is Map<String, dynamic>) {
              reimbursementAttachedToContractors =
                  HoldDownAndScheduleBooking.fromJson(
                assignData['reimbursementAttachedToContractors'],
              );
            }
          }

          final hasReimbursementAttachedPositions =
              reimbursementAttachedPositions?.contractors?.isNotEmpty ?? false;

          final hasReimbursementAttachedToContractors =
              reimbursementAttachedToContractors?.contractors?.isNotEmpty ??
                  false;
          if (reimbursementAttachedPositions?.contractors != null) {
            reimbursementAttached
                .addAll(reimbursementAttachedPositions?.contractors ?? []);
          }
          if (reimbursementAttachedToContractors?.contractors != null) {
            reimbursementAttachedToContractorsList
                .addAll(reimbursementAttachedToContractors?.contractors ?? []);
          }
          if (hasReimbursementAttachedPositions ||
              hasReimbursementAttachedToContractors) {
            final List<dynamic> positions = payload['positions'] ?? [];

            final newPayload = {
              "Ids": positions
                  .map((pos) => {
                        "sessionId": pos["sessionId"],
                        "positionId": pos["positionId"],
                        "Id": pos["Id"],
                        "contractorId": contractorId,
                      })
                  .toList(),
            };
            CustomAlertDialog.showAssignContractorConflictAlert(
                eventId: eventId,
                onTap: () {
                  Get.back();
                  hitSendOpportunityAnywayMulPosition(
                      eventId: eventId,
                      payload: newPayload,
                      sessionId: sessionId ?? "",
                      isFromFreelance: isFromFreelance);
                },
                reimbursementAttachedPositions: reimbursementAttachedPositions,
                reimbursementAttachedToContractors:
                    reimbursementAttachedToContractors,
                isOnlyWarning: false,
                isFreelanceEC: isFromFreelance);
            return true;
          }

          CustomWidgets.successSnackBar(
              content: "Outsourced Contractor assigned successfully");
          // Clear selections and uncheck checkboxes after successful assignment
          buildYourEventController.positionsSelection.clear();
          buildYourEventController.isAllPositionEnable.value = false;
          if (isFromFreelance) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<FreelanceEventsController>()
                  .getSessionPositionDetails(sessionId!);
            });
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
              await Get.find<AdminApprovedEventAndPositionsController>()
                  .fetchSessionPositions(eventIds: eventId ?? "");
            });
          }
          return true;
        } else {
          CustomWidgets.errorSnackBar(
              content:
                  responseData['message'] ?? "Failed to assign contractor");
          return false;
        }
      } else {
        CustomWidgets.errorSnackBar(
            content:
                response?.data['message'] ?? "Failed to assign contractor");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
      return false;
    }
  }

  // Add this method to your AdminApprovedEventController class

  Future<void> hitAdd3rdPartyContractorApi(
      Map<String, dynamic> payload, String eventId) async {
    try {
      // Determine contractor type based on payload or default logic
      String contractorType = payload['contractorType'] ?? "thirdParty";

      var formData = {
        "firstName": payload["firstName"],
        "lastName": payload["lastName"],
        "mobile": payload["mobile"]?.replaceAll("-", ""),
        "email": payload["email"],
        "city": payload["city"],
        "state": payload["state"],
        "companyName": payload["companyName"],
        "thirdPartyContractorId": payload["thirdPartyContractorId"],
        "is3rdParty": true,
        "contractorType": contractorType,
        "isInviteContractor": payload['isInviteContractor'],
        "positionIds": payload['positionIds'],
        "assignToPositions": payload['assignToPositions'],
        "sessionId": payload['sessionId'],
        "eventId": eventId,
        "positions": payload['positions'],
        "CreatedBy": Get.find<Storage>().restoreUserData().id ?? "",
      };

      CustomWidgets.showLoader();

      final response = await DioClient()
          .post(ApiUrls.add3rdPartyOutSourceContractor, formData);

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        CustomWidgets.successSnackBar(
            content: "3rd Party Contractor assigned successfully");

        // Refresh the contractors lists
        hitGetContractorsOfOpportunityAPI();
        hitGetAssignedContractorsOfPositionsAPI();
      } else {
        CustomWidgets.errorSnackBar(
            content:
                response?.data['message'] ?? "Failed to assign contractor");
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
    }
  }

  Future<void> hitRemoveAssignedContractor(
      Map<String, dynamic> payload, String eventId,
      {bool? isFromFreelance = false, String sessionId = ""}) async {
    try {
      CustomWidgets.showLoader();
      await DioClient()
          .put(ApiUrls.removeAssignedContractor, payload)
          .then((value) async {
        CustomWidgets.hideLoader();
        isLoading.value = false;
        if (value != null) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            final hasContractorConflict =
                responseData['contractorReimbursementAttached'] == true &&
                    responseData['reimbursementAttachedToContractors'] != null;
            final hasConflict = responseData['reimbursementAttached'] == true &&
                responseData['reimbursementAttachedPositions'] != null;

            if (hasContractorConflict || hasConflict) {
              HoldDownAndScheduleBooking? conflict;
              HoldDownAndScheduleBooking? contractorConflict;

              if (responseData['reimbursementAttachedPositions'] != null) {
                conflict = HoldDownAndScheduleBooking.fromJson(
                  responseData['reimbursementAttachedPositions'],
                );
              }
              if (responseData['reimbursementAttachedToContractors'] != null) {
                contractorConflict = HoldDownAndScheduleBooking.fromJson(
                  responseData['reimbursementAttachedToContractors'],
                );
              }
              CustomAlertDialog.showDeleteConflictAlert(
                deletedConflict: contractorConflict,
                contractorConflict: conflict,
                btnText: "Unassign Anyway",
                onTap: () async {
                  Get.back(); // Close alert
                  CustomWidgets.showLoader();
                  final response = await DioClient()
                      .put(ApiUrls.removeAssignedContractorAnyWay, payload);
                  var responseData = response?.data;

                  var message = response?.data['message'] ?? "";
                  CustomWidgets.successSnackBar(content: message);

                  // Check if we need to auto-assign to positions
                  if (payload['assignToPositions'] == true &&
                      responseData['data'] != null) {
                    String? newContractorId = responseData['data']['_id'] ??
                        responseData['data']['contractorId'];

                    if (newContractorId != null &&
                        payload['positions'] != null) {
                      UserModel userModel =
                          Get.find<Storage>().restoreUserData();

                      final assignPayload = {
                        "Ids": (payload['positions'] as List)
                            .map((pos) => {
                                  "Id": pos['Id'],
                                  "assignedBy": userModel.id,
                                  "contractorId": newContractorId,
                                  "positionId": pos['positionId'],
                                  "sessionId": pos['sessionId'],
                                })
                            .toList(),
                      };

                      // Call assignment API after contractor creation
                      hitAssignMultipleContractorsApi(eventId, assignPayload,
                          isFromNewContractor: true,
                          isFromFreelance: isFromFreelance!);
                      return;
                    }
                  }
                  // Show success message only if not auto-assigning
                  CustomWidgets.successSnackBar(content: message);
                  // Clear selections and uncheck checkboxes after successful unassignment
                  buildYourEventController.positionsSelection.clear();
                  buildYourEventController.isAllPositionEnable.value = false;
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    if (isFromFreelance!) {
                      await Get.find<FreelanceEventsController>()
                          .getSessionPositionDetails(sessionId);
                    } else {
                      await Get.find<AdminApprovedEventAndPositionsController>()
                          .hitGetActionRequiredDetailApi(eventId,
                              isEventsTab: true);
                      await Get.find<AdminApprovedEventAndPositionsController>()
                          .fetchSessionPositions(eventIds: eventId ?? "");
                    }
                  });
                },
              );
              return;
            }
            var message = responseData['message'] ?? "";
            CustomWidgets.successSnackBar(content: message);

            // Check if we need to auto-assign to positions
            if (payload['assignToPositions'] == true &&
                responseData['data'] != null) {
              String? newContractorId = responseData['data']['_id'] ??
                  responseData['data']['contractorId'];

              if (newContractorId != null && payload['positions'] != null) {
                UserModel userModel = Get.find<Storage>().restoreUserData();

                final assignPayload = {
                  "Ids": (payload['positions'] as List)
                      .map((pos) => {
                            "Id": pos['Id'],
                            "assignedBy": userModel.id,
                            "contractorId": newContractorId,
                            "positionId": pos['positionId'],
                            "sessionId": pos['sessionId'],
                          })
                      .toList(),
                };

                // Call assignment API after contractor creation
                hitAssignMultipleContractorsApi(eventId, assignPayload,
                    isFromNewContractor: true,
                    isFromFreelance: isFromFreelance!);
                return;
              }
            }
// Show success message only if not auto-assigning
            CustomWidgets.successSnackBar(content: message);
            // Clear selections and uncheck checkboxes after successful unassignment
            buildYourEventController.positionsSelection.clear();
            buildYourEventController.isAllPositionEnable.value = false;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (isFromFreelance!) {
                await Get.find<FreelanceEventsController>()
                    .getSessionPositionDetails(sessionId);
              } else {
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? "");
              }
            });
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (e) {
      debugPrint("Error: ${e.toString()}");
    }
  }

  void hitGetContractorsOfOpportunityAPI() async {
    final buildYourEventController = Get.put(BuildYourEventController());
    final List<String> positionIds = buildYourEventController.positionsSelection
        .map((position) => position.sId.toString())
        .toList();
    final payload = {"positionIds": positionIds};
    CustomWidgets.showLoader();

    await DioClient()
        .post(ApiUrls.getContractorsOfOpportunity, payload)
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var responseData = value.data;
        if (responseData['success'] == true) {
          contractorsOfOpportunityList.clear();
          var response = ListResponse<AssignContractorsOfOpportunity>.fromJson(
            value.data,
            (json) => AssignContractorsOfOpportunity.fromJson(json),
          );
          contractorsOfOpportunityList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: responseData['message']);
        }
      }
    });
  }

  void hitGetAssignedContractorsOfPositionsAPI() async {
    final buildYourEventController = Get.put(BuildYourEventController());
    final List<String> positionIds = buildYourEventController.positionsSelection
        .map((position) => position.sId.toString())
        .toList();
    final payload = {"positionIds": positionIds};
    CustomWidgets.showLoader();

    await DioClient()
        .post(ApiUrls.getAssignedContractorsOfPositions, payload)
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var responseData = value.data;
        if (responseData['success'] == true) {
          assignedContractorsOfPositionsList.clear();

          List<dynamic> dataList = responseData['data'];
          List<ContractorDetails> contractors = dataList
              .map((item) =>
                  ContractorDetails.fromJson(item['contractorDetails'] ?? {}))
              .where((contractor) => contractor.id != null)
              .toList();

          assignedContractorsOfPositionsList.value = contractors;
          if (assignedContractorsOfPositionsList.isNotEmpty) {
            final firstContractor = assignedContractorsOfPositionsList.first;

            selectedContractor.value = (firstContractor.preferredName != null &&
                    firstContractor.preferredName!.isNotEmpty)
                ? "${firstContractor.preferredName!} ${firstContractor.lastName ?? ""}"
                    .trim()
                : firstContractor.name ?? "";
          } else {
            selectedContractor.value = "";
          }
        } else {
          CustomWidgets.errorSnackBar(content: responseData['message']);
        }
      }
    });
  }

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;
  ScrollController coordinatorsScroll = ScrollController();

  hitGetAllContractorsApi(
      {String? search, String? filter, bool isInitialLoad = false}) async {
    final airportFilterController = Get.find<AirportFilterController>();

    if (isInitialLoad) {
      page.value = 1;
      if (search == null) {
        getAllContractorsList.clear(); // Clear main list only if not searching
      } else {
        getSearchContractorsList.clear(); // Clear search list for new search
      }
    }

    isContractorLoading.value = true;

    final allAirports = [
      ...airportFilterController.preferredSelectedAirport,
      ...airportFilterController.otherSelectedAirport,
    ];
    final airportSet = allAirports.map((e) => e.airportName).toSet().toList();
    final encodedAirports = airportSet
        .map((name) => Uri.encodeComponent(name ?? "").replaceAll('%20', '+'))
        .join(',');

    final hasAirports = airportSet.isNotEmpty;

    // Base URL with pagination
    String url = ApiUrls.getAllContractors;
    if (search == null) {
      url += "?page=${page.value}&limit=${limit.value}";
      if (hasAirports) {
        url +=
            "&searchAirport=$encodedAirports&radius=${airportFilterController.airportRadius.value}";
      }
    } else {
      url += "?";
      if (filter != null) {
        url += "search=$search&searchBy=$filter";
      }
      if (hasAirports) {
        if (!(filter != null)) {
          url +=
              "searchAirport=$encodedAirports&radius=${airportFilterController.airportRadius.value}";
        } else {
          url +=
              "&searchAirport=$encodedAirports&radius=${airportFilterController.airportRadius.value}";
        }
      }
    }

    try {
      final value = await DioClient().get(url);
      isContractorLoading.value = false;

      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );

        if (response.success ?? false) {
          if (isInitialLoad) {
            if (search == null) {
              getAllContractorsList.clear();
            } else {
              getSearchContractorsList.clear();
            }
          }
          // Add to appropriate list based on search
          if (search == null) {
            getAllContractorsList.addAll(response.data ?? []);
          } else {
            getSearchContractorsList.clear();
            getSearchContractorsList.addAll(response.data ?? []);
          }
          totalPages.value = response.meta?.totalPages ?? 1;
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      isContractorLoading.value = false;
      print("Error fetching contractors: $e");
      CustomWidgets.errorSnackBar(content: e.toString());
    }
  }

  Future<void> loadMoreContractors() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllContractorsApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();

    coordinatorsScroll.addListener(() {
      if (coordinatorsScroll.position.pixels ==
          coordinatorsScroll.position.maxScrollExtent) {
        loadMoreContractors();
      }
    });

    // Initial data load
    // hitGetAllContractorsApi(isInitialLoad: true);
  }

  hitAssignByApi(payload, String eventId) async {
    CustomWidgets.showLoader();

    await DioClient()
        .put(
      ApiUrls.updateAssignedByV4,
      payload,
    )
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        CustomWidgets.successSnackBar(
            content: value.data["message"] ?? "User Assigned Successfully");
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
          Get.back();
          Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId);
        });
      }
    });
  }

  hitAssignMultipleContractorsApi(String eventId, payload,
      {bool isFromNewContractor = false,
      bool isFromFreelance = false,
      String sessionId = ""}) async {
    if (!isFromNewContractor) {
      CustomWidgets.showLoader();
    }
    try {
      await DioClient()
          .put("${ApiUrls.assignMultipleContractors}?eventId=$eventId", payload)
          .then((value) async {
        CustomWidgets.hideLoader();

        if (value != null) {
          var responseData = value.data;
          var message = responseData['message'] ?? "";
          var isConflict = responseData['isConflict'] ?? [];
          if (isConflict == true ||
              responseData['warnings'] != null ||
              responseData['holdDownContractors'] != null ||
              responseData['scheduledConflict'] != null ||
              responseData['reimbursementAttachedPositions'] != null ||
              responseData['reimbursementAttachedToContractors'] != null ||
              responseData['backupConflictContractors'] != null ||
              responseData['hasRestrictedContractor'] == true) {
            holdDownBookingList.clear();
            alreadyAssignedList.clear();
            scheduledConflictList.clear();
            warningContractor.clear();
            reimbursementAttached.clear();
            reimbursementAttachedToContractorsList.clear();
            backupConflictContractorsList.clear();
            restrictedContractorsList.clear();

            HoldDownAndScheduleBooking? holdDownBookingData;
            HoldDownAndScheduleBooking? alreadyAssignedData;
            HoldDownAndScheduleBooking? scheduledConflictData;
            HoldDownAndScheduleBooking? reimbursementAttachedPositions;
            HoldDownAndScheduleBooking? reimbursementAttachedToContractors;
            HoldDownAndScheduleBooking? backupConflictContractors;
            HoldDownAndScheduleBooking? restrictedContractors;
            OpportunityWarning? warningData;

            if (responseData['holdDownContractors'] != null &&
                responseData['holdDownContractors'] is Map<String, dynamic>) {
              holdDownBookingData = HoldDownAndScheduleBooking.fromJson(
                  responseData['holdDownContractors']);
            }
            if (responseData['alreadyAssigned'] != null &&
                responseData['alreadyAssigned'] is Map<String, dynamic>) {
              alreadyAssignedData = HoldDownAndScheduleBooking.fromJson(
                  responseData['alreadyAssigned']);
            }

            if (responseData['scheduledConflict'] != null &&
                responseData['scheduledConflict'] is Map<String, dynamic>) {
              scheduledConflictData = HoldDownAndScheduleBooking.fromJson(
                  responseData['scheduledConflict']);
            }

            if (responseData['reimbursementAttachedPositions'] != null &&
                responseData['reimbursementAttachedPositions']
                    is Map<String, dynamic>) {
              reimbursementAttachedPositions =
                  HoldDownAndScheduleBooking.fromJson(
                      responseData['reimbursementAttachedPositions']);
            }

            if (responseData['reimbursementAttachedToContractors'] != null &&
                responseData['reimbursementAttachedToContractors']
                    is Map<String, dynamic>) {
              reimbursementAttachedToContractors =
                  HoldDownAndScheduleBooking.fromJson(
                      responseData['reimbursementAttachedToContractors']);
            }
            if (responseData['backupConflictContractors'] != null &&
                responseData['backupConflictContractors']
                    is Map<String, dynamic>) {
              backupConflictContractors = HoldDownAndScheduleBooking.fromJson(
                  responseData['backupConflictContractors']);
            }

            if (responseData['restrictedContractors'] != null &&
                responseData['restrictedContractors'] is Map<String, dynamic>) {
              restrictedContractors = HoldDownAndScheduleBooking.fromJson(
                  responseData['restrictedContractors']);
            }

            if (responseData['warnings'] != null &&
                responseData['warnings'] is Map<String, dynamic>) {
              warningData =
                  OpportunityWarning.fromJson(responseData['warnings']);
            }

            if (holdDownBookingData?.contractors != null) {
              holdDownBookingList
                  .addAll(holdDownBookingData?.contractors ?? []);
            }
            if (alreadyAssignedData?.contractors != null) {
              alreadyAssignedList
                  .addAll(alreadyAssignedData?.contractors ?? []);
            }

            if (reimbursementAttachedPositions?.contractors != null) {
              reimbursementAttached
                  .addAll(reimbursementAttachedPositions?.contractors ?? []);
            }
            if (reimbursementAttachedToContractors?.contractors != null) {
              reimbursementAttachedToContractorsList.addAll(
                  reimbursementAttachedToContractors?.contractors ?? []);
            }
            if (backupConflictContractors?.contractors != null) {
              backupConflictContractorsList
                  .addAll(backupConflictContractors?.contractors ?? []);
            }

            if (restrictedContractors?.contractors != null) {
              restrictedContractorsList
                  .addAll(restrictedContractors?.contractors ?? []);
            }

            if (warningData?.contractors != null) {
              warningContractor.addAll(warningData?.contractors ?? []);
            }

            if (scheduledConflictData?.contractors != null) {
              scheduledConflictList
                  .addAll(scheduledConflictData?.contractors ?? []);
            }

            final hasWarning = warningData?.contractors?.isNotEmpty ?? false;
            final hasHoldDown =
                holdDownBookingData?.contractors?.isNotEmpty ?? false;
            final hasScheduleConflict =
                scheduledConflictData?.contractors?.isNotEmpty ?? false;
            bool isBothConfilct = hasHoldDown && hasScheduleConflict;

            final hasReimbursementAttachedPositions =
                reimbursementAttachedPositions?.contractors?.isNotEmpty ??
                    false;

            final hasReimbursementAttachedToContractors =
                reimbursementAttachedToContractors?.contractors?.isNotEmpty ??
                    false;
            final hasBackupConflictContractors =
                backupConflictContractors?.contractors?.isNotEmpty ?? false;

            final hasRestrictedContractors =
                restrictedContractors?.contractors?.isNotEmpty ?? false;

            // *** EXTRACT ORIGINAL PAYLOAD IDS ***
            final List<dynamic> originalIds = payload['Ids'] ?? [];

            // *** HELPER FUNCTION TO FILTER PAYLOAD BY POSITION IDS ***
            Map<String, dynamic> filterPayloadByPositionIds(
                List<String?> positionIds) {
              final filteredIds = originalIds.where((item) {
                final itemPositionId = item['Id'];
                return positionIds.contains(itemPositionId);
              }).toList();

              return {"Ids": filteredIds};
            }

            // Common callback functions
            onScheduledConflictAssignCallback(
                List<HoldDownAndScheduleContractor> conflictList) {
              Get.back();

              // Extract position IDs from conflict list
              final positionIds =
                  conflictList.map((c) => c.positionId).toList();

              // Filter original payload
              final filteredPayload = filterPayloadByPositionIds(positionIds);

              hitSendOpportunityAnywayMulPosition(
                  eventId: eventId,
                  payload: filteredPayload,
                  sessionId: sessionId,
                  isFromFreelance: isFromFreelance);
            }

            onWarningAssignCallback(List<WarningContractor> warningList) {
              Get.back();

              // Extract position IDs from warning list
              final positionIds = warningList.map((w) => w.positionId).toList();

              // Filter original payload
              final filteredPayload = filterPayloadByPositionIds(positionIds);

              hitSendOpportunityAnywayMulPosition(
                  eventId: eventId,
                  payload: filteredPayload,
                  sessionId: sessionId,
                  isFromFreelance: isFromFreelance);
            }

            onHoldDownAssignCallback(
                List<HoldDownAndScheduleContractor> holdDownList) {
              Get.back();

              // Extract position IDs from hold down list
              final positionIds =
                  holdDownList.map((h) => h.positionId).toList();

              // Filter original payload
              final filteredPayload = filterPayloadByPositionIds(positionIds);

              hitSendOpportunityAnywayMulPosition(
                  eventId: eventId,
                  payload: filteredPayload,
                  sessionId: sessionId,
                  isFromFreelance: isFromFreelance);
            }

            // Show restricted contractors popup - no "assign anyway" option, just close
            if (hasRestrictedContractors) {
              CustomAlertDialog.showRestrictedContractorAlert(
                restrictedContractors: restrictedContractors,
              );
              buildYourEventController.positionsSelection.refresh();
              return;
            }

            if (hasWarning && !hasHoldDown && !hasScheduleConflict) {
              // Only warning
              CustomAlertDialog.showAssignContractorConflictAlert(
                  eventId: eventId,
                  warning: warningData,
                  onTap: () {
                    Get.back();
                    hitSendOpportunityAnywayMulPosition(
                        eventId: eventId,
                        payload: payload,
                        sessionId: sessionId,
                        isFromFreelance: isFromFreelance);
                  },
                  onScheduledConflictAssign: onScheduledConflictAssignCallback,
                  onWarningAssign: onWarningAssignCallback,
                  onHoldDownAssign: onHoldDownAssignCallback,
                  holdDownContractors: holdDownBookingData,
                  scheduledConflict: scheduledConflictData,
                  alreadyAssigned: alreadyAssignedData,
                  reimbursementAttachedPositions:
                      reimbursementAttachedPositions,
                  backupConflictContractors: backupConflictContractors,
                  isOnlyWarning: true,
                  isBothConfilct: isBothConfilct,
                  isFreelanceEC: isFromFreelance);
              buildYourEventController.positionsSelection.refresh();
            } else if (hasHoldDown ||
                hasScheduleConflict ||
                hasReimbursementAttachedPositions ||
                hasReimbursementAttachedToContractors ||
                hasBackupConflictContractors ||
                hasWarning) {
              // Schedule conflict or hold down or warning exists
              CustomAlertDialog.showAssignContractorConflictAlert(
                  eventId: eventId,
                  warning: warningData,
                  isBothConfilct: isBothConfilct,
                  onTap: () {
                    Get.back();
                    hitSendOpportunityAnywayMulPosition(
                        eventId: eventId,
                        payload: payload,
                        sessionId: sessionId,
                        isFromFreelance: isFromFreelance);
                  },
                  onScheduledConflictAssign: onScheduledConflictAssignCallback,
                  onWarningAssign: onWarningAssignCallback,
                  onHoldDownAssign: onHoldDownAssignCallback,
                  reimbursementAttachedPositions:
                      reimbursementAttachedPositions,
                  reimbursementAttachedToContractors:
                      reimbursementAttachedToContractors,
                  holdDownContractors: holdDownBookingData,
                  alreadyAssigned: alreadyAssignedData,
                  scheduledConflict: scheduledConflictData,
                  isOnlyWarning: false,
                  backupConflictContractors: backupConflictContractors,
                  isFreelanceEC: isFromFreelance);
              buildYourEventController.positionsSelection.refresh();
            } else {
              // No conflicts or warnings
              buildYourEventController.positionsSelection.refresh();

              CustomWidgets.successSnackBar(content: message);
              // Clear selections and uncheck checkboxes after successful assignment
              buildYourEventController.positionsSelection.clear();
              buildYourEventController.isAllPositionEnable.value = false;
              if (isFromFreelance) {
                await Get.find<FreelanceEventsController>()
                    .getSessionPositionDetails(sessionId);
              } else {
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? "");
              }
            }
          } else {
            // No conflicts or warnings
            CustomWidgets.successSnackBar(content: message);
            buildYourEventController.positionsSelection.refresh();
            // Clear selections and uncheck checkboxes after successful assignment
            buildYourEventController.positionsSelection.clear();
            buildYourEventController.isAllPositionEnable.value = false;
            if (isFromFreelance) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await Get.find<FreelanceEventsController>()
                    .getSessionPositionDetails(sessionId);
              });
            } else {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? "");
              });
            }
          }
          if (isFromNewContractor) {
            final buildYourEventController =
                Get.find<BuildYourEventController>();
            buildYourEventController.positionsSelection.clear();
            buildYourEventController.isAllPositionEnable.value = false;
          }
        }
      });
    } catch (e) {
      debugPrint("Error: ${e.toString()}");
    }
  }

  void hitSendOpportunityAnywayMulPosition({
    required String eventId,
    payload,
    required String sessionId,
    required bool isFromFreelance,
  }) async {
    CustomWidgets.showLoader();

    String url = "${ApiUrls.assignMultipleContractorsAnyway}?eventId=$eventId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().put(url, payload).then((value) async {
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            CustomWidgets.successSnackBar(content: message);
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (isFromFreelance) {
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  await Get.find<FreelanceEventsController>()
                      .getSessionPositionDetails(sessionId);
                });
              } else {
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? "");
              }

              // submittedEventsController
              //     .hitGetAssignedContractorsForEventApi(eventId);

              // submittedEventsController.hitGetAssignedByApi();
              // submittedEventsController.hitGetUnsubmittedEditedPositionsApi(
              //     eventId: eventId);
              // submittedEventsController.hitGetSubmittedEstimateApi(
              //     eventId: eventId);
              // submittedEventsController.hitGetActionRequiredEventLogsApi();
              // Get.back();
            });
            buildYourEventController.positionsSelection.refresh();
            // Clear selections and uncheck checkboxes after successful assignment
            buildYourEventController.positionsSelection.clear();
            buildYourEventController.isAllPositionEnable.value = false;

            holdDownBookingList.clear();
            scheduledConflictList.clear();
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      //CustomWidgets.errorSnackBar(content: "Something went wrong.");
    }
  }

  double _calculateWorkingHours(
      String? utcTimeIn, String? utcTimeOut, String timeZone) {
    if (utcTimeIn == null || utcTimeOut == null) return 0.0;

    try {
      final localTimeIn =
          CustomWidgets.utcToTimezoneDateAndTime(utcTimeIn, timeZone);
      final localTimeOut =
          CustomWidgets.utcToTimezoneDateAndTime(utcTimeOut, timeZone);

      final timeIn = DateTime.parse(localTimeIn);
      final timeOut = DateTime.parse(localTimeOut);

      return timeOut.difference(timeIn).inMinutes / 60.0;
    } catch (e) {
      print('Error calculating working hours: $e');
      return 0.0;
    }
  }

  Future<void> updatePositionTermsForHalfDay({
    required String eventId,
    required List<SessionData> sessionData,
    required AdminApprovedEventAndPositionsController controller,
    required Map<String, dynamic> termsData,
    required String eventTimeZone,
  }) async {
    List<Map<String, dynamic>> positionTermsPayload = [];

    // Iterate through all sessions and positions
    sessionData.forEach((session) {
      final positions = controller.sessionPositions[session.sId] ?? [];

      for (var position in positions) {
        // Calculate hours for this position
        double hours;
        if (position.timeIn == "TBD" || position.timeOut == "TBD") {
          hours = position.numberOfHours?.toDouble() ?? 0.0;
        } else {
          hours = _calculateWorkingHours(
              position.timeIn!, position.timeOut!, eventTimeZone);
        }

        // Build position terms payload
        positionTermsPayload.add({
          "id": position.sId,
          "timeIn": position.timeIn,
          "timeOut": position.timeOut,
          "numberOfHours": position.numberOfHours,
          "positionTerms": {
            if (position.positionTerms?.sId != null)
              "_id": position.positionTerms?.sId,
            "eventId": eventId,
            "positionId": position.sId,
            "contractorHourlyRate": termsData["contractorHourlyRate"] ?? false,
            "clientHourlyRate": termsData["clientHourlyRate"] ?? false,
            "clientHalfDayInc": termsData["clientHalfDayInc"] ?? false,
            "contractorHalfDayInc": termsData["contractorHalfDayInc"] ?? false,
            "termsForContractor":
                position.positionTerms?.termsForContractor ?? false,
            "termsForClient": position.positionTerms?.termsForClient ?? false,
            "positionTermsUpdatedBy": {
              "userId": position.positionTerms?.positionTermsUpdatedBy!.userId,
              "name": position.positionTerms?.positionTermsUpdatedBy!.name,
              "userRole":
                  position.positionTerms?.positionTermsUpdatedBy!.userRole
            },
            "positionTermsUpdatedOn":
                position.positionTerms?.positionTermsUpdatedOn,
            "__v": position.positionTerms?.iV,
            "halfDayHours": termsData["halfDayHours"] ?? 5,
            "fullDayHours": termsData["fullDayHours"] ?? 10,
            "overTimeHours": termsData["overTimeHours"] ?? 4,
          },
          "updatedContractorRate":
              position.updatedContractorRate ?? position.contractorRate,
          "positionData": {
            "contractorRate":
                position.positionData?.contractorRate ?? position.contractorRate
          },
          "session": {"_id": session.sId}
        });
        print(positionTermsPayload);
      }
    });

    if (positionTermsPayload.isNotEmpty) {
      final payload = {"positionIds": positionTermsPayload};

      await updatePositionTerms(
        eventId: eventId,
        termsMap: payload,
        updateLocalDataOnly: false, // Fetch full data after this bulk update
        isLoading:
            false, // Don't show loader since we're already in a loading state
      );
    }
  }

  Future<void> handleHalfDayPriceIncrementUpdate(bool newValue,
      {List<SessionData>? sessionData,
      eventId,
      controller,
      String? eventTimeZone}) async {
    List<Map<String, dynamic>> positionsToUpdate = [];
    final incrementAmount =
        halfDayPriceIncrementAmount.value; // Use the dynamic value

    void processPosition(PositionsDetails position) {
      double hours;

      if (position.timeIn == "TBD" || position.timeOut == "TBD") {
        hours = position.numberOfHours?.toDouble() ?? 0.0;
      } else {
        hours = _calculateWorkingHours(
            position.timeIn!, position.timeOut!, eventTimeZone ?? "");
      }

      if (newValue) {
        if (hours < 6 && !position.isHalfdayHours!.value) {
          var currentRate = position.estimateAppliedRate != 0 &&
                  position.estimateAppliedRate != null
              ? position.estimateAppliedRate
              : position.defaultRate;
          positionsToUpdate.add({
            'id': position.sId,
            'isHalfdayHours': true,
            'estimateAppliedRate':
                (currentRate ?? 0) + incrementAmount, // Use dynamic value
          });
        }
      } else {
        if (position.isHalfdayHours!.value) {
          positionsToUpdate.add({
            'id': position.sId,
            'isHalfdayHours': false,
            'estimateAppliedRate': position.defaultRate ?? 0,
          });
        }
      }
    }

    // Scan all sessions and positions
    sessionData?.forEach((session) {
      controller.sessionPositions[session.sId]?.forEach(processPosition);
    });

    if (positionsToUpdate.isNotEmpty) {
      final success = await _callUpdateApi(
          positionsToUpdate, sessionData ?? [], controller);

      if (success) {
        // Update local state only after successful API call
        // _updateLocalPositions(positionsToUpdate);
        isHalfDayPriceIncrement.value = newValue;
        // await Get.find<AdminApprovedEventAndPositionsController>()
        //     .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
        Get.find<AdminApprovedEventAndPositionsController>().calculateTotals();
      }
    } else {
      // No positions need updating but still allow toggle
      isHalfDayPriceIncrement.value = newValue;
    }
  }

  Future<void> handleHalfDayPriceIncrementUpdateSinglePosition(bool value,
      {required SessionData sessionData,
      required String? eventTimeZone,
      required String? eventId,
      required String positionId,
      controller,
      required PositionsDetails positionData}) async {
    try {
      List<Map<String, dynamic>> positionsToUpdate = [];
      final incrementAmount = halfDayPriceIncrementAmount.value;
      double hours;

      if (positionData.timeIn == "TBD" || positionData.timeOut == "TBD") {
        hours = positionData.numberOfHours?.toDouble() ?? 0.0;
      } else {
        hours = _calculateWorkingHours(
            positionData.timeIn!, positionData.timeOut!, eventTimeZone ?? "");
      }

      if (value) {
        var currentRate = positionData.estimateAppliedRate != 0 &&
                positionData.estimateAppliedRate != null
            ? positionData.estimateAppliedRate
            : positionData.defaultRate;

        if (hours > 6 && !positionData.isHalfDayManualOverride!.value) {
          positionsToUpdate.add({
            'id': positionId,
            'isHalfdayHours': value,
            "isHalfDayManualOverride": value,
            'estimateAppliedRate': (currentRate ?? 0) + incrementAmount,
          });
        } else {
          positionsToUpdate.add({
            'id': positionId,
            'isHalfdayHours': value,
            'estimateAppliedRate': (currentRate ?? 0) + incrementAmount,
          });
        }
      } else {
        var currentRate = positionData.estimateAppliedRate != 0 &&
                positionData.estimateAppliedRate != null
            ? positionData.estimateAppliedRate
            : positionData.defaultRate;
        positionsToUpdate.add({
          'id': positionData.sId,
          'isHalfdayHours': false,
          'isHalfDayManualOverride': false,
          'estimateAppliedRate':
              (currentRate ?? 0) - incrementAmount, // Keep as double
        });
      }

      if (positionsToUpdate.isNotEmpty) {
        final success = await _callSingleUpdateApi(
            positionsToUpdate, positionData, sessionData, controller);
        if (success) {
          // Simply refresh the positions from API
          await Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId ?? "");

          Get.find<AdminApprovedEventAndPositionsController>()
              .calculateTotals();
        }
      }

      update();
    } catch (e) {
      print("Error updating half-day status: $e");
    }
  }

  Future<void> handleHalfDayOverrideForSinglePosition(bool value,
      {required SessionData sessionData,
      required String? eventTimeZone,
      required String? eventId,
      required String positionId,
      controller,
      required PositionsDetails positionData}) async {
    try {
      List<Map<String, dynamic>> positionsToUpdate = [];
      // double hours;

      // if (positionData.timeIn == "TBD" || positionData.timeOut == "TBD") {
      //   hours = positionData.numberOfHours?.toDouble() ?? 0.0;
      // } else {
      //   hours = _calculateWorkingHours(
      //       positionData.timeIn!, positionData.timeOut!, eventTimeZone ?? "");
      // }

      if (value) {
        // var currentRate = positionData.estimateAppliedRate != 0 &&
        //         positionData.estimateAppliedRate != null
        //     ? positionData.estimateAppliedRate
        //     : positionData.positionData?.defaultRate;

        // if (hours > 6 && !positionData.isHalfDayManualOverride!.value) {
        positionsToUpdate.add({
          'id': positionId,
          // 'isHalfdayHours': value,
          "isHalfDayManualOverride": value,
          // 'estimateAppliedRate': (currentRate ?? 0) + 5,
        });
        // }
      } else {
        {
          positionsToUpdate.add({
            'id': positionData.sId,
            'isHalfDayManualOverride': false,
          });
        }
      }

      // Your API call logic here
      if (positionsToUpdate.isNotEmpty) {
        final success = await _callSingleUpdateApi(
            positionsToUpdate, positionData, sessionData, controller);
        if (success) {
          await Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true);
          Get.find<AdminApprovedEventAndPositionsController>()
              .calculateTotals();
        }
      }

      update();
    } catch (e) {
      print("Error updating half-day status: $e");
    }
  }

  Future<bool> _callUpdateApi(List<Map<String, dynamic>> updates,
      List<SessionData> sessionData, controller) async {
    WidgetsBinding.instance.addPostFrameCallback((timestap) {
      CustomWidgets.showLoader();
    });

    try {
      // Replace with actual API call
      final response = await DioClient()
          .patch(ApiUrls.updateHalfDayHours, {'ids': updates}).then((value) {
        if (value != null) {
          var response = ListResponse<PositionsDetails>.fromJson(
            value.data,
            (json) => PositionsDetails.fromJson(json),
          );
          Get.back();

          _updateLocalPositions(response.data ?? [], sessionData, controller);
          return true;
        } else {
          return false;
        }
      }).catchError((error) {
        print('Error: $error');
        return false;
      });
      return response;
    } catch (e) {
      print('API Error: $e');
      return false;
    }
  }

  Future<bool> _callSingleUpdateApi(
    List<Map<String, dynamic>> updates,
    PositionsDetails position,
    SessionData sessionData,
    AdminApprovedEventAndPositionsController controller,
  ) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        ApiUrls.updateHalfDayHours,
        {"ids": updates},
      );

      Get.back();

      if (response != null && response.data['success'] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      Get.back();
      log('API Error: $e');
      return false;
    }
  }

  void _updateLocalPositions(
    List<PositionsDetails> updates,
    List<SessionData>? sessionData,
    AdminApprovedEventAndPositionsController? controller,
  ) {
    // Early exit for invalid inputs
    if (sessionData == null || controller == null) return;

    for (final update in updates) {
      bool positionFound = false;
      final String posId = update.sId ?? "";

      for (final session in sessionData) {
        final List<PositionsDetails>? positions =
            controller.sessionPositions[session.sId];

        if (positions == null || positions.isEmpty) continue;

        final index = positions.indexWhere((p) => p.sId == posId);

        if (index != -1) {
          // Update half-day status
          positions[index].isHalfdayHours?.value =
              update.isHalfdayHours?.value ?? false;

          // Update applied rates
          positions[index].estimateAppliedRate = update.estimateAppliedRate;

          // Update position terms if they exist in the update
          if (update.positionTerms != null) {
            positions[index].positionTerms = update.positionTerms;
          }

          // Update CA rate if it exists
          if (update.californiaContractorRate != null) {
            positions[index].californiaContractorRate =
                update.californiaContractorRate;
          }

          // Update contractor rate if it exists
          if (update.updatedContractorRate != null) {
            positions[index].updatedContractorRate =
                update.updatedContractorRate;
          }

          // Update half-day manual override flag if it exists
          if (update.isHalfDayManualOverride != null) {
            positions[index].isHalfDayManualOverride?.value =
                update.isHalfDayManualOverride?.value ?? false;
          }

          positionFound = true;

          // Refresh UI and controllers
          controller.sessionPositions.refresh();
          controller.updateFilteredPositions(session.sId!);
          controller.update();
          break;
        }
      }

      if (!positionFound) {
        debugPrint('Position $posId not found in any session positions');
      }
    }
  }

  void _updateSingleLocalPosition(
    PositionsDetails updatedPosition,
    SessionData sessionData,
    AdminApprovedEventAndPositionsController controller,
  ) {
    final sessionId = sessionData.sId;
    if (sessionId == null) return;

    final positions = controller.sessionPositions[sessionId];
    if (positions == null) return;

    final index = positions.indexWhere((p) => p.sId == updatedPosition.sId);
    if (index != -1) {
      // Update specific fields
      positions[index].isHalfdayHours?.value =
          updatedPosition.isHalfdayHours!.value;
      positions[index].estimateAppliedRate =
          updatedPosition.estimateAppliedRate;

      // Refresh GetX observables
      controller.updateFilteredPositions(sessionId);
      controller.sessionPositions.refresh();
      controller.update();
    }
  }

  var getAllSubmittedEstimate = <EstimateData>[].obs;
  Future<bool> hitGetAllSubmittedEstimateApi(eventIds,
      [bool initialState = false, bool hideLoader = false]) async {
    if (hideLoader) {
      if (initialState) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = true;
          CustomWidgets.showLoader();
        });
      } else {
        isLoading.value = true;
        CustomWidgets.showLoader();
      }
    }

    try {
      getAllSubmittedEstimate.clear();
      final value = await DioClient().get(
        "${ApiUrls.getAllSubmittedEstimate}?eventId=${eventIds.toString()}",
      );

      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }

      if (value != null) {
        var response = ListResponse<EstimateData>.fromJson(
          value.data,
          (json) => EstimateData.fromJson(json),
        );

        if (response.success ?? false) {
          if (response.data != null) {
            // Filter list items that contain the key "estimateGeneratedAt"
            var filteredList = response.data!
                .where((item) => item.estimateGeneratedAt != null)
                .toList();

            getAllSubmittedEstimate.value = filteredList;
            return true;
          } else {
            getAllSubmittedEstimate.value = [];
            return true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          return false;
        }
      }
    } catch (e) {
      isLoading.value = false;
      if (hideLoader) CustomWidgets.hideLoader();

      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }

    return false;
  }

  var getAllGeneratedInvoices = <InvoiceSubmitted>[].obs;

  Future<bool> hitGetAllSubmittedInvoiceApi(eventIds,
      [bool initialState = false, bool hideLoader = false]) async {
    if (hideLoader) {
      if (initialState) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = true;
          CustomWidgets.showLoader();
        });
      } else {
        isLoading.value = true;
        CustomWidgets.showLoader();
      }
    }

    try {
      getAllGeneratedInvoices.clear();
      final value = await DioClient().get(
        "${ApiUrls.getAllSubmittedInvoice}?eventId=${eventIds.toString()}",
      );

      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }

      if (value != null) {
        var response = ListResponse<InvoiceSubmitted>.fromJson(
          value.data,
          (json) => InvoiceSubmitted.fromJson(json),
        );

        if (response.success ?? false) {
          if (response.data != null) {
            // Filter list items that contain the key "estimateGeneratedAt"
            var filteredList = response.data!
                .where((item) => item.invoiceGeneratedAt != null)
                .toList();

            getAllGeneratedInvoices.value = filteredList;
            return true;
          } else {
            getAllGeneratedInvoices.value = [];
            return true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          return false;
        }
      }
    } catch (e) {
      isLoading.value = false;
      if (hideLoader) CustomWidgets.hideLoader();

      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }

    return false;
  }

  Future<bool> editEstimatePONumber({
    required String configurationId,
    String? poNumber,
    String? invoicePONumber,
    String? eventId,
  }) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.editEstimatePONumber}?configurationId=$configurationId",
        {
          if (poNumber?.isNotEmpty ?? false) "PONumber": poNumber,
          if (invoicePONumber?.isNotEmpty ?? false)
            "invoicePONumber": invoicePONumber,
        },
      );
      CustomWidgets.hideLoader();
      if (response != null && response.data['success'] == true) {
        CustomWidgets.hideLoader();

        CustomWidgets.successSnackBar(
            content:
                response.data['message'] ?? "PO Number updated successfully");
        await hitGetSubmittedConfiguredEstimateApi(eventId);

        return true;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update PO Number");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }
  }

  Future<Map<String, dynamic>?> updatePositionTerms(
      {required String eventId,
      required Map<String, dynamic> termsMap,
      bool updateLocalDataOnly = false,
      PositionsDetails? updatedPosition,
      bool isLoading = true}) async {
    if (isLoading) {
      CustomWidgets.showLoader();
    }
    try {
      final response = await DioClient().put(
        "${ApiUrls.updatePositionTerms}?eventId=$eventId",
        termsMap,
      );
      if (isLoading) {
        CustomWidgets.hideLoader();
      }
      if (response != null && response.data['success'] == true) {
        if (isLoading) {
          CustomWidgets.successSnackBar(
              content:
                  response.data['message'] ?? "Terms updated successfully");
        }

        if (updateLocalDataOnly) {
          // Update local data using the response
          _updateLocalPositionTerms(response.data);
        } else {
          // Traditional flow - fetch all data again
          await Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId);
          await Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId,
                  isEventsTab: true, hideLoader: true);
        }
        return response.data;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update terms");
      }
    } catch (e) {
      if (isLoading) {
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Something went wrong: $e");
    }
  }

  // Method to update position terms locally
  void _updateLocalPositionTerms(Map<String, dynamic> response) {
    try {
      final controller = Get.find<AdminApprovedEventAndPositionsController>();
      final updatedPositionData =
          response['updatedPositionData'] as List<dynamic>? ?? [];

      for (final positionData in updatedPositionData) {
        final positionMap = positionData as Map<String, dynamic>;
        final positionId = positionMap['_id'] as String?;
        final positionTermsId =
            positionMap['positionTermsId'] as Map<String, dynamic>?;

        if (positionId == null || positionTermsId == null) continue;

        // Find the session containing this position
        String? sessionId;
        for (final entry in controller.sessionPositions.entries) {
          final positions = entry.value;
          final positionIndex =
              positions.indexWhere((p) => p.sId == positionId);

          if (positionIndex != -1) {
            sessionId = entry.key;

            // Update the position terms in the session
            final position = positions[positionIndex];
            position.positionTerms = PositionTerms.fromJson(positionTermsId);

            // Refresh data
            controller.sessionPositions.refresh();
            controller.updateFilteredPositions(sessionId);

            // Recalculate if needed
            // controller.calculateInBackground();
            break;
          }
        }

        log('Position terms updated locally for position ID: $positionId in session: $sessionId');
      }
    } catch (e) {
      log('Error updating position terms locally: $e');
    }
  }

  // Add the updateHalfDayHours method
  Future<void> updateHalfDayHours({
    required String eventId,
    required Map<String, dynamic> payload,
    bool updateLocalDataOnly = false,
    PositionsDetails? updatedPosition,
  }) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        ApiUrls.updateHalfDayHours,
        payload,
      );
      CustomWidgets.hideLoader();
      if (response != null && response.data['success'] == true) {
        CustomWidgets.successSnackBar(
            content: response.data['message'] ??
                "Half Day settings updated successfully");

        if (updateLocalDataOnly && updatedPosition != null) {
          // Update local data instead of refetching from API
          _updateLocalPositionHalfDay(
              eventId, updatedPosition, payload["ids"][0]);
        } else {
          // Traditional flow - fetch all data again
          await Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId);
          await Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ??
                "Failed to update Half Day settings");
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Something went wrong: $e");
    }
  }

  // Method to update half day settings locally
  void _updateLocalPositionHalfDay(String eventId,
      PositionsDetails updatedPosition, Map<String, dynamic> settings) {
    try {
      final controller = Get.find<AdminApprovedEventAndPositionsController>();

      // Find the session containing this position
      String? sessionId;
      for (final entry in controller.sessionPositions.entries) {
        final positions = entry.value;
        final positionIndex =
            positions.indexWhere((p) => p.sId == updatedPosition.sId);

        if (positionIndex != -1) {
          sessionId = entry.key;

          // Update the position in the session
          positions[positionIndex].isHalfdayHours?.value =
              settings["isHalfdayHours"] ?? false;
          positions[positionIndex].isHalfDayManualOverride?.value =
              settings["isHalfDayManualOverride"] ?? false;

          if (settings["estimateAppliedRate"] != null) {
            positions[positionIndex].estimateAppliedRate =
                settings["estimateAppliedRate"];
          }

          // Refresh data
          controller.sessionPositions.refresh();
          controller.updateFilteredPositions(sessionId);

          // Recalculate if needed
          // controller.calculateInBackground();
          break;
        }
      }

      log('Half day settings updated locally for position ID: ${updatedPosition.sId} in session: $sessionId');
    } catch (e) {
      log('Error updating half day settings locally: $e');
    }
  }

  Future<void> updateCaliforniaContractorRates({
    required String eventId,
    required List<SessionData> sessionData,
    required AdminApprovedEventAndPositionsController controller,
    required bool isSOWPOEnabled,
  }) async {
    try {
      List<Map<String, dynamic>> fieldsToUpdate = [];

      for (var session in sessionData) {
        final sessionId = session.sId;
        final positions = controller.sessionPositions[sessionId] ?? [];

        for (var position in positions) {
          if (position.sId != null) {
            if (!isSOWPOEnabled) {
              // Toggle OFF: set CA rate to null
              fieldsToUpdate.add({
                "id": position.sId,
                "sessionId": sessionId,
                "californiaContractorRate": null
              });
            } else {
              // Toggle ON: calculate CA rate
              final effectiveAppliedContractorRate =
                  position.updatedContractorRate ?? position.contractorRate;

              if (effectiveAppliedContractorRate != null) {
                final terms =
                    controller.newRequestDetailModel.value.eventData?.terms;
                final positionTerms = position.positionTerms;

                // Calculate time difference
                double timeDiff = 0;
                if (position.timeIn != null &&
                    position.timeOut != null &&
                    position.timeIn != "TBD" &&
                    position.timeOut != "TBD") {
                  final timeDiffData = Calculator.calculateTimeDiffNew(
                    position.timeIn!,
                    position.timeOut!,
                    position.selectOption ?? "",
                    isHalfday: position.isHalfdayHours?.value ?? false,
                    terms: terms,
                  );
                  timeDiff = timeDiffData['timeDiff'] ?? 0;
                } else if (position.numberOfHours != null) {
                  timeDiff = position.numberOfHours!.toDouble();
                }

                // Check the three conditions (OR logic)
                bool condition1ContractorHourlyRate =
                    positionTerms?.contractorHourlyRate ?? false;
                bool condition2ContractorHalfDay =
                    positionTerms?.contractorHalfDayInc ?? false;
                bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;
                bool isFullDay = position.positionData?.isFullDay ??
                    position.isFullDay ??
                    false;

                double? calculatedCARate;

                // If ANY condition is true, CA rate = applied contractor rate
                // if (contractorHourlyRateOn ||
                //     contractorHalfDayOn ||
                //     timeDiffLessThanOrEqual5) {
                //   calculatedCARate =
                //       (effectiveAppliedContractorRate as num?)?.toDouble();
                // } else {
                //   // Apply formula: (rate * 10) / 11
                //   calculatedCARate = (effectiveAppliedContractorRate * 10) / 11;
                // }
                if (condition3TimeDiffLessThanOrEqual5) {
                  // For <= 5 hours case
                  if (isFullDay &&
                      !condition1ContractorHourlyRate &&
                      !condition2ContractorHalfDay) {
                    // Default full day is true and hourly/half-day are disabled
                    calculatedCARate = (effectiveAppliedContractorRate * 10) /
                        11; // California rate
                  } else {
                    // Others: contractor rate == California rate
                    calculatedCARate =
                        (effectiveAppliedContractorRate as num?)?.toDouble();
                  }
                } else {
                  // For > 5 hours case
                  if (condition1ContractorHourlyRate ||
                      condition2ContractorHalfDay ||
                      condition3TimeDiffLessThanOrEqual5) {
                    calculatedCARate =
                        (effectiveAppliedContractorRate as num?)?.toDouble();
                  } else {
                    calculatedCARate =
                        (effectiveAppliedContractorRate * 10) / 11;
                  }
                }

                print(double.parse(calculatedCARate!.toStringAsFixed(2)));
                fieldsToUpdate.add({
                  "id": position.sId,
                  "sessionId": sessionId,
                  "californiaContractorRate":
                      double.parse(calculatedCARate.toStringAsFixed(2))
                });
              }
            }
          }
        }
      }

      if (fieldsToUpdate.isNotEmpty) {
        CustomWidgets.showLoader();
        await DioClient().put(
          "${ApiUrls.updateRateForMulPositions}?eventId=$eventId",
          {"fieldsToUpdate": fieldsToUpdate},
        );
        Get.back();

        await controller.fetchSessionPositions(eventIds: eventId);
        controller.calculateTotals();
      }
    } catch (e) {
      Get.back();
      log('Error updating California contractor rates: $e');
      CustomWidgets.errorSnackBar(content: "Failed to update CA rates");
    }
  }
}
