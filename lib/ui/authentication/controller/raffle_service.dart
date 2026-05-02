import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/raffle_form_dialog.dart';
import 'dart:developer';

class RaffleService extends GetxController {
  static RaffleService get to => Get.find();
  bool _isDialogShowing = false;
  static const String _raffleBarrierLabel = 'raffle_dialog';

  void showRaffleDialog() {
    if (_isDialogShowing || Get.context == null || CustomWidgets.isLoading) {
      log('RaffleService: showRaffleDialog skipped: isDialogShowing=$_isDialogShowing, context=${Get.context}, isLoading=${CustomWidgets.isLoading}'); // Debug log
      return;
    }
    _isDialogShowing = true;
    log('RaffleService: Showing raffle dialog'); // Debug log
    try {
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        useRootNavigator: true,
        barrierLabel: _raffleBarrierLabel,
        routeSettings: const RouteSettings(name: _raffleBarrierLabel),
        builder: (context) => Dialog(
          backgroundColor: blackColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
            side: const BorderSide(color: pinkColor),
          ),
          child: WillPopScope(
            onWillPop: () async {
              _isDialogShowing = false;
              log('RaffleService: Raffle dialog closed via back'); // Debug log
              return true;
            },
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.all(20), // Adjusted padding for content
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Ensure height fits content
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RaffleFormDialog(onClose: () {
                      _isDialogShowing = false;
                      if (Get.context != null) {
                        // Navigator.of(Get.context!, rootNavigator: true).pop();
                        log('RaffleService: Raffle dialog closed via onClose'); // Debug log
                      }
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ).then((_) {
        _isDialogShowing = false;
        log('RaffleService: Raffle dialog closed via completion'); // Debug log
      });
    } catch (e) {
      _isDialogShowing = false;
      log('RaffleService: Error showing raffle dialog: $e'); // Debug log
    }
  }

  bool get isDialogShowing => _isDialogShowing;
}
