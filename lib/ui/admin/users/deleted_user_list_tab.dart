import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class DeletedUserListTab extends StatefulWidget {
  const DeletedUserListTab({super.key});

  @override
  State<DeletedUserListTab> createState() => _DeletedUserListTabState();
}

class _DeletedUserListTabState extends State<DeletedUserListTab> {
  final submittedUserAdminController = Get.put(SubmitUserAdmin());

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Obx(() {
      List<UserData> getAllDeletedUserData = submittedUserAdminController
              .getAllAdminDeletedUsersListSearchEnable.value
          ? submittedUserAdminController.getAllAdminDeletedSearchList
          : submittedUserAdminController.getAllAdminDeletedList;
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          submittedUserAdminController.page.value = 1;
          await submittedUserAdminController.hitGetAllDeletedUserApi();
        },
        child: ListView.builder(
            controller: submittedUserAdminController.deleteScroll,
            shrinkWrap: true,
            itemCount: getAllDeletedUserData.length,
            itemBuilder: (context, index) {
              UserData model = getAllDeletedUserData[index];
              return InkWell(
                onTap: () {},
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    children: [
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: model.fullName != null
                                ? model.fullName ?? ""
                                : "${(model.firstName) ?? ""} ${(model.lastName) ?? ""}",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: isTab() ? 10 : 9,
                          ),
                          Row(
                            children: [
                              CustomText(
                                text: "User Role:",
                                textAlign: TextAlign.end,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: isTab() ? 10 : 9,
                              ),
                              SizedBox(width: 1.w),
                              // Spacer between label and value
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      color: whiteColor,
                                      fontSize: isTab() ? 5.5.sp : 12,
                                      fontWeight: FontWeight.w300,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: model.userRole,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      )),
                      const SizedBox(width: 6),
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
                          )
                        ],
                      )),
                      SizedBox(width: 2.w),
                      ThreeDotsButton(onTapDown: (tapDownDetails) {
                        showThreeOptionsDialog(
                            tapDownDetails.globalPosition, index, model.sId!);
                      })
                    ],
                  ),
                ),
              );
            }),
      );
    }));
  }

  void showAlertDialog(
      {required String userId,
      required String title,
      required String subTitle,
      required bool isDelete,
      bool isEligible = true}) {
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
                children: [
                  CustomText(
                    text: title,
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomText(
                    text: subTitle,
                    textColor: whiteColor,
                    textAlign: TextAlign.center,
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
                              title: isDelete ? "Cancel" : "Close")),
                      if (isEligible)
                        SizedBox(
                          width: 4.w,
                        ),
                      if (isEligible)
                        Expanded(
                            child: CustomButton(
                                onTap: () {
                                  Get.back();
                                  isDelete
                                      ? showPasswordDialog(userId)
                                      : submittedUserAdminController
                                          .hitRecoverUserApi(userId);
                                },
                                color: pinkColor,
                                title: isDelete ? "Delete" : "Restore User")),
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

  void showPasswordDialog(String userId) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    submittedUserAdminController.hitPermanentDeleteApi(
                        userId, passwordController.text);
                  },
                  color: pinkColor,
                  title: "Submit",
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  showThreeOptionsDialog(dynamic offset, int index, String id) {
    showMenu(
        context: context,
        position: RelativeRect.fromLTRB(
            offset.dx - 80, offset.dy + 20, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              // Get.back();
              showAlertDialog(
                  userId: id,
                  title: "Restore User",
                  subTitle: "Are you sure you want to restore the user ?",
                  isDelete: false);
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.history,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Restore",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () async {
              // Get.back();
              final isEligible = await submittedUserAdminController
                  .hitCheckDeletionEligibilityApi(id);

              if (isEligible != null && isEligible) {
                showAlertDialog(
                  userId: id,
                  title: "Delete User",
                  subTitle:
                      "Are you sure you want to delete this user? The action is permanent and cannot be reversed.",
                  isDelete: true,
                );
              } else {
                showAlertDialog(
                    userId: id,
                    title: "Delete User",
                    subTitle:
                        "User deletion is not possible as there is data linked to this user.",
                    isDelete: false,
                    isEligible: false);
              }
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
}
