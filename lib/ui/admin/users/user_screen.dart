import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/admin_client_create_dialog.dart';
import 'package:showphaze/ui/admin/users/company_users_dialog.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/users/deleted_user_list_tab.dart';
import 'package:showphaze/ui/admin/widget/add_event_icon.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../widget/three_dots_button.dart';
import 'freelance_ec_list_tab.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final submittedUserAdminController = Get.put(SubmitUserAdmin());

  /// AdminUser
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  UserModel? userModel;
  bool? canPositionEdit;
  bool? canManageGusto;
  bool? canUnflagContractors;
  bool? canUnrestrictContractors;
  bool? addAdpLink;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    submittedUserAdminController.page.value = 1;

    // tabController = TabController(length: 3, vsync: this);
    if (userModel!.userRole == "coordinator") {
      tabController = TabController(length: 1, vsync: this);
      submittedUserAdminController.hitGetAllCoordinatorsApi();
    } else if (userModel!.userRole == "superAdmin") {
      tabController = TabController(length: 5, vsync: this);
      Future.wait<void>([
        submittedUserAdminController.hitGetAllAdminApi(),
        submittedUserAdminController.hitGetAllClientApi(),
        submittedUserAdminController.hitGetAllCoordinatorsApi(),
        submittedUserAdminController.hitGetAllDeletedUserApi(),
        submittedUserAdminController.hitGetAllFreelanceECApi(),
      ]).then((value) {
        if (mounted) {
          setState(() {});
        }
      }).catchError((error) {
        log("Error $error");
      });
    } else {
      tabController = TabController(length: 3, vsync: this);

      Future.wait<void>([
        // submittedUserAdminController.hitGetAllAdminApi(),
        submittedUserAdminController.hitGetAllClientApi(),
        submittedUserAdminController.hitGetAllCoordinatorsApi(),
        submittedUserAdminController.hitGetAllFreelanceECApi(),
      ]).then((value) {
        if (mounted) {
          setState(() {});
        }
      }).catchError((error) {
        log("Error $error");
      });
    }
    submittedUserAdminController.getAllAdminUsersListSearchEnable.value = false;
    submittedUserAdminController.getAllAdminClientListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminDeletedUsersListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminCoordinatorsListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminFreelanceECListSearchEnable.value =
        false;
    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    submittedUserAdminController.getAllAdminUsersListSearchEnable.value = false;
    submittedUserAdminController.getAllAdminClientListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminDeletedUsersListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminCoordinatorsListSearchEnable.value =
        false;
    submittedUserAdminController.getAllAdminFreelanceECListSearchEnable.value =
        false; // Add this
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
          child: Column(
        children: [
          CommonToolBar(),
          SizedBox(
            height: 1.h,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: TabBar(
                        onTap: (index) async {
                          if (index == 0) {
                            submittedUserAdminController.page.value = 1;
                            // submittedUserAdminController
                            //     .hitGetAllAdminApi();
                          }
                          if (index == 1) {
                            submittedUserAdminController.page.value = 1;
                            // submittedUserAdminController.update();
                            // submittedUserAdminController
                            //     .hitGetAllClientApi();
                          }
                          if (index == 2) {
                            submittedUserAdminController.page.value = 1;
                            // await submittedUserAdminController
                            //     .hitGetAllCoordinatorsApi();
                            // submittedUserAdminController.hitGetEventApi();
                          }
                          if (index == 3) {
                            submittedUserAdminController.page.value = 1;
                          }
                        },
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: TextStyle(
                            fontSize: isTab() ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Kanit"),
                        dividerColor: Colors.transparent,
                        indicator: const BoxDecoration(
                          color: pinkColor,
                        ),
                        labelColor: whiteColor,
                        unselectedLabelColor: whiteColor,
                        controller: tabController,
                        tabAlignment: userModel?.userRole == "superAdmin"
                            ? isTab()
                                ? TabAlignment.fill
                                : TabAlignment.center
                            : TabAlignment.fill,
                        isScrollable: isTab()
                            ? false
                            : userModel?.userRole == "superAdmin",
                        tabs: [
                          if (userModel!.userRole == "superAdmin")
                            const Tab(text: 'Admins'),
                          if (userModel!.userRole != "coordinator")
                            const Tab(text: 'Clients'),
                          const Tab(text: 'Coordinators'),
                          if (userModel!.userRole !=
                              "coordinator") // Add this entire block
                            const Tab(text: 'Freelance EC'),
                          if (userModel!.userRole == "superAdmin")
                            const Tab(text: 'Deleted User'),
                        ]),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        if (userModel!.userRole == "superAdmin")
                          Column(
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      iscrossbtn: true,
                                      controller: TextEditingController(),
                                      onSumbit: (value) {
                                        if ((value ?? "").isNotEmpty) {
                                          submittedUserAdminController
                                              .getAllAdminUsersListSearchEnable
                                              .value = true;
                                          submittedUserAdminController
                                              .hitGetAllAdminApi(
                                                  search: value ?? "");
                                        } else {
                                          submittedUserAdminController
                                              .getAllAdminUsersListSearchEnable
                                              .value = false;
                                        }
                                        return null;
                                      },
                                      maxLines: 1,
                                      onChanged: (value) {
                                        if ((value ?? "").isNotEmpty) {
                                        } else {
                                          submittedUserAdminController
                                              .getAllAdminUsersListSearchEnable
                                              .value = false;
                                        }
                                        return null;
                                      },
                                      hintText: "Search here",
                                      prefixIcon: "assets/images/ic_search.png",
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  if (userModel!.userRole != "admin")
                                    AddEventIcon(onTap: () {
                                      _showAddAdminDialog();
                                    })
                                  // InkWell(
                                  //   onTap: () {
                                  //     _showAddAdminDialog();
                                  //   },
                                  //   child: Container(
                                  //     height: 5.5.h,
                                  //     width: 5.5.h,
                                  //     // margin: const EdgeInsets.only(
                                  //     //     bottom: 5),
                                  //     decoration: BoxDecoration(
                                  //       gradient: const LinearGradient(
                                  //           colors: [
                                  //             Color(0xFFFF00FF),
                                  //             Color(0xFF8F00FF),
                                  //           ],
                                  //           begin: FractionalOffset(
                                  //               0.0, 0.0),
                                  //           end: FractionalOffset(
                                  //               1.0, 0.0),
                                  //           stops: [0.0, 1.0],
                                  //           tileMode: TileMode.clamp),
                                  //       borderRadius:
                                  //           BorderRadius.circular(5),
                                  //       border:
                                  //           Border.all(color: whiteColor),
                                  //     ),
                                  //     child: const Center(
                                  //       child: Icon(
                                  //         Icons.add,
                                  //         color: whiteColor,
                                  //         size: 25,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // )
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              commonList(),
                            ],
                          ),
                        if (userModel!.userRole != "coordinator")
                          Column(
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      iscrossbtn: true,
                                      controller: TextEditingController(),
                                      onSumbit: (value) {
                                        if ((value ?? "").isNotEmpty) {
                                          submittedUserAdminController
                                              .getAllAdminClientListSearchEnable
                                              .value = true;
                                          submittedUserAdminController
                                              .hitGetAllClientApi(
                                                  search: value ?? "");
                                        } else {
                                          submittedUserAdminController
                                              .getAllAdminClientListSearchEnable
                                              .value = false;
                                        }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        if ((value ?? "").isNotEmpty) {
                                        } else {
                                          submittedUserAdminController
                                              .getAllAdminClientListSearchEnable
                                              .value = false;
                                        }
                                        return null;
                                      },
                                      hintText: "Search here",
                                      prefixIcon: "assets/images/ic_search.png",
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  AddEventIcon(
                                      onTap: () => showAddClientsDialog())
                                  // InkWell(
                                  //   onTap: () => _showAddClientsDialog(),
                                  //   child: Container(
                                  //     height: 6.h,
                                  //     width: 8.w,
                                  //     margin:
                                  //         const EdgeInsets.only(bottom: 5),
                                  //     decoration: BoxDecoration(
                                  //       gradient: const LinearGradient(
                                  //           colors: [
                                  //             Color(0xFFFF00FF),
                                  //             Color(0xFF8F00FF),
                                  //           ],
                                  //           begin:
                                  //               FractionalOffset(0.0, 0.0),
                                  //           end: FractionalOffset(1.0, 0.0),
                                  //           stops: [0.0, 1.0],
                                  //           tileMode: TileMode.clamp),
                                  //       borderRadius:
                                  //           BorderRadius.circular(5),
                                  //       border:
                                  //           Border.all(color: whiteColor),
                                  //     ),
                                  //     child: const Center(
                                  //       child: Icon(
                                  //         Icons.add,
                                  //         color: whiteColor,
                                  //         size: 25,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              commonList1()
                            ],
                          ),
                        Column(
                          children: [
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    iscrossbtn: true,
                                    controller: TextEditingController(),
                                    onSumbit: (value) {
                                      if ((value ?? "").isNotEmpty) {
                                        submittedUserAdminController
                                            .getAllAdminCoordinatorsListSearchEnable
                                            .value = true;
                                        submittedUserAdminController
                                            .hitGetAllCoordinatorsApi(
                                                search: value ?? "");
                                      } else {
                                        submittedUserAdminController
                                            .getAllAdminCoordinatorsListSearchEnable
                                            .value = false;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if ((value ?? "").isNotEmpty) {
                                      } else {
                                        submittedUserAdminController
                                            .getAllAdminCoordinatorsListSearchEnable
                                            .value = false;
                                      }
                                      return null;
                                    },
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                if (userModel!.userRole != "coordinator")
                                  if (userModel!.userRole != "admin")
                                    AddEventIcon(
                                      onTap: () => _showAddCoordinatorsDialog(),
                                    )
                                // InkWell(
                                //   onTap: () =>
                                //       _showAddCoordinatorsDialog(),
                                //   child: Container(
                                //     height: 6.h,
                                //     width: 8.w,
                                //     margin: const EdgeInsets.only(
                                //         bottom: 5),
                                //     decoration: BoxDecoration(
                                //       gradient: const LinearGradient(
                                //           colors: [
                                //             Color(0xFFFF00FF),
                                //             Color(0xFF8F00FF),
                                //           ],
                                //           begin: FractionalOffset(
                                //               0.0, 0.0),
                                //           end: FractionalOffset(
                                //               1.0, 0.0),
                                //           stops: [0.0, 1.0],
                                //           tileMode: TileMode.clamp),
                                //       borderRadius:
                                //           BorderRadius.circular(5),
                                //       border:
                                //           Border.all(color: whiteColor),
                                //     ),
                                //     child: const Center(
                                //       child: Icon(
                                //         Icons.add,
                                //         color: whiteColor,
                                //         size: 25,
                                //       ),
                                //     ),
                                //   ),
                                // )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            commonList2(),
                          ],
                        ),
                        // Add this before the Deleted User tab
                        if (userModel!.userRole != "coordinator")
                          Column(
                            children: [
                              SizedBox(height: 1.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      iscrossbtn: true,
                                      controller: TextEditingController(),
                                      onSumbit: (value) {
                                        // if ((value ?? "").isNotEmpty) {
                                        //   submittedUserAdminController
                                        //       .getAllAdminFreelanceECListSearchEnable
                                        //       .value = true;
                                        //   submittedUserAdminController
                                        //       .hitGetAllFreelanceECApi(
                                        //           search: value ?? "");
                                        // } else {
                                        //   submittedUserAdminController
                                        //       .getAllAdminFreelanceECListSearchEnable
                                        //       .value = false;
                                        // }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        // if ((value ?? "").isNotEmpty) {
                                        // } else {
                                        //   submittedUserAdminController
                                        //       .getAllAdminFreelanceECListSearchEnable
                                        //       .value = false;
                                        // }
                                        return null;
                                      },
                                      hintText: "Search here",
                                      prefixIcon: "assets/images/ic_search.png",
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  if (userModel!.userRole != "admin")
                                    AddEventIcon(
                                        onTap: () =>
                                            _showAddFreelanceECDialog())
                                ],
                              ),
                              SizedBox(height: 1.h),
                              const FreelanceECListTab(),
                            ],
                          ),
                        if (userModel!.userRole == "superAdmin")
                          Column(
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                iscrossbtn: true,
                                controller: TextEditingController(),
                                onSumbit: (value) {
                                  if ((value ?? "").isNotEmpty) {
                                    submittedUserAdminController
                                        .getAllAdminDeletedUsersListSearchEnable
                                        .value = true;
                                    submittedUserAdminController
                                        .hitGetAllDeletedUserApi(
                                            search: value ?? "");
                                  } else {
                                    submittedUserAdminController
                                        .getAllAdminDeletedUsersListSearchEnable
                                        .value = false;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  if ((value ?? "").isNotEmpty) {
                                  } else {
                                    submittedUserAdminController
                                        .getAllAdminDeletedUsersListSearchEnable
                                        .value = false;
                                  }
                                  return null;
                                },
                                hintText: "Search here",
                                prefixIcon: "assets/images/ic_search.png",
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              const DeletedUserListTab(),
                            ],
                          ),
                      ]))
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }

  /// Admin Common List
  commonList() {
    return Expanded(child: Obx(() {
      List<UserData> getAllAdminUserData =
          submittedUserAdminController.getAllAdminUsersListSearchEnable.value
              ? submittedUserAdminController.getAllAdminUserSearchList
              : submittedUserAdminController.getAllAdminUsersList;
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          submittedUserAdminController.page.value = 1;
          await submittedUserAdminController.hitGetAllAdminApi();
        },
        child: ListView.builder(
            controller: submittedUserAdminController.adminsScroll,
            shrinkWrap: true,
            itemCount: getAllAdminUserData.length,
            itemBuilder: (context, index) {
              UserData model = getAllAdminUserData[index];
              return InkWell(
                onTap: () {
                  Get.toNamed(Routes.adminUsersDetailsScreen, arguments: model);
                },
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
                          child: CustomText(
                        text: model.fullName ?? "N/A",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: isTab() ? 10 : 9,
                      )),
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Status row
                            Row(
                              children: [
                                CustomText(
                                  text: "Status:",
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
                                          text: model.isActive ?? false
                                              ? "Active"
                                              : "Inactive",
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
                        ),
                      )
                    ],
                  ),
                ),
              );
            }),
      );
    }));
  }

  /// Client Common List
  Widget commonList1() {
    return Expanded(child: Obx(() {
      List<UserData> getAllAdminClientData =
          submittedUserAdminController.getAllAdminClientListSearchEnable.value
              ? submittedUserAdminController.getAllAdminClientSearchList
              : submittedUserAdminController.getAllAdminClientList;
      return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            submittedUserAdminController.page.value = 1;

            await submittedUserAdminController.hitGetAllClientApi();
          },
          child: ListView.builder(
            controller: submittedUserAdminController.clientScroll,
            shrinkWrap: true,
            itemCount: getAllAdminClientData.length,
            itemBuilder: (context, index) {
              UserData model = getAllAdminClientData[index];
              return InkWell(
                onTap: () {
                  Get.toNamed(Routes.adminClientsDetailsScreen,
                      arguments: model);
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: model.firstName == null ||
                                      model.firstName == ""
                                  ? "${model.companyName}"
                                  : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                            ),
                            model.isBusinessProfile ?? false
                                ? InkWell(
                                    onTap: () {
                                      showCompanyUsersDialog(
                                        model.businessProfileId?.sId ?? "",
                                        model.businessProfileId?.companyName ??
                                            "Company",
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: pinkColor,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: CustomText(
                                        text: model.companyName ?? "N/A",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: isTab() ? 10 : 9,
                                      ),
                                    ),
                                  )
                                : CustomText(
                                    text: model.companyName ?? "N/A",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                          ],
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
                      SizedBox(
                        width: 1.w,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CustomText(
                                  text: "Status:",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                SizedBox(width: 1.w),
                                Transform.scale(
                                  scale: 0.90,
                                  child: CustomSwitch(
                                    isActive: model.isActive ?? false,
                                    height: 24,
                                    width: 43,
                                    onChanged: (value) {
                                      CustomAlertDialog.showAlertDialog(
                                          onTap: () async {
                                            var newValue =
                                                model.isActive == false
                                                    ? true
                                                    : false;

                                            Get.back();
                                            CustomWidgets.showLoader();
                                            await DioClient().patch(
                                                "${ApiUrls.updateClientIsActive}/${model.sId}",
                                                {
                                                  "isActive": newValue
                                                }).then((value) async {
                                              Get.back();
                                              if (value != null &&
                                                  value.statusCode == 200) {
                                                var response = SingleResponse<
                                                    UserData>.fromJson(
                                                  value.data,
                                                  (json) => UserData.fromJson(
                                                      value.data),
                                                );
                                                if (response.success ?? false) {
                                                  CustomWidgets.successSnackBar(
                                                      content: response.message
                                                          .toString());
                                                  setState(() {
                                                    // Find the user in the list and update isActive
                                                    final userIndex =
                                                        getAllAdminClientData
                                                            .indexWhere((u) =>
                                                                u.sId ==
                                                                model.sId);
                                                    if (userIndex != -1) {
                                                      getAllAdminClientData[
                                                              userIndex]
                                                          .isActive = newValue;
                                                    }
                                                  });
                                                  // submittedUserAdminController
                                                  //     .hitGetAllClientApi();
                                                } else {
                                                  CustomWidgets.errorSnackBar(
                                                      content: response.message
                                                          .toString());
                                                }
                                              } else {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        value!.statusMessage!);
                                              }
                                            });
                                          },
                                          btnText: "Proceed",
                                          title: "Alert",
                                          subTitle:
                                              "Are you sure you want to ${(model.isActive ?? false) ? 'inactive' : 'active'} ${model.firstName} ${model.lastName}?");
                                    },
                                  ),
                                )
                                // RichText(
                                //   text: TextSpan(
                                //     style: TextStyle(
                                //       color: whiteColor,
                                //       fontSize: isTab() ? 5.5.sp : 12,
                                //       fontWeight: FontWeight.w300,
                                //     ),
                                //     children: [
                                //       TextSpan(
                                //         text: model.isActive ?? false
                                //             ? "Active"
                                //             : "Inactive",
                                //         style: const TextStyle(
                                //           fontWeight: FontWeight.bold,
                                //         ),
                                //       ),
                                //     ],
                                //   ),
                                // ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CustomText(
                                  text: "Approve:",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                SizedBox(width: 1.w),
                                Transform.scale(
                                  scale: 0.90,
                                  child: CustomSwitch(
                                    isActive: model.isApproved ?? false,
                                    height: 24,
                                    width: 43,
                                    onChanged: (value) {
                                      CustomAlertDialog.showAlertDialog(
                                          onTap: () async {
                                            var newValue =
                                                model.isApproved == false
                                                    ? true
                                                    : false;
                                            Get.back();
                                            CustomWidgets.showLoader();
                                            await DioClient().put(
                                                "${ApiUrls.approveClient}?id=${model.sId}",
                                                {}).then((value) async {
                                              Get.back();
                                              if (value != null &&
                                                  value.statusCode == 200) {
                                                var response = SingleResponse<
                                                    UserData>.fromJson(
                                                  value.data,
                                                  (json) => UserData.fromJson(
                                                      value.data),
                                                );
                                                if (response.success ?? false) {
                                                  CustomWidgets.successSnackBar(
                                                      content: response.message
                                                          .toString());
                                                  setState(() {
                                                    // Find the user in the list and update isActive
                                                    final userIndex =
                                                        getAllAdminClientData
                                                            .indexWhere((u) =>
                                                                u.sId ==
                                                                model.sId);
                                                    if (userIndex != -1) {
                                                      getAllAdminClientData[
                                                                  userIndex]
                                                              .isApproved =
                                                          newValue;
                                                    }
                                                  });
                                                  // submittedUserAdminController
                                                  //     .hitGetAllClientApi();
                                                } else {
                                                  CustomWidgets.errorSnackBar(
                                                      content: response.message
                                                          .toString());
                                                }
                                              } else {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        value!.statusMessage!);
                                              }
                                            });
                                          },
                                          btnText: "Proceed",
                                          title: "Alert",
                                          subTitle:
                                              "Are you sure you want to approve ${model.firstName} ${model.lastName}?");
                                    },
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ));
    }));
  }

  /// Coordinators Common List
  Widget commonList2() {
    return Expanded(child: Obx(() {
      List<UserData> getAllAdminCoordinatorsData = submittedUserAdminController
              .getAllAdminCoordinatorsListSearchEnable.value
          ? submittedUserAdminController.getAllAdminCoordinatorsSearchList
          : submittedUserAdminController.getAllAdminCoordinatorsList;
      return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            submittedUserAdminController.page.value = 1;

            await submittedUserAdminController.hitGetAllCoordinatorsApi();
          },
          child: ListView.builder(
            controller: submittedUserAdminController.coordinatorsScroll,
            shrinkWrap: true,
            itemCount: getAllAdminCoordinatorsData.length,
            itemBuilder: (context, index) {
              UserData model = getAllAdminCoordinatorsData[index];
              return InkWell(
                onTap: () {
                  Get.toNamed(Routes.adminCoordinatorsDetailsScreen,
                      arguments: model);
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: model.fullName ?? "N/A",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                            ),
                            CustomText(
                              text: "Event: ${model.assignedEvents ?? "N/A"}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                            ),
                          ],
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
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                CustomText(
                                  text: "Status:",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                SizedBox(width: 1.w),
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      color: whiteColor,
                                      fontSize: isTab() ? 5.5.sp : 12,
                                      fontWeight: FontWeight.w300,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: model.isActive ?? false
                                            ? "Active"
                                            : "Inactive",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // Row(
                            //   children: [
                            //     CustomText(
                            //       text: "Added: ",
                            //       textAlign: TextAlign.end,
                            //       textColor: whiteColor,
                            //       fontWeight: FontWeight.w300,
                            //       textSize: isTab() ? 10 : 9,
                            //     ),
                            //     SizedBox(width: 1.w),
                            //     RichText(
                            //       text: TextSpan(
                            //         style: const TextStyle(
                            //           color: whiteColor,
                            //           fontSize: 9,
                            //           fontWeight: FontWeight.w300,
                            //         ),
                            //         children: [
                            //           TextSpan(
                            //             text: CustomWidgets
                            //                 .formattedStringDateTimeWithFormatIOS(
                            //               model.createdAt ?? "",
                            //               "MM/dd/yyyy",
                            //             ),
                            //             style: const TextStyle(
                            //               fontSize: isTab() ? 5.5.sp : 12,
                            //               fontWeight: FontWeight.bold,
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ));
    }));
  }

  /// AdminUser
  void _showAddAdminDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Container(
            width: double.infinity,
            // height: 50.h,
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
                      text: "Add Admin",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: nameController,
                    hintText: "Type here",
                    heading: "Full Name",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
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
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: emailController,
                    heading: "Email",
                    hintText: "abc@xyz.com",
                    textInputType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  // SizedBox(
                  //   height: 2.h,
                  // ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canPositionEdit ?? false,
                          onChanged: (value) {
                            setState(() {
                              canPositionEdit = value;
                            });
                            // setState(() {
                            //   var value =
                            //       userData.isActive == false ? true : false;
                            //   hitUpdateAdminUserIsActiveApi(value: value);
                            // });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to manage Positions Data",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canManageGusto ?? false,
                          onChanged: (value) {
                            setState(() {
                              canManageGusto = value;
                            });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to update HR/Onboarding status",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canUnflagContractors ?? false,
                          onChanged: (value) {
                            setState(() {
                              canUnflagContractors = value;
                            });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to unflag contractors",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canUnrestrictContractors ?? false,
                          onChanged: (value) {
                            setState(() {
                              canUnrestrictContractors = value;
                            });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to unrestrict contractors",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: addAdpLink ?? false,
                          onChanged: (value) {
                            setState(() {
                              addAdpLink = value;
                            });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to Add/Update Onboarding Links",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5.h,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              hitAddUserInfoApi();
                            },
                            color: pinkColor,
                            title: 'Submit',
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: 'Cancel',
                        ))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    ).then((_) {
      canPositionEdit = false;
    });
  }

  hitAddUserInfoApi() async {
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
    var map = {
      "fullName": nameController.text.trim(),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "deviceToken": deviceToken,
      "canPositionEdit": canPositionEdit,
      "canManageGusto": canManageGusto,
      "canUnflagContractors": canUnflagContractors,
      "canUnrestrictContractors": canUnrestrictContractors,
      "addAdpLink": addAdpLink,
      "createdBy": userModel.id
    };
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addAdmin, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          nameController.text = "";
          emailController.text = "";
          phoneController.text = "";
          canPositionEdit = false;
          canManageGusto = false;
          canUnflagContractors = false;
          canUnrestrictContractors = false;
          addAdpLink = false;
          Get.back();
          submittedUserAdminController.hitGetAllAdminApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Client Users
  void _showAddClientsDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          // height: 75.h,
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
                    text: "Add Client",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: firstNameController,
                  hintText: "Type here",
                  heading: "First Name",
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: lastNameController,
                  hintText: "Type here",
                  heading: "Last Name",
                ),
                SizedBox(
                  height: 0.5.h,
                ),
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
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  hintText: "abc@xyz.com",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: companyController,
                  hintText: "Type here",
                  heading: "Company Name",
                ),
                SizedBox(
                  height: 2.h,
                ),
                SizedBox(
                  height: 5.h,
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            hitAddClientsInfoApi();
                          },
                          color: pinkColor,
                          title: 'Submit',
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                        },
                        title: 'Cancel',
                      ))
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  hitAddClientsInfoApi() async {
    if (firstNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return;
    }
    if (lastNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return;
    }
    if (companyController.text.trim().isEmpty &&
        (firstNameController.text.trim().isEmpty ||
            lastNameController.text.trim().isEmpty)) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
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
    var map = {
      "eventId": [],
      "firstName": firstNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "companyName": companyController.text.trim(),
      "deviceToken": deviceToken,
      "createdBy": userModel.id
    };
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addClient, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          firstNameController.text = "";
          lastNameController.text = "";
          emailController.text = "";
          phoneController.text = "";
          companyController.text = "";
          Get.back();
          submittedUserAdminController.hitGetAllClientApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Coordinators users
  void _showAddCoordinatorsDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Container(
            width: double.infinity,
            height: 50.h,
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
                      text: "Add Coordinator",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: nameController,
                    hintText: "Type here",
                    heading: "Full Name",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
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
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: emailController,
                    heading: "Email",
                    hintText: "abc@xyz.com",
                    textInputType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canPositionEdit ?? false,
                          onChanged: (value) {
                            setState(() {
                              canPositionEdit = value;
                            });
                            // setState(() {
                            //   var value =
                            //       userData.isActive == false ? true : false;
                            //   hitUpdateAdminUserIsActiveApi(value: value);
                            // });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to manage Positions Data",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5.h,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              hitAddCoordinatorsInfoApi();
                            },
                            color: pinkColor,
                            title: 'Submit',
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: 'Cancel',
                        ))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    ).then((_) {
      canPositionEdit = false;
      canManageGusto = false;
    });
  }

  hitAddCoordinatorsInfoApi() async {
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
    var map = {
      "eventId": [],
      "fullName": nameController.text.trim(),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "deviceToken": deviceToken,
      "createdBy": userModel.id,
      "canPositionEdit": canPositionEdit,
    };
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addCoordinator, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          nameController.text = "";
          emailController.text = "";
          phoneController.text = "";
          Get.back();
          submittedUserAdminController.hitGetAllCoordinatorsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void _showAddFreelanceECDialog() {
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
                    text: "Add Freelance EC",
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
                        },
                        title: 'Close',
                      )),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            Get.back();
                            hitAddFreelanceECInfoApi();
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
    );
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
      // Get.back();
    }
  }
}
