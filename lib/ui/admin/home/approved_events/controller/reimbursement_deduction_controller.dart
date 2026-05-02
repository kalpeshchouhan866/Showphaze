import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:dio/dio.dart' as Dio;

import '../../../../../network/model/admin_model/reimbursement_deduction_model.dart';

// Controller
class ReimbursementDeductionController extends GetxController {
  // Observable variables
  var isLoading = false.obs;
  var reimbursements = <ReimbursementModel>[].obs;
  var deductions = <DeductionModel>[].obs;
  var allContractors = <ContractorDetails>[].obs;
  var eventDetails = Rxn<EventDetails>();
  var totalCounts = Rxn<TotalCounts>();
  RxBool isDataModified = false.obs;

  // Observable for categories
  var reimbursementCategories = <String>[].obs;
  var deductionCategories = <String>[].obs;
  var reimbursementCategoriesData = <CategoryModel>[].obs;
  var deductionCategoriesData = <CategoryModel>[].obs;

  // Pagination for reimbursements
  var reimbursementPage = 1.obs;
  var isLoadingMoreReimbursements = false.obs;
  var hasMoreReimbursements = true.obs;

  // Pagination for deductions
  var deductionPage = 1.obs;
  var isLoadingMoreDeductions = false.obs;
  var hasMoreDeductions = true.obs;

  final int itemsPerPage = 5;

  // Update reimbursement status (Accept/Reject)
// Update reimbursement status (Accept/Reject)
  Future<bool> updateReimbursementStatus({
    required String eventId,
    required String reimbursementDeductionId,
    required String status, // "Accepted" or "Rejected"
    String? approvedAmount,
    required String categoryType,
    bool? addToClientInvoice,
    String? rejectReason,
  }) async {
    try {
      CustomWidgets.showLoader();

      Map<String, dynamic> payload = {
        "reImbursementStatus": status,
        "reImbursementCategoryType": categoryType,
      };

      // Add fields based on status
      if (status == "Accepted") {
        payload["approvedAmount"] = approvedAmount;
        payload["reImburseAddInClientInvoice"] = addToClientInvoice;
      } else if (status == "Rejected" && rejectReason != null) {
        payload["rejectReason"] = rejectReason;
      }

      final response = await DioClient().put(
        "${ApiUrls.updateReimbursementDeduction}?eventId=$eventId&reimbursementDeductionId=$reimbursementDeductionId",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        CustomWidgets.successSnackBar(
          content: data['message'] ?? 'Reimbursement updated successfully',
        );

        // Refresh the list
        await fetchReimbursementsAndDeductions(
          eventId: eventId,
          hideLoader: true,
        );

        log('Successfully updated reimbursement status to $status');
        return true;
      } else {
        CustomWidgets.errorSnackBar(
          content: 'Failed to update reimbursement',
        );
        return false;
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error updating reimbursement: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  Future<bool> deleteCategory({
    required String categoryId,
    required String type,
  }) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().put(
        "${ApiUrls.deleteReimbursementDeductionCategory}?id=$categoryId",
        {},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Category deleted successfully',
          );

          // Refresh categories list
          await fetchCategories(type: type);

          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to delete category',
          );
          return false;
        }
      }
      return false;
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error deleting category: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  // Delete reimbursement or deduction
  Future<bool> deleteReimbursementDeduction({
    required String id,
    required String eventId,
  }) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().put(
        ApiUrls.deleteReimbursementDeduction,
        {
          "ids": [
            {"id": id}
          ]
        },
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Deleted successfully',
          );

          // Refresh the list
          await fetchReimbursementsAndDeductions(
            eventId: eventId,
            hideLoader: true,
          );

          log('Successfully deleted');
          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to delete',
          );
          return false;
        }
      }
      return false;
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error deleting: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  // Fetch reimbursement/deduction categories
  Future<void> fetchCategories({required String type}) async {
    try {
      final response = await DioClient().get(
        "${ApiUrls.getReimbursementDeductionCategories}?type=$type",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          List<CategoryModel> categoriesData = [];
          List<String> categoryNames = [];

          for (var item in data['data']) {
            if (type == 'reimbursement') {
              final categoryName = item['reImbursementCategoryType'] ?? '';
              categoriesData.add(CategoryModel(
                id: item['_id'] ?? '',
                name: categoryName,
              ));
              categoryNames.add(categoryName);
            } else if (type == 'deduction') {
              final categoryName = item['deductionCategoryType'] ?? '';
              categoriesData.add(CategoryModel(
                id: item['_id'] ?? '',
                name: categoryName,
              ));
              categoryNames.add(categoryName);
            }
          }

          if (type == 'reimbursement') {
            reimbursementCategoriesData.value = categoriesData;
            reimbursementCategories.value = categoryNames;
          } else if (type == 'deduction') {
            deductionCategoriesData.value = categoriesData;
            deductionCategories.value = categoryNames;
          }

          log('Successfully fetched $type categories: ${categoriesData.length} items');
        }
      }
    } catch (e, stackTrace) {
      log('Error fetching categories: $e\n$stackTrace');
    }
  }

  // Add reimbursement by admin
  Future<bool> addReimbursementByAdmin({
    required String eventId,
    required String contractorId,
    required String reimbursementType,
    required String expanseDate,
    required String claimAmount,
    required String approvedAmount,
    required String reimbursementCategoryType,
    required bool reimburseAddInClientInvoice,
    String? positionId,
    String? explanation,
    String? gearDescription,
    String? notes,
    List<File>? images,
    bool? isLinkToContractor,
    bool? isReimbursementAttachedToPosition,
  }) async {
    try {
      Dio.FormData formData = Dio.FormData.fromMap({
        if (images != null && images.isNotEmpty)
          "files": [
            ...images.map(
              (image) => Dio.MultipartFile.fromFileSync(
                image.path,
                filename: image.path.split('/').last,
              ),
            )
          ],
        'reImbursementType': reimbursementType,
        'expanseDate': expanseDate,
        'claimAmount': claimAmount,
        if (explanation != null && explanation.isNotEmpty)
          'explanation': explanation,
        if (gearDescription != null && gearDescription.isNotEmpty)
          'gearDescription': gearDescription,
        'reImbursementCategoryType': reimbursementCategoryType,
        'categoryType': reimbursementCategoryType,
        'notes': notes ?? '',
        'type': 'reimbursement',
        'reImburseAddInClientInvoice': reimburseAddInClientInvoice,
        'reImbursementStatus': 'Accepted',
        'approvedAmount': approvedAmount,
        if (positionId != null && positionId.isNotEmpty)
          'positionId': positionId,
        if (isLinkToContractor != null)
          'isLinkToContractor': isLinkToContractor,
        if (isReimbursementAttachedToPosition != null)
          'isReimbursementAttachedToPosition':
              isReimbursementAttachedToPosition,
      });

      CustomWidgets.showLoader();
      print(formData);

      String url;

      if (contractorId.isNotEmpty) {
        url =
            "${ApiUrls.reimbursementAddedByAdmin}?eventId=$eventId&contractorId=$contractorId";
      } else {
        url = "${ApiUrls.reimbursementAddedByAdmin}?eventId=$eventId";
      }
      print(url);

      final response = await DioClient().putMultipart(
        url,
        formData,
      );

      CustomWidgets.hideLoader();

      if (response != null) {
        final data = response.data;

        if (data['success'] == true) {
          isDataModified.value = true;
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Reimbursement added successfully',
          );

          // Refresh the list
          await fetchReimbursementsAndDeductions(
            eventId: eventId,
            hideLoader: true,
          );

          log('Successfully added reimbursement');
          return true; // Return success
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add reimbursement',
          );
          return false;
        }
      }
      return false;
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding reimbursement: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  // Add deduction by admin
  Future<bool> addDeductionByAdmin({
    required String eventId,
    required String contractorId,
    required String deductionCategoryType,
    required String deductionAmount,
    required bool deductionFromClientInvoice,
    required String deductionDate, // Add this parameter
    String? positionId,
    String? deductionNotes,
    bool? isLinkToContractor,
    bool? isDeductionAttachedToPosition,
  }) async {
    try {
      Map<String, dynamic> formData = {
        'deductionCategoryType': deductionCategoryType,
        'deductionAmount': deductionAmount,
        'deductionNotes': deductionNotes ?? '',
        'type': 'deduction',
        'deductionFromClientInvoice': deductionFromClientInvoice,
        'deductionDate': deductionDate, // Add this
        if (positionId != null && positionId.isNotEmpty)
          'positionId': positionId,
        if (isLinkToContractor != null)
          'isLinkToContractor': isLinkToContractor,
        if (isDeductionAttachedToPosition != null)
          'isDeductionAttachedToPosition': isDeductionAttachedToPosition,
      };

      CustomWidgets.showLoader();

      String url;

      if (contractorId.isNotEmpty) {
        url =
            "${ApiUrls.reimbursementAddedByAdmin}?eventId=$eventId&contractorId=$contractorId";
      } else {
        url = "${ApiUrls.reimbursementAddedByAdmin}?eventId=$eventId";
      }

      final response = await DioClient().put(
        url,
        formData,
      );

      CustomWidgets.hideLoader();

      if (response != null) {
        final data = response.data;

        if (data['success'] == true) {
          isDataModified.value = true;
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Deduction added successfully',
          );

          // Refresh the list
          await fetchReimbursementsAndDeductions(
            eventId: eventId,
            hideLoader: true,
          );

          log('Successfully added deduction');
          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add deduction',
          );
          return false;
        }
      }
      return false;
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding deduction: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  Future<List<ReimbursementModel>> fetchReimbursementsForPosition({
    required String eventId,
    required String positionId,
    String? contractorId,
  }) async {
    try {
      // First fetch all reimbursements for the event
      await fetchReimbursementsAndDeductions(
        eventId: eventId,
        hideLoader: true,
      );

      // Filter reimbursements by positionId
      if (contractorId != null) {
        final positionReimbursements = reimbursements
            .where((r) => r.contractorId == contractorId)
            .toList();
        log('Found ${positionReimbursements.length} reimbursements for position: $positionId');
        return positionReimbursements;
      } else {
        final positionReimbursements =
            reimbursements.where((r) => r.positionId == positionId).toList();
        log('Found ${positionReimbursements.length} reimbursements for position: $positionId');
        return positionReimbursements;
      }
    } catch (e, stackTrace) {
      log('Error fetching reimbursements for position: $e\n$stackTrace');
      return [];
    }
  }

  // Fetch reimbursements and deductions for an event
  Future<void> fetchReimbursementsAndDeductions({
    required String eventId,
    bool hideLoader = false,
  }) async {
    if (!hideLoader) {
      isLoading.value = true;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
    }

    try {
      final response = await DioClient().get(
        "${ApiUrls.getReimbursementDeductionsForEvent}?eventId=$eventId",
      );

      if (response != null && response.statusCode == 200) {
        final data = ReimbursementDeductionResponse.fromJson(response.data);

        if (data.success) {
          // Store all data
          eventDetails.value = data.eventDetails;
          allContractors.value = data.allContractorsDetails;
          totalCounts.value = data.totalCounts;

          // Store full data for pagination
          _allReimbursements = data.reimbursements;
          _allDeductions = data.deductions;

          // Load initial items - SHOW ALL instead of limiting to itemsPerPage
          reimbursements.clear();
          reimbursements
              .addAll(data.reimbursements); // Load ALL items initially
          hasMoreReimbursements.value = false; // No pagination needed

          deductions.clear();
          deductions.addAll(data.deductions); // Load ALL items initially
          hasMoreDeductions.value = false; // No pagination needed

          log('Successfully fetched reimbursements and deductions for event: $eventId');
        } else {
          CustomWidgets.errorSnackBar(content: data.message);
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: "Failed to fetch reimbursements and deductions");
      }
    } catch (e, stackTrace) {
      log('Error fetching reimbursements and deductions: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
    } finally {
      if (!hideLoader) {
        isLoading.value = false;
      } else {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          CustomWidgets.hideLoader();
        });
      }

      // isLoading.value = false;
      // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      //   CustomWidgets.hideLoader();
      // });
    }
  }

  // Store all data for pagination
  List<ReimbursementModel> _allReimbursements = [];
  List<DeductionModel> _allDeductions = [];

  // Load more reimbursements
  Future<void> loadMoreReimbursements() async {
    if (isLoadingMoreReimbursements.value || !hasMoreReimbursements.value) {
      return;
    }

    isLoadingMoreReimbursements.value = true;

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));

      final startIndex = reimbursementPage.value * itemsPerPage;
      final endIndex = startIndex + itemsPerPage;

      if (startIndex < _allReimbursements.length) {
        final moreItems =
            _allReimbursements.skip(startIndex).take(itemsPerPage).toList();

        reimbursements.addAll(moreItems);
        reimbursementPage.value++;

        hasMoreReimbursements.value = endIndex < _allReimbursements.length;
      } else {
        hasMoreReimbursements.value = false;
      }
    } catch (e) {
      log('Error loading more reimbursements: $e');
    } finally {
      isLoadingMoreReimbursements.value = false;
    }
  }

  // Load more deductions
  Future<void> loadMoreDeductions() async {
    if (isLoadingMoreDeductions.value || !hasMoreDeductions.value) {
      return;
    }

    isLoadingMoreDeductions.value = true;

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));

      final startIndex = deductionPage.value * itemsPerPage;
      final endIndex = startIndex + itemsPerPage;

      if (startIndex < _allDeductions.length) {
        final moreItems =
            _allDeductions.skip(startIndex).take(itemsPerPage).toList();

        deductions.addAll(moreItems);
        deductionPage.value++;

        hasMoreDeductions.value = endIndex < _allDeductions.length;
      } else {
        hasMoreDeductions.value = false;
      }
    } catch (e) {
      log('Error loading more deductions: $e');
    } finally {
      isLoadingMoreDeductions.value = false;
    }
  }

  // Get contractor name by ID
  String getContractorName(String contractorId) {
    final contractor = allContractors.firstWhereOrNull(
      (c) => c.id == contractorId,
    );
    if (contractor == null) return 'N/A';
    return "${contractor.name}${contractor.profileId != null ? ' (${contractor.profileId})' : ''}";
  }

  // Reset pagination
  void resetPagination() {
    reimbursementPage.value = 1;
    deductionPage.value = 1;
    hasMoreReimbursements.value = true;
    hasMoreDeductions.value = true;
  }

  @override
  void onClose() {
    reimbursements.clear();
    deductions.clear();
    allContractors.clear();
    super.onClose();
  }
}
