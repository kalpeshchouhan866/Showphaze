import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/authentication/controller/raffle_service.dart';
import 'dart:developer';

class RaffleController extends GetxController {
  Timer? _raffleTimer;

  @override
  void onInit() {
    super.onInit();
    log('RaffleController: onInit called'); // Debug log
    Get.put(RaffleService());
    final storage = Get.find<Storage>();
    final userModel = storage.restoreUserData();
    log('RaffleController: userModel.id = ${userModel.id}'); // Debug log
    Future.delayed(Duration(seconds: userModel.id == null ? 3 : 12), () {
      fetchRaffelDetail();
    });

    _raffleTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      fetchRaffelDetail();
    });
  }

  @override
  void onClose() {
    log('RaffleController: onClose called'); // Debug log
    _raffleTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchRaffelDetail() async {
    final storage = Get.find<Storage>();
    if (storage.isRaffleSuppressed || RaffleService.to.isDialogShowing) {
      log('RaffleController: fetchRaffelDetail skipped: isRaffleSuppressed=${storage.isRaffleSuppressed}, isDialogShowing=${RaffleService.to.isDialogShowing}'); // Debug log
      return;
    }

    log('RaffleController: Fetching raffle details'); // Debug log
    try {
      final response = await DioClient().get(ApiUrls.getRaffleEntries);
      final userModel = storage.restoreUserData();

      if (response != null && response.data["success"] == true) {
        final List<dynamic> dataList = response.data["data"];
        bool shouldShowDialog = false;

        if (userModel.id == null) {
          shouldShowDialog = dataList.isNotEmpty;
        } else {
          final userEntry = dataList.firstWhere(
            (entry) => entry["userId"] == userModel.id,
            orElse: () => null,
          );

          if (userEntry != null) {
            if (userEntry["isVisibleToOthers"] == true) {
              shouldShowDialog = true;
            }
          } else {
            shouldShowDialog =
                dataList.any((entry) => entry["isVisibleToOthers"] == true);
          }
        }

        if (shouldShowDialog && Get.context != null) {
          log('RaffleController: Triggering raffle dialog'); // Debug log
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Get.context != null) {
              RaffleService.to.showRaffleDialog();
            } else {
              log('RaffleController: Skipped raffle dialog, context is null'); // Debug log
            }
          });
        } else {
          log('RaffleController: No raffle dialog needed: shouldShowDialog=$shouldShowDialog, context=${Get.context}'); // Debug log
        }
      }
    } catch (e) {
      log('RaffleController: Error fetching raffle details: $e'); // Debug log
    }
  }
}
