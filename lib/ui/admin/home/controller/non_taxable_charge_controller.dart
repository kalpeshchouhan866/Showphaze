import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/non_taxable_charge_model.dart';
import 'package:showphaze/network/model/admin_model/reimbursement_deduction_model.dart'
    show CategoryModel;
import 'package:showphaze/widgets/custom_widgets.dart';

class NonTaxableChargeController extends GetxController {
  var nonTaxableCharges = <NonTaxableChargeModel>[].obs;
  var nonTaxableCategories = <String>[].obs;
  var nonTaxableCategoriesData = <CategoryModel>[].obs;
  RxBool isDataModified = false.obs;

  Future<void> fetchNonTaxableCharges({
    required String eventId,
    bool showLoader = true,
  }) async {
    if (showLoader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });
    }

    try {
      final response = await DioClient().get(
        "${ApiUrls.getReimbursementDeductionsForEvent}?eventId=$eventId",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          List<NonTaxableChargeModel> charges = [];

          if (data['nonTaxableCharges'] != null) {
            for (var item in data['nonTaxableCharges']) {
              charges.add(NonTaxableChargeModel.fromJson(item));
            }
          }

          nonTaxableCharges.value = charges;
          log('Successfully fetched ${charges.length} non-taxable charges');
        }
      }
    } catch (e, stackTrace) {
      log('Error fetching non-taxable charges: $e\n$stackTrace');
    } finally {
      if (showLoader) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }
    }
  }

  Future<bool> addNonTaxableCharge({
    required String eventId,
    String? contractorId,
    required String categoryType,
    required String date,
    required String amount,
    required String notes,
    bool showDraftOnOpen = false,
  }) async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });

      Map<String, dynamic> payload = {
        'nonTaxableCategoryType': categoryType,
        'nonTaxableDate': date,
        'nonTaxableAmount': amount,
        'nonTaxableNotes': notes,
        'deductionFromClientInvoice': false,
      };

      String url;
      if (contractorId != null && contractorId.isNotEmpty) {
        url =
            "${ApiUrls.nonTaxableChargesAddedByAdmin}?eventId=$eventId&contractorId=$contractorId";
      } else {
        url = "${ApiUrls.nonTaxableChargesAddedByAdmin}?eventId=$eventId";
      }

      final response = await DioClient().put(url, payload);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.hideLoader();
      });

      if (showDraftOnOpen) {
        isDataModified.value = true;
      } else {
        isDataModified.value = false;
      }

      if (response != null) {
        final data = response.data;

        if (data['success'] == true) {
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Non-taxable charge added successfully',
          );

          if (!showDraftOnOpen) {
            // Refresh the list
            await fetchNonTaxableCharges(
              eventId: eventId,
              showLoader: true,
            );
          } else {
            // ADD DELAY BEFORE CLOSING SCREENS TO ALLOW SNACKBAR TO COMPLETE
            await Future.delayed(const Duration(milliseconds: 500));

            // Close the screens
            if (Get.isRegistered<GetMaterialController>()) {
              Get.closeAllSnackbars(); // Close any open snackbars first
            }

            // Then navigate back
            Get.back(); // Close detail screen
            Get.back(); // Close charges list screen
            return true;
          }

          log('Successfully added non-taxable charge');
          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add non-taxable charge',
          );
          return false;
        }
      }
      return false;
    } catch (e, stackTrace) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.hideLoader();
      });
      log('Error adding non-taxable charge: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  Future<bool> deleteNonTaxableCharge({
    required String chargeId,
    required String eventId,
  }) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().put(
        ApiUrls.deleteReimbursementDeduction,
        {
          "ids": [
            {"id": chargeId}
          ]
        },
      );

      CustomWidgets.hideLoader();
      isDataModified.value = false;

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          CustomWidgets.successSnackBar(
            content: data['message'] ?? 'Deleted successfully',
          );

          // Refresh the list
          await fetchNonTaxableCharges(
            eventId: eventId,
            showLoader: true,
          );

          log('Successfully deleted non-taxable charge');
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
      log('Error deleting non-taxable charge: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }

  Future<void> fetchNonTaxableCategories() async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });

      final response = await DioClient().get(
        "${ApiUrls.getReimbursementDeductionCategories}?type=non-taxable-charges",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomWidgets.hideLoader();
          });

          List<CategoryModel> categoriesData = [];
          List<String> categoryNames = [];

          for (var item in data['data']) {
            final categoryName = item['nonTaxableCategoryType'] ?? '';
            if (categoryName.isNotEmpty) {
              categoriesData.add(CategoryModel(
                id: item['_id'] ?? '',
                name: categoryName,
              ));
              categoryNames.add(categoryName);
            }
          }

          nonTaxableCategoriesData.value = categoriesData;
          nonTaxableCategories.value = categoryNames;

          log('Successfully fetched non-taxable categories: ${categoriesData.length} items');
        }
      }
    } catch (e, stackTrace) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.hideLoader();
      });
      log('Error fetching non-taxable categories: $e\n$stackTrace');
    }
  }

  Future<bool> deleteNonTaxableCategory({
    required String categoryId,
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
          await fetchNonTaxableCategories();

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
      log('Error deleting non-taxable category: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      return false;
    }
  }
}
