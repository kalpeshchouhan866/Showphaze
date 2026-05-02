import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

bool isProfileCompleted([UserModel? user]) {
  final effectiveUser = user ?? Get.find<Storage>().restoreUserData();
  return (effectiveUser.isPersonalInformationAdded ?? false) &&
      (effectiveUser.isRoleInformationAdded ?? false);
}

bool hasMissingMandatoryFields([UserModel? user]) {
  final effectiveUser = user ?? Get.find<Storage>().restoreUserData();
  if (effectiveUser.userRole != "contractor") return false;

  List<String?> mandatoryFields = [
    effectiveUser.firstName,
    effectiveUser.lastName,
    effectiveUser.email,
    effectiveUser.mobile,
    effectiveUser.mailingAddress,
    effectiveUser.city,
    effectiveUser.state,
    effectiveUser.zipCode,
    effectiveUser.dateOfBirth,
    effectiveUser.emergencyContactName,
    effectiveUser.emergencyContactNumber,
  ];

  for (var field in mandatoryFields) {
    if (field == null || field.trim().isEmpty) {
      return true;
    }
  }
  return false;
}

Widget buildMandatoryFieldsWarning([UserModel? user]) {
  final effectiveUser = user ?? Get.find<Storage>().restoreUserData();
  // bool missingMandatory = hasMissingMandatoryFields(effectiveUser);
  bool profileCompleted = isProfileCompleted(effectiveUser);
  // bool isIncomplete = !profileCompleted || missingMandatory;
  bool isIncomplete = !profileCompleted;
  bool isApproved = effectiveUser.isApproved ?? false;

  String message = "";
  if (isIncomplete) {
    message =
        "Your onboarding is incomplete. Please provide the required information as soon as possible to prevent any impact to your work, bookings, and/or payment delays. Click your profile picture to complete.";
    if (!isApproved) {
      message += " Your profile will be reviewed and verified once complete.";
    }
  } else if (!isApproved) {
    message =
        "Thank you for creating a profile. when we have work available a coordinator will reach out";
  } else {
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 20.0),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: CustomText(
              text: message,
              textColor: whiteColor,
              textSize: 10,
              maxlines: 5,
            ),
          ),
        ],
      ),
    ),
  );
}
