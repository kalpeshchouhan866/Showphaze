import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import '../../admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
String getContractorDisplayName(dynamic contractor) {
  // If contractor is a String (contractorId), return empty or handle differently
  if (contractor is String) {
    return '';
  }

  // If contractor is null, return empty
  if (contractor == null) {
    return '';
  }

  // Check userRole for thirdPartyContractor
  if (contractor.userRole == "thirdPartyContractor") {
    return contractor.outSourceContractorName ?? '';
  }

  // Check if preferredName exists and is not empty
  if (contractor.preferredName != null &&
      contractor.preferredName!.isNotEmpty) {
    return contractor.preferredName!;
  }

  // Check if contractorName exists and is not empty
  if (contractor.contractorName != null &&
      contractor.contractorName!.isNotEmpty) {
    return contractor.contractorName!;
  }

  // Fall back to firstName and lastName logic
  return "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}".trim();
}

showFreelanceSessionFilterOption(
    dynamic offset,
    List<PositionsDetails> positions,
    TextEditingController contractorSearchController,
    Function(void Function()) setState, {bool? isFromEventDetail= false}) {
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  // Validate position and contractor values
  final positionItems = positions
      .map((position) => position.positionName)
      .where((name) => name != null && name.isNotEmpty)
      .toSet()
      .toList();
  if (!positionItems
      .contains(adminSowAndPoController.filterPositionName.value)) {
    adminSowAndPoController.filterPositionName.value = '';
  }

  // Get contractor names directly from position properties
  final contractorItems = positions
      .where((position) => position.contractorName != null && position.contractorName!.isNotEmpty)
      .map((position) {
        if (position.userRole == "thirdPartyContractor") {
          return position.outSourceContractorName ?? '';
        }
        if (position.preferredName != null && position.preferredName!.isNotEmpty) {
          return position.preferredName!;
        }
        return position.contractorName ?? '';
      })
      .where((displayName) => displayName.isNotEmpty)
      .toSet()
      .toList();
  
  if (!contractorItems
      .contains(adminSowAndPoController.filterContractorName.value)) {
    adminSowAndPoController.filterContractorName.value = '';
  }

  showMenu(
    color: blackColor,
    context: Get.context!,
    position: RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor)),
    items: [
      PopupMenuItem(
        enabled: false,
        padding: EdgeInsets.only(left: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              text: 'Position Name:',
              textColor: whiteColor,
              textSize: 10,
            ),
            SizedBox(height: 1.h),
            Container(
              width: 50.w,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Obx(() => DropdownButton2<String>(
                    isExpanded: true,
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 40.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    buttonStyleData:
                        const ButtonStyleData(padding: EdgeInsets.zero),
                    value:
                        adminSowAndPoController.filterPositionName.value.isEmpty
                            ? null
                            : adminSowAndPoController.filterPositionName.value,
                    hint: const CustomText(
                      text: 'Filter Position',
                      textSize: 9,
                      textColor: pinkColor,
                    ),
                    iconStyleData: IconStyleData(
                      icon: Row(
                        children: [
                          Obx(() => adminSowAndPoController
                                  .filterPositionName.value.isNotEmpty
                              ? InkWell(
                                  onTap: () {
                                    adminSowAndPoController
                                        .filterPositionName.value = '';
                                    Get.back();
                                    setState(() {});
                                  },
                                  child: const Icon(Icons.clear, size: 20),
                                )
                              : const SizedBox.shrink()),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                    items: positionItems
                        .map((uniqueName) => DropdownMenuItem<String>(
                              value: uniqueName,
                              child: Container(
                                width: 50.w,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: adminSowAndPoController
                                            .filterPositionName.value !=
                                        uniqueName
                                    ? BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(12),
                                      )
                                    : const BoxDecoration(),
                                child: CustomText(
                                  text: uniqueName ?? "",
                                  textSize: 9,
                                  textColor: whiteColor,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (String? newValue) {
                      adminSowAndPoController.filterPositionName.value =
                          newValue ?? '';
                      Get.back();
                      setState(() {});
                    },
                  )),
            ),
          ],
        ),
      ),
      if(!isFromEventDetail!)
      PopupMenuItem(
        enabled: false,
        padding: EdgeInsets.only(left: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            const CustomText(
              text: 'Contractor Name:',
              textColor: whiteColor,
              textSize: 10,
            ),
            SizedBox(height: 1.h),
            Container(
              width: 50.w,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Obx(() => DropdownButton2<String>(
                    isExpanded: true,
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 40.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    buttonStyleData:
                        const ButtonStyleData(padding: EdgeInsets.zero),
                    iconStyleData: IconStyleData(
                      icon: Row(
                        children: [
                          Obx(() => adminSowAndPoController
                                  .filterContractorName.value.isNotEmpty
                              ? InkWell(
                                  onTap: () {
                                    adminSowAndPoController
                                        .filterContractorName.value = '';
                                    contractorSearchController.clear();
                                    Get.back();
                                    setState(() {});
                                  },
                                  child: const Icon(Icons.clear,
                                      size: 20, color: pinkColor),
                                )
                              : const SizedBox.shrink()),
                          const Icon(Icons.arrow_drop_down, color: pinkColor),
                        ],
                      ),
                    ),
                    hint: const CustomText(
                      text: 'Filter Contractor',
                      textSize: 9,
                      textColor: pinkColor,
                    ),
                    value: adminSowAndPoController
                            .filterContractorName.value.isEmpty
                        ? null
                        : adminSowAndPoController.filterContractorName.value,
                    items: contractorItems.isEmpty 
                        ? [
                            DropdownMenuItem<String>(
                              value: null,
                              enabled: false,
                              child: CustomText(
                                text: 'No contractors assigned',
                                textSize: 9,
                                textColor: Colors.grey,
                              ),
                            )
                          ]
                        : contractorItems
                            .map((uniqueName) => DropdownMenuItem<String>(
                                  value: uniqueName,
                                  child: CustomText(
                                    text: uniqueName,
                                    textSize: 9,
                                    textColor: whiteColor,
                                  ),
                                ))
                            .toList(),
                    onChanged: contractorItems.isEmpty 
                        ? null 
                        : (String? newValue) {
                            adminSowAndPoController.filterContractorName.value =
                                newValue ?? '';
                            Get.back();
                            setState(() {});
                          },
                    dropdownSearchData: contractorItems.isEmpty 
                        ? null 
                        : DropdownSearchData(
                            searchController: contractorSearchController,
                            searchInnerWidgetHeight: 50,
                            searchInnerWidget: Padding(
                              padding: const EdgeInsets.all(8),
                              child: TextField(
                                controller: contractorSearchController,
                                style: const TextStyle(color: whiteColor),
                                cursorColor: whiteColor,
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.all(8),
                                  hintText: 'Search Contractor...',
                                  hintStyle: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: pinkColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: pinkColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: pinkColor),
                                  ),
                                ),
                              ),
                            ),
                            searchMatchFn: (item, searchValue) {
                              if (item.value == null) return false;
                              return item.value!
                                  .toLowerCase()
                                  .contains(searchValue.toLowerCase());
                            },
                          ),
                  )),
            ),
          ],
        ),
      ),
      PopupMenuItem(
        padding: EdgeInsets.zero,
        enabled: false,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () {
                adminSowAndPoController.filterPositionName.value = '';
                adminSowAndPoController.filterContractorName.value = '';
                contractorSearchController.clear();
                Get.back();
                setState(() {});
              },
              child: const CustomText(
                text: "Clear all",
                textSize: 12,
                textColor: whiteColor,
                underline: true,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}