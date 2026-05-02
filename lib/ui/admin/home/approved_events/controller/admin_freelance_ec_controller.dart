import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../network/client/api_url.dart';
import '../../../../../network/client/dio_client.dart';
import '../../../../../network/model/event_freelancer_model.dart';
import '../../../../../network/model/freelance_ec_po_detail_model.dart';
import '../../../../../widgets/custom_widgets.dart';

class AdminFreelanceEcController extends GetxController {
  var isLoading = false.obs;
  var freelancersList = <EventFreelancerModel>[].obs;
  var total = 0.obs;

  var isFreelanceEcPoGenerated = false.obs;

  var freelanceEcPoDetail = FreelanceEcPoDetailModel().obs;
  var isLoadingPoDetail = false.obs;

  // Controllers for additional expense input
  Map<String, TextEditingController> expenseControllers = {};
  Map<String, String> poStatusMap = {}; // freelancerId -> status

  // Add debouncing
  Map<String, Timer?> _debounceTimers = {};
  final Duration debounceDuration = const Duration(milliseconds: 800);

  // Add for tracking API calls
  var isSavingExpense = <String, bool>{}.obs;

  // Add for position rates
  Map<String, Timer?> _positionRateDebounceTimers = {};
  var isSavingPositionRate = <String, bool>{}.obs;

  var isSavingCommonRate = false.obs;

  final List<String> poStatusOptions = [
    'Sent',
    'Seen',
    'Approved',
    'Auto Approved',
    'Rejected',
    'Paid',
  ];

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    for (var controller in expenseControllers.values) {
      controller.dispose();
    }

    for (var timer in _debounceTimers.values) {
      timer?.cancel();
    }
    _debounceTimers.clear();

    for (var timer in _positionRateDebounceTimers.values) {
      timer?.cancel();
    }
    _positionRateDebounceTimers.clear();

    super.onClose();
  }

  void onPositionRateChanged(String positionId, String eventId, String value) {
// Store eventId
    _positionRateDebounceTimers[positionId]?.cancel();

    _positionRateDebounceTimers[positionId] = Timer(debounceDuration, () {
      _updateFreelanceECRate(positionId, eventId, value);
    });
  }

  Future<void> generateFreelanceEcPO({
    required String eventId,
    required String freelanceEcId,
    bool? isRegenerate = false,
  }) async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.showLoader();
      });

      final response = await DioClient().put(
        "${ApiUrls.freelanceEcPOGenerated}?eventId=$eventId&freelanceEcId=$freelanceEcId",
        isRegenerate == true ? {'reGenRationStatus': true} : {},
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          isFreelanceEcPoGenerated.value = true;

          CustomWidgets.successSnackBar(
            content: data['message'] ??
                (isRegenerate == true
                    ? "Purchase Order/TimeSheet has been regenerated."
                    : "Purchase Order/TimeSheet has been generated."),
          );

          // Refresh PO details to get updated data
          await fetchFreelanceEcPoDetails(
              eventId: eventId,
              freelanceEcId: freelanceEcId,
              showLoader: false);
          await fetchFreelancersForEvent(eventId, showLoader: false);
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ??
                (isRegenerate == true
                    ? "Failed to regenerate PO"
                    : "Failed to generate PO"),
          );
        }
      }
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
      CustomWidgets.errorSnackBar(
        content: isRegenerate == true
            ? "Failed to regenerate PO: $e"
            : "Failed to generate PO: $e",
      );
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
    }
  }

  Future<void> fetchFreelanceEcPoDetails(
      {required String eventId,
      required String freelanceEcId,
      bool showLoader = true}) async {
    try {
      if (showLoader) {
        isLoadingPoDetail.value = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.showLoader();
        });
      }
      final response = await DioClient().get(
        "${ApiUrls.getFreelanceEcExtraCompensationPODetails}?eventId=$eventId&freelanceEcId=$freelanceEcId",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          freelanceEcPoDetail.value = FreelanceEcPoDetailModel.fromJson(data);
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: "Failed to fetch PO details: $e",
      );
    } finally {
      if (showLoader) {
        isLoadingPoDetail.value = false;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.hideLoader();
        });
      }
    }
  }

  Future<void> updateFreelancePOStatus({
    required String eventId,
    required String freelanceEcId,
    required String status,
    required List<String> positionIds,
  }) async {
    try {
      CustomWidgets.showLoader();
      if (status == "Auto Approved") {
        status = "auto-approved";
      }

      List<Map<String, dynamic>> positionIdsList =
          positionIds.map((id) => {'id': id}).toList();

      final response = await DioClient().put(
        "${ApiUrls.updateFreelanceEcPOStatus}?eventId=$eventId&freelanceEcId=$freelanceEcId",
        {
          'status': status.toLowerCase(),
          'positionIds': positionIdsList,
        },
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          CustomWidgets.successSnackBar(
            content: "PO status updated successfully",
          );

          // Refresh freelancer list
          await fetchFreelancersForEvent(eventId);
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? "Failed to update PO status",
          );
        }
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(
        content: "Failed to update PO status: $e",
      );
    }
  }

  Future<void> _updateFreelanceECRate(
      String positionId, String eventId, String value) async {
    try {
      isSavingPositionRate[positionId] = true;
      update(['position_rate_$positionId']);

      final response = await DioClient().put(
        "${ApiUrls.addFreelanceECRate}?eventId=$eventId",
        {
          'freelancePositionRates': [
            {
              'positionId': positionId,
              'freelanceEcRate': value.isEmpty ? '0' : value,
            }
          ]
        },
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          // Refresh freelancer list to get updated totals
          await fetchFreelancersForEvent(eventId);

          // Find freelancer from position ID
          EventFreelancerModel? freelancerFound;
          for (var freelancer in freelancersList) {
            if (freelancer.positionDetails != null) {
              for (var position in freelancer.positionDetails!) {
                if (position.id == positionId) {
                  freelancerFound = freelancer;
                  break;
                }
              }
            }
            if (freelancerFound != null) break;
          }

          // Update extra compensation if freelancer found
          if (freelancerFound != null) {
            await _updateExtraCompensationForFreelancer(
                freelancerFound, eventId);
          }

          CustomWidgets.successSnackBar(
            content: "EC rate updated successfully",
          );
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? "Failed to update EC rate",
          );
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: "Failed to update EC rate: $e",
      );
    } finally {
      isSavingPositionRate[positionId] = false;
      update(['position_rate_$positionId']);
    }
  }

  Future<void> _updateExtraCompensationForFreelancer(
      EventFreelancerModel freelancer, String eventId) async {
    try {
      final freelancerId = freelancer.id;
      if (freelancerId == null) return;

      // Calculate base amount from sum of all freelanceEcRate
      double baseAmount = 0.0;
      if (freelancer.positionDetails != null) {
        for (var position in freelancer.positionDetails!) {
          baseAmount += (position.freelanceEcRate ?? 0).toDouble();
        }
      }

      final extraCompensation =
          double.tryParse(expenseControllers[freelancerId]?.text ?? '0') ?? 0;
      final newTotalAmount = baseAmount + extraCompensation;

      final response = await DioClient().put(
        "${ApiUrls.addEcsExtraComToEvent}?eventId=$eventId",
        {
          'userId': freelancerId,
          'extraCompensation': extraCompensation.toString(),
          'totalAmount': newTotalAmount,
        },
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          // Update the freelancer data
          freelancer.extraCompensation = extraCompensation;
          freelancer.totalAmount = newTotalAmount;
          freelancersList.refresh();
        }
      }
    } catch (e) {
      // Silent fail for background update
    }
  }

  Future<void> fetchFreelancersForEvent(String eventId,
      {bool showLoader = true}) async {
    try {
      if (showLoader) {
        isLoading.value = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.showLoader();
        });
      }

      final response = await DioClient().get(
        "${ApiUrls.getAssignedFreelancersEcForEvent}?eventId=$eventId",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          freelancersList.value = (data['freelancers'] as List)
              .map((e) => EventFreelancerModel.fromJson(e))
              .toList();
          total.value = data['total'] ?? 0;

          // Re-initialize controllers for each freelancer if not exists
          for (var freelancer in freelancersList) {
            if (freelancer.id != null) {
              if (!expenseControllers.containsKey(freelancer.id!)) {
                expenseControllers[freelancer.id!] = TextEditingController(
                  text: (freelancer.extraCompensation ?? 0).toString(),
                );
                poStatusMap[freelancer.id!] = 'Pending';
                isSavingExpense[freelancer.id!] = false;
              } else {
                // Update existing controller value
                expenseControllers[freelancer.id!]?.text =
                    (freelancer.extraCompensation ?? 0).toString();
              }
            }
          }
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to fetch freelancers: $e");
    } finally {
      if (showLoader) {
        isLoading.value = false;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.hideLoader();
        });
      }
    }
  }

  void onExpenseChanged(String freelancerId, String eventId, String value) {
    // Cancel previous timer if exists
    _debounceTimers[freelancerId]?.cancel();

    // Start new timer
    _debounceTimers[freelancerId] = Timer(debounceDuration, () {
      _updateExtraCompensation(freelancerId, eventId, value);
    });
  }

  Future<void> _updateExtraCompensation(
      String freelancerId, String eventId, String value) async {
    try {
      isSavingExpense[freelancerId] = true;

      final extraCompensation = double.tryParse(value) ?? 0;

      EventFreelancerModel? freelancer;
      try {
        freelancer = freelancersList.firstWhere((f) => f.id == freelancerId);
      } catch (e) {
        // Freelancer no longer in list, ignore update
        return;
      }

      final baseAmount =
          (freelancer.totalAmount ?? 0) - (freelancer.extraCompensation ?? 0);
      final newTotalAmount = baseAmount + extraCompensation;

      final response = await DioClient().put(
        "${ApiUrls.addEcsExtraComToEvent}?eventId=$eventId",
        {
          'userId': freelancerId,
          'extraCompensation': extraCompensation.toString(),
          'totalAmount': newTotalAmount,
        },
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          // Update the freelancer data
          freelancer.extraCompensation = extraCompensation;
          freelancer.totalAmount = newTotalAmount;
          freelancersList.refresh();

          CustomWidgets.successSnackBar(
            content: "Extra compensation updated successfully",
          );
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? "Failed to update extra compensation",
          );
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: "Failed to update extra compensation: $e",
      );
    } finally {
      isSavingExpense[freelancerId] = false;
    }
  }

  Future<void> generatePO(String freelancerId) async {
    // try {
    //   CustomWidgets.showLoader();

    //   // TODO: Replace with actual API endpoint when available
    //   final response = await DioClient().post(
    //     "${ApiUrls.baseUrl}/generateFreelancePO", // Update with actual endpoint
    //     {
    //       'freelancerId': freelancerId,
    //       'additionalExpense': expenseControllers[freelancerId]?.text ?? '0',
    //     },
    //   );

    //   CustomWidgets.hideLoader();

    //   if (response != null && response.statusCode == 200) {
    //     CustomWidgets.successSnackBar(content: "PO Generated Successfully");
    //     // Update the freelancer data
    //     final freelancer = freelancersList.firstWhere((f) => f.id == freelancerId);
    //     freelancer.freelanceEcPoUrl = response.data['poUrl'];
    //     freelancersList.refresh();
    //   }
    // } catch (e) {
    //   CustomWidgets.hideLoader();
    //   CustomWidgets.errorSnackBar(content: "Failed to generate PO: $e");
    // }
  }

  Future<void> saveAllEdits(String eventId) async {
    // try {
    //   CustomWidgets.showLoader();

    //   List<Map<String, dynamic>> updates = [];
    //   for (var freelancer in freelancersList) {
    //     if (freelancer.id != null) {
    //       updates.add({
    //         'freelancerId': freelancer.id,
    //         'extraCompensation': double.tryParse(
    //                 expenseControllers[freelancer.id]?.text ?? '0') ??
    //             0,
    //         'poStatus': poStatusMap[freelancer.id] ?? 'Pending',
    //       });
    //     }
    //   }

    //   // TODO: Replace with actual API endpoint when available
    //   final response = await DioClient().put(
    //     "${ApiUrls.baseUrl}/updateFreelanceEcData", // Update with actual endpoint
    //     {
    //       'eventId': eventId,
    //       'updates': updates,
    //     },
    //   );

    //   CustomWidgets.hideLoader();

    //   if (response != null && response.statusCode == 200) {
    //     CustomWidgets.successSnackBar(content: "Changes saved successfully");
    //     await fetchFreelancersForEvent(eventId);
    //   }
    // } catch (e) {
    //   CustomWidgets.hideLoader();
    //   CustomWidgets.errorSnackBar(content: "Failed to save changes: $e");
    // }
  }

  double calculateTotal(EventFreelancerModel freelancer) {
    // Calculate base amount from sum of all freelanceEcRate in positionDetails
    double baseAmount = 0.0;
    if (freelancer.positionDetails != null) {
      for (var position in freelancer.positionDetails!) {
        baseAmount += (position.freelanceEcRate ?? 0).toDouble();
      }
    }

    final freelancerId = freelancer.id ?? '';
    final additionalExpense =
        double.tryParse(expenseControllers[freelancerId]?.text ?? '0') ?? 0;

    return baseAmount + additionalExpense;
  }

  void onCommonRateChanged(
      List<PositionDetail> positions, String eventId, String value) {
    // Cancel any existing timer for common rate
    _positionRateDebounceTimers['common_rate']?.cancel();

    _positionRateDebounceTimers['common_rate'] = Timer(debounceDuration, () {
      _updateCommonFreelanceECRate(positions, eventId, value);
    });
  }

  Future<void> _updateCommonFreelanceECRate(
      List<PositionDetail> positions, String eventId, String value) async {
    try {
      isSavingCommonRate.value = true; // Set loading state for common rate

      // Set loading state for all positions
      for (var position in positions) {
        if (position.id != null) {
          isSavingPositionRate[position.id!] = true;
          update(['position_rate_${position.id}']);
        }
      }

      // Build payload with all positions
      List<Map<String, dynamic>> freelancePositionRates = [];
      for (var position in positions) {
        if (position.id != null) {
          freelancePositionRates.add({
            'positionId': position.id!,
            'freelanceEcRate': value.isEmpty ? '0' : value,
          });
        }
      }

      final response = await DioClient().put(
        "${ApiUrls.addFreelanceECRate}?eventId=$eventId",
        {'freelancePositionRates': freelancePositionRates},
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          // Refresh freelancer list to get updated totals
          await fetchFreelancersForEvent(eventId);

          // Find freelancer from first position
          EventFreelancerModel? freelancerFound;
          if (positions.isNotEmpty && positions[0].id != null) {
            for (var freelancer in freelancersList) {
              if (freelancer.positionDetails != null) {
                for (var position in freelancer.positionDetails!) {
                  if (position.id == positions[0].id) {
                    freelancerFound = freelancer;
                    break;
                  }
                }
              }
              if (freelancerFound != null) break;
            }
          }

          // Update extra compensation if freelancer found
          if (freelancerFound != null) {
            await _updateExtraCompensationForFreelancer(
                freelancerFound, eventId);
          }

          CustomWidgets.successSnackBar(
            content: "EC rates updated successfully for all positions",
          );
        } else {
          CustomWidgets.errorSnackBar(
            content: data['message'] ?? "Failed to update EC rates",
          );
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: "Failed to update EC rates: $e",
      );
    } finally {
      isSavingCommonRate.value = false; // Clear loading state for common rate

      // Clear loading state for all positions
      for (var position in positions) {
        if (position.id != null) {
          isSavingPositionRate[position.id!] = false;
          update(['position_rate_${position.id}']);
        }
      }
    }
  }

  String getFreelancerPOStatus(EventFreelancerModel freelancer) {
    if (freelancer.positionDetails == null ||
        freelancer.positionDetails!.isEmpty) {
      return 'Pending';
    }

    // Get all unique statuses from position details
    Set<String> statuses = {};
    for (var position in freelancer.positionDetails!) {
      if (position.freelanceEcPOStatus != null &&
          position.freelanceEcPOStatus!.isNotEmpty) {
        statuses.add(position.freelanceEcPOStatus!);
      }
    }

    // If all positions have same status, return it
    if (statuses.length == 1) {
      return statuses.first;
    }

    // If no status or multiple different statuses, return "Pending"
    return 'Pending';
  }
}
