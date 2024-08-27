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
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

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

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    submittedUserAdminController.hitGetAllAdminApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage("assets/images/ic_loginbg.png"),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7),
                BlendMode.darken,
              ),
            ),
          ),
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
                                submittedUserAdminController
                                    .hitGetAllAdminApi();
                              }
                              if (index == 1) {
                                submittedUserAdminController
                                    .hitGetAllClientApi();
                              }
                              if (index == 2) {
                                await submittedUserAdminController
                                    .hitGetAllCoordinatorsApi();
                                // submittedUserAdminController.hitGetEventApi();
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
                            tabs: const [
                              Tab(
                                text: 'Admins',
                              ),
                              Tab(
                                text: 'Clients',
                              ),
                              Tab(
                                text: 'Coordinators',
                              ),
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
                            Column(
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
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
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        _showAddAdminDialog();
                                      },
                                      child: Container(
                                        height: 5.5.h,
                                        width: 5.5.h,
                                        margin:
                                            const EdgeInsets.only(bottom: 5),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFF00FF),
                                                Color(0xFF8F00FF),
                                              ],
                                              begin: FractionalOffset(0.0, 0.0),
                                              end: FractionalOffset(1.0, 0.0),
                                              stops: [0.0, 1.0],
                                              tileMode: TileMode.clamp),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(color: whiteColor),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.add,
                                            color: whiteColor,
                                            size: 25,
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                commonList(),
                              ],
                            ),
                            Column(
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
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
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    InkWell(
                                      onTap: () => _showAddClientsDialog(),
                                      child: Container(
                                        height: 5.5.h,
                                        width: 5.5.h,
                                        margin:
                                            const EdgeInsets.only(bottom: 5),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFF00FF),
                                                Color(0xFF8F00FF),
                                              ],
                                              begin: FractionalOffset(0.0, 0.0),
                                              end: FractionalOffset(1.0, 0.0),
                                              stops: [0.0, 1.0],
                                              tileMode: TileMode.clamp),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(color: whiteColor),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.add,
                                            color: whiteColor,
                                            size: 25,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Expanded(child: commonList1())
                              ],
                            ),
                            Column(
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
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
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    InkWell(
                                      onTap: () => _showAddCoordinatorsDialog(),
                                      child: Container(
                                        height: 5.5.h,
                                        width: 5.5.h,
                                        margin:
                                            const EdgeInsets.only(bottom: 5),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFF00FF),
                                                Color(0xFF8F00FF),
                                              ],
                                              begin: FractionalOffset(0.0, 0.0),
                                              end: FractionalOffset(1.0, 0.0),
                                              stops: [0.0, 1.0],
                                              tileMode: TileMode.clamp),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(color: whiteColor),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.add,
                                            color: whiteColor,
                                            size: 25,
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                commonList2(),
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
          await submittedUserAdminController.hitGetAllAdminApi();
        },
        child: ListView.builder(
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
                        textSize: 9,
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
                            textSize: 9,
                            maxlines: 1,
                          ),
                          CustomText(
                            text: CustomWidgets.formatMobileNumber(
                                model.mobile ?? ""),
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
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
                                  textSize: 9,
                                ),
                                SizedBox(width: 1.w),
                                // Spacer between label and value
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: whiteColor,
                                        fontSize: 12,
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

                            // Added row
                            // Row(
                            //   children: [
                            //     CustomText(
                            //       text: "Added: ",
                            //       textAlign: TextAlign.end,
                            //       textColor: whiteColor,
                            //       fontWeight: FontWeight.w300,
                            //       textSize: 9,
                            //     ),
                            //     SizedBox(width: 1.w),
                            //     // Spacer between label and value
                            //     Expanded(
                            //       child: RichText(
                            //         text: TextSpan(
                            //           style: const TextStyle(
                            //             color: whiteColor,
                            //             fontSize: 9,
                            //             fontWeight: FontWeight.w300,
                            //           ),
                            //           children: [
                            //             TextSpan(
                            //               text: CustomWidgets
                            //                   .formattedStringDateTimeWithFormatIOS(
                            //                 model.createdAt ?? "",
                            //                 "MM/dd/yyyy",
                            //               ),
                            //               style: const TextStyle(
                            //                 fontSize: 12,
                            //                 fontWeight: FontWeight.bold,
                            //               ),
                            //             ),
                            //           ],
                            //         ),
                            //       ),
                            //     ),
                            //   ],
                            // ),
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
            await submittedUserAdminController.hitGetAllClientApi();
          },
          child: ListView.builder(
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
                              textSize: 9,
                            ),
                            CustomText(
                              text: model.companyName ?? "N/A",
                              textColor: greenColor,
                              fontWeight: FontWeight.w300,
                              textSize: 9,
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
                              textSize: 9,
                              maxlines: 1,
                            ),
                            CustomText(
                              text: CustomWidgets.formatMobileNumber(
                                  model.mobile ?? ""),
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 9,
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
                                  textSize: 9,
                                ),
                                SizedBox(width: 1.w),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      color: whiteColor,
                                      fontSize: 12,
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
                            //       textSize: 9,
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
                            //               fontSize: 12,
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
            await submittedUserAdminController.hitGetAllCoordinatorsApi();
          },
          child: ListView.builder(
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
                              textSize: 9,
                            ),
                            CustomText(
                              text: "Event: ${model.assignedEvents ?? "N/A"}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 9,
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
                              textSize: 9,
                              maxlines: 1,
                            ),
                            CustomText(
                              text: CustomWidgets.formatMobileNumber(
                                  model.mobile ?? ""),
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 9,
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
                                  textSize: 9,
                                ),
                                SizedBox(width: 1.w),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      color: whiteColor,
                                      fontSize: 12,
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
                            //       textSize: 9,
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
                            //               fontSize: 12,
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
      builder: (_) => AlertDialog(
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
                Center(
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
    );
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
    String deviceToken = await NotificationServices().getDeviceToken();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var map = {
      "fullName": nameController.text.trim(),
      "mobile": phoneController.text.trim(),
      "email": emailController.text.trim(),
      "deviceToken": deviceToken,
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
          height: 75.h,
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
                Center(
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
    String deviceToken = await NotificationServices().getDeviceToken();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var map = {
      "eventId": [],
      "firstName": firstNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "email": emailController.text.trim(),
      "mobile": phoneController.text.trim(),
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
      builder: (_) => AlertDialog(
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
                Center(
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
    );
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
    String deviceToken = await NotificationServices().getDeviceToken();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var map = {
      "eventId": [],
      "fullName": nameController.text.trim(),
      "mobile": phoneController.text.trim(),
      "email": emailController.text.trim(),
      "deviceToken": deviceToken,
      "createdBy": userModel.id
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
}
