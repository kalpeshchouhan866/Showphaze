import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/network/model/user_model.dart';

class FreelanceECListTab extends StatefulWidget {
  const FreelanceECListTab({super.key});

  @override
  State<FreelanceECListTab> createState() => _FreelanceECListTabState();
}

class _FreelanceECListTabState extends State<FreelanceECListTab> {
  final submittedUserAdminController = Get.put(SubmitUserAdmin());
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Obx(() {
      List<UserData> getAllAdminFreelanceECData = submittedUserAdminController
              .getAllAdminFreelanceECListSearchEnable.value
          ? submittedUserAdminController.getAllAdminFreelanceECSearchList
          : submittedUserAdminController.getAllAdminFreelanceECList;
      return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            submittedUserAdminController.page.value = 1;
            await submittedUserAdminController.hitGetAllFreelanceECApi();
          },
          child: ListView.builder(
            controller: submittedUserAdminController.freelanceECScroll,
            shrinkWrap: true,
            itemCount: getAllAdminFreelanceECData.length,
            itemBuilder: (context, index) {
              UserData model = getAllAdminFreelanceECData[index];
              return InkWell(
                onTap: () {
                  // Get.toNamed(Routes.adminFreelanceECDetailsScreen,
                  //     arguments: model);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? whiteColor.withAlpha(30)
                        : Colors.transparent,
                    border:
                        Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: model.fullName ?? "N/A",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: isTab() ? 10 : 9,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: model.email ?? "N/A",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                              maxlines: 1,
                            ),
                            CustomText(
                              text: CustomWidgets.formatMobileNumber(
                                  model.mobile ?? ""),
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                              maxlines: 1,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 2.w),
                      ThreeDotsButton(onTapDown: (tapDownDetails) {
                        showFreelanceECOptionsDialog(
                            tapDownDetails.globalPosition, index, model);
                      })
                    ],
                  ),
                ),
              );
            },
          ));
    }));
  }

  showFreelanceECOptionsDialog(dynamic offset, int index, UserData model) {
    showMenu(
        context: context,
        position: RelativeRect.fromLTRB(
            offset.dx - 80, offset.dy + 20, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              // Edit option
              Future.delayed(Duration.zero, () {
                _showEditFreelanceECDialog(model);
              });
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.edit,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Edit",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () {
              // Delete option
              Future.delayed(Duration.zero, () {
                _showDeleteFreelanceECDialog(model);
              });
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.delete_forever,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Delete",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
        ]);
  }

  hitAddFreelanceECInfoApi() async {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter full name");
      return;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }
    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }

    String deviceToken = await NotificationServices().getDeviceToken();
    UserModel userModel = Get.find<Storage>().restoreUserData();

    final success = await submittedUserAdminController.hitAddFreelanceECApi(
      fullName: nameController.text.trim(),
      email: CustomWidgets.sanitizeEmail(emailController.text),
      mobile: phoneController.text.replaceAll("-", "").trim(),
      createdBy: userModel.id ?? "",
      deviceToken: deviceToken,
    );

    if (success) {
      nameController.clear();
      emailController.clear();
      phoneController.clear();
      Get.back();
    }
  }

  void _showEditFreelanceECDialog(UserData model) {
    // Pre-fill the controllers with existing data
    nameController.text = model.fullName ?? "";
    emailController.text = model.email ?? "";
    phoneController.text = model.mobile ?? "";

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: CustomText(
                    text: "Edit Freelance EC",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(height: 1.h),
                CustomTextField(
                  controller: nameController,
                  hintText: "Type here",
                  heading: "Full Name",
                ),
                SizedBox(height: 0.5.h),
                CustomTextField(
                  controller: phoneController,
                  heading: "Phone Number",
                  hintText: "Type here",
                  textInputType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                  maxLength: 12,
                ),
                SizedBox(height: 0.5.h),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  hintText: "abc@xyz.com",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  height: 5.h,
                  child: Row(
                    children: [
                      Expanded(
                          child: CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                          // Clear controllers
                          nameController.clear();
                          emailController.clear();
                          phoneController.clear();
                        },
                        title: 'Close',
                      )),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            Get.back();
                            hitUpdateFreelanceECInfoApi(model.sId ?? "");
                          },
                          color: pinkColor,
                          title: 'Submit',
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      // Clear controllers when dialog closes
      nameController.clear();
      emailController.clear();
      phoneController.clear();
    });
  }

  hitUpdateFreelanceECInfoApi(String userId) async {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter full name");
      return;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }
    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    final success = await submittedUserAdminController.hitUpdateFreelanceECApi(
      userId: userId,
      fullName: nameController.text.trim(),
      email: CustomWidgets.sanitizeEmail(emailController.text),
      mobile: phoneController.text.replaceAll("-", "").trim(),
      createdBy: userModel.id ?? "",
    );

    if (success) {
      nameController.clear();
      emailController.clear();
      phoneController.clear();
      Get.back();
    }
  }

  void _showDeleteFreelanceECDialog(UserData model) {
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
                  border: Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Delete Client",
                    textColor: pinkColor,
                    textSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomText(
                    text: "Are you sure you want to delete this freelance EC?",
                    textColor: whiteColor,
                    textAlign: TextAlign.start,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 2.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel",
                        ),
                      ),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                        child: CustomButton(
                          onTap: () async {
                            Get.back();
                            await submittedUserAdminController
                                .hitDeleteFreelanceECApi(model.sId ?? "");
                          },
                          color: pinkColor,
                          title: "Delete",
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
