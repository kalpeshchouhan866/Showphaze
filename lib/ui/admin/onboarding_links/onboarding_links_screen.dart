import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class OnboardingLinksScreen extends StatefulWidget {
  const OnboardingLinksScreen({super.key});

  @override
  State<OnboardingLinksScreen> createState() => _OnboardingLinksScreenState();
}

class _OnboardingLinksScreenState extends State<OnboardingLinksScreen> {
  @override
  void dispose() {
    if (Get.isRegistered<OnboardingLinksController>()) {
      final controller = Get.find<OnboardingLinksController>();
      if (controller.isEditMode.value) {
        controller.toggleEditMode();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingLinksController());

    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(height: 2.h),

            // Header with title and update button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: 'Onboarding Links',
                    textColor: whiteColor,
                    textSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  Obx(() => InkWell(
                        onTap: () => controller.toggleEditMode(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: CustomText(
                            text: controller.isEditMode.value
                                ? 'View Links'
                                : 'Update Links',
                            textColor: whiteColor,
                            textSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Links list
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return CustomWidgets.cupertino();
                }

                // Edit Mode
                if (controller.isEditMode.value) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      children: [
                        // Editable links container
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: controller.editableLinks.length,
                                  separatorBuilder: (context, index) =>
                                      SizedBox(height: 2.h),
                                  itemBuilder: (context, index) {
                                    final editableLink =
                                        controller.editableLinks[index];
                                    return Row(
                                      children: [
                                        // Contractor Type Dropdown
                                        Expanded(
                                          flex: 2,
                                          child: CustomDropdownButton(
                                            customPadding: EdgeInsets.symmetric(
                                                horizontal: 0),
                                            customHeight: 50,
                                            items: controller.contractorTypes,
                                            onChanged: (value) {
                                              if (value != null) {
                                                if (controller
                                                    .isContractorTypeAvailable(
                                                        value, editableLink)) {
                                                  editableLink.contractorType =
                                                      value;
                                                  controller.editableLinks
                                                      .refresh();
                                                } else {
                                                  CustomWidgets.errorSnackBar(
                                                    content:
                                                        'This contractor type is already used',
                                                  );
                                                }
                                              }
                                            },
                                            heading: "",
                                            selectedValue:
                                                editableLink.contractorType,
                                            suggestion: "Select Type",
                                          ),
                                        ),

                                        SizedBox(width: 2.w),

                                        // Link URL TextField
                                        Expanded(
                                          flex: 4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.black,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              border: Border.all(
                                                color: whiteColor,
                                                width: 1,
                                              ),
                                            ),
                                            child: TextField(
                                              controller:
                                                  editableLink.linkController,
                                              style: TextStyle(
                                                color: whiteColor,
                                                fontSize: 16,
                                              ),
                                              decoration: InputDecoration(
                                                border: InputBorder.none,
                                                hintText: 'Enter link URL',
                                                hintStyle: TextStyle(
                                                  color:
                                                      whiteColor.withAlpha(100),
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: 2.w),

                                        // Delete button
                                        InkWell(
                                          onTap: () =>
                                              controller.removeLink(index),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Icon(
                                              Icons.delete_outline,
                                              color: pinkColor,
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 2.h),

                              // Action buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Add New Link button
                                  InkWell(
                                    onTap: () => controller.addNewLink(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 30,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF)
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: CustomText(
                                        text: 'Add New Link',
                                        textColor: whiteColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  SizedBox(width: 3.w),

                                  // Save button
                                  InkWell(
                                    onTap: () => controller.saveLinks(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 30,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF)
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: CustomText(
                                        text: 'Save',
                                        textColor: whiteColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // View Mode
                // View Mode
                return RefreshIndicator(
                  color: pinkColor,
                  onRefresh: () async {
                    await controller.fetchContractorTypeLinks(
                        showLoader: false);
                  },
                  child: controller.contractorTypeLinks.isEmpty
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: 70.h,
                            child: Center(
                              child: CustomText(
                                text: 'No onboarding links available',
                                textColor: whiteColor,
                                textSize: 14,
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.contractorTypeLinks.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 1.5.h),
                            itemBuilder: (context, index) {
                              final link =
                                  controller.contractorTypeLinks[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: pinkColor,
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // Contractor Type
                                    Expanded(
                                      flex: 1,
                                      child: CustomText(
                                        text: link.contractorType,
                                        textColor: pinkColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    SizedBox(width: 2.w),

                                    // Link URL
                                    Expanded(
                                      flex: 3,
                                      child: CustomText(
                                        text: link.link,
                                        textColor: whiteColor,
                                        textSize: 11,
                                        maxlines: 1,
                                      ),
                                    ),

                                    SizedBox(width: 2.w),

                                    // Delete button
                                    InkWell(
                                      onTap: () =>
                                          controller.deleteLinkInViewMode(
                                        link.id,
                                        link.contractorType,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: whiteColor,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Icon(
                                          Icons.delete_outline,
                                          color: pinkColor,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                );
              }),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
