import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/base_response.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class ManageClientTab extends StatefulWidget {
  final String? id;
  final String eventId;
  const ManageClientTab({super.key, this.id, required this.eventId});

  @override
  State<ManageClientTab> createState() => _ManageClientTabState();
}

class _ManageClientTabState extends State<ManageClientTab> {
  bool isAvailable = false;
  final manageClient = Get.put(ManageClientController());
  List<String> selectedClient = [];
  List<UserData> filterClients = [];

  @override
  void initState() {
    if (widget.id != null && widget.id != '') {
      manageClient.hitGetClientsUser(id: widget.id ?? "");
    }
    manageClient.hitGetSecondaryClients(id: widget.eventId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final clientData = manageClient.getAllClientsModel.value;
      return Column(
        children: [
          widget.id != null && widget.id != ''
              ? Expanded(
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                            border: Border.all(color: shadowColor, width: .5),
                            borderRadius: BorderRadius.circular(4)),
                        child: ListTile(
                          // minTileHeight: 0,
                          leading: CircleAvatar(
                            radius: 4.5.h / 2,
                            backgroundImage: clientData.profileImage != null
                                ? NetworkImage(clientData.profileImage!)
                                : const AssetImage(
                                        'assets/images/ic_user_placeholder.png')
                                    as ImageProvider,
                          ),
                          // title: CustomText(text: "${(clientData.firstName) ?? ""} ${(clientData.firstName) ?? ""}",textSize: 12,textColor: whiteColor,),
                          // subtitle: Row(
                          //   children: [
                          //     CustomText(text: clientData.companyName ?? "",textSize: 9,textColor: shadowColor,),
                          //     SizedBox(width: 1.h,),
                          //     CustomText(text: "Primary",textSize: 9,textColor: lightWhiteColor,),
                          //   ],
                          // ),
                          title: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CustomText(
                                text:
                                    "${(clientData.firstName ?? "")} ${(clientData.lastName) ?? ""}",
                                textSize: 12,
                                textColor: whiteColor,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4.0),
                                child: Image.asset(
                                  'assets/images/ic_star.png',
                                  width: 12,
                                ),
                              ),
                              CustomText(
                                text: clientData.companyName ?? "",
                                textSize: 9,
                                textColor: pinkColor,
                                fontWeight: FontWeight.w500,
                              ),
                              const SizedBox(
                                width: 6,
                              ),
                              const CustomText(
                                text: "Primary",
                                textSize: 9,
                                textColor: lightWhiteColor,
                              ),
                            ],
                          ),
                          subtitle: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CustomText(
                                text:
                                    "Phone: ${PhoneNumberFormatter.formattedPhoneNumber(clientData.mobile ?? "")}",
                                textSize: 9,
                                textColor: shadowColor,
                              ),
                              const SizedBox(
                                  height: 10, child: VerticalDivider()),
                              CustomText(
                                text: "Email: ${(clientData.email ?? "")}",
                                textSize: 9,
                                textColor: lightWhiteColor,
                              ),
                            ],
                          ),
                          // trailing: CustomText(text: clientData.mobile ?? "",textSize: 10,textColor: whiteColor,),
                          // isThreeLine: true,
                          dense: true,
                        ),
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      manageClient.getSecondaryClients.isNotEmpty
                          ? Expanded(
                              child: ListView.builder(
                                itemCount:
                                    manageClient.getSecondaryClients.length,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemBuilder: (BuildContext context, int index) {
                                  final secClient =
                                      manageClient.getSecondaryClients[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: shadowColor, width: .5),
                                        borderRadius: BorderRadius.circular(4)),
                                    child: ListTile(
                                      minTileHeight: 0,

                                      leading: CircleAvatar(
                                        radius: 4.5.h / 2,
                                        backgroundImage: secClient
                                                        .profileImage !=
                                                    null &&
                                                secClient
                                                    .profileImage!.isNotEmpty
                                            ? NetworkImage(
                                                secClient.profileImage!)
                                            : const AssetImage(
                                                    'assets/images/ic_user_placeholder.png')
                                                as ImageProvider<Object>,
                                      ),
                                      // title: CustomText(text: "${(secClient.firstName ?? "")} ${(secClient.lastName ?? "")}",textSize: 12,textColor: whiteColor,),
                                      // subtitle: Row(
                                      //   children: [
                                      //     CustomText(text: secClient.companyName ?? "",textSize: 9,textColor: shadowColor,),
                                      //   ],
                                      // ),
                                      // trailing: CustomText(text: secClient.mobile ?? "",textSize: 10,textColor: whiteColor,),
                                      title: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          CustomText(
                                            text:
                                                "${(secClient.firstName ?? "")} ${(secClient.lastName) ?? ""}",
                                            textSize: 12,
                                            textColor: whiteColor,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4.0),
                                            child: Image.asset(
                                              'assets/images/ic_star.png',
                                              width: 12,
                                            ),
                                          ),
                                          CustomText(
                                            text: secClient.companyName ?? "",
                                            textSize: 9,
                                            textColor: pinkColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ],
                                      ),
                                      subtitle: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          CustomText(
                                            text:
                                                "Phone: ${PhoneNumberFormatter.formattedPhoneNumber(secClient.mobile ?? "")}",
                                            textSize: 9,
                                            textColor: shadowColor,
                                          ),
                                          const SizedBox(
                                              height: 10,
                                              child: VerticalDivider()),
                                          CustomText(
                                            text:
                                                "Email: ${(secClient.email ?? "")}",
                                            textSize: 9,
                                            textColor: lightWhiteColor,
                                          ),
                                        ],
                                      ),
                                      dense: true,
                                    ),
                                  );
                                },
                              ),
                            )
                          : const Expanded(
                              child: Center(
                                  child: CustomText(
                              text: 'No secondary clients added yet!',
                              textColor: whiteColor,
                              textSize: 13,
                              fontWeight: FontWeight.w500,
                            ))),
                    ],
                  ),
                )
              : const Expanded(
                  child: Center(
                      child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: 'No secondary clients added yet!',
                      textColor: whiteColor,
                      textSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    CustomText(
                      text: 'Please add primary client first!',
                      textColor: lightWhiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ))),
          Row(
            children: [
              Expanded(
                child: CustomStrokeBtn(onTap: () => Get.back(), title: "Close"),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: CustomButton(
                    onTap: () async {
                      if (widget.id != null) {
                        showAddSecondaryClient(context, selectedClient);
                        await manageClient.hitGetActiveUser(search: '');
                      } else {
                        CustomWidgets.errorSnackBar(
                            content: "Please assign primary client first.");
                      }
                    },
                    color: pinkColor,
                    title: "Add More Client"),
              ),
            ],
          ),
        ],
      );
    });
  }

  void showAddSecondaryClient(
      BuildContext context, List<String> selectedClient) {
    final searchController = TextEditingController();
    bool sentEmailToClientOnAssign = false;
    Timer? debounceTimer;
    bool isSearching = false;
    // Pre-populate with all clients
    filterClients = manageClient.getSearchActiveClients;

    // Flag to track if the dialog is still active
    bool isDialogActive = true;

    Widget activeClientList(List<UserData> user, bool isLoading) {
      if (isLoading) {
        return const Center(
          child: CircularProgressIndicator(
            color: pinkColor,
          ),
        );
      }

      if (user.isEmpty) {
        return const Center(
          child: CustomText(
            text: "No clients found. Try a different search term.",
            textColor: whiteColor,
            textSize: 12,
            textAlign: TextAlign.center,
          ),
        );
      }

      return Container(
        width: 95.w,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: blackColor.withOpacity(0.6),
          border: Border.all(color: pinkColor, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListView.builder(
          itemCount: user.length,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemBuilder: (BuildContext context, int index) {
            final clientData = user[index];
            final isSelected = selectedClient.contains(clientData.sId);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                border: Border.all(color: shadowColor, width: .5),
                borderRadius: BorderRadius.circular(4),
                color: isSelected
                    ? greenColor.withOpacity(0.4)
                    : Colors.transparent,
              ),
              child: ListTile(
                onTap: () {
                  if (isSelected) {
                    selectedClient.remove(clientData.sId);
                  } else {
                    selectedClient.add(clientData.sId!);
                  }
                  (context as Element).markNeedsBuild();
                },
                leading: CircleAvatar(
                  radius: 4.5.h / 2,
                  backgroundImage: clientData.profileImage != null &&
                          clientData.profileImage!.isNotEmpty
                      ? NetworkImage(clientData.profileImage!)
                      : const AssetImage(
                              'assets/images/ic_user_placeholder.png')
                          as ImageProvider<Object>,
                ),
                title: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CustomText(
                      text:
                          "${(clientData.firstName ?? "")} ${(clientData.lastName) ?? ""}",
                      textSize: 12,
                      textColor: whiteColor,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Image.asset(
                        'assets/images/ic_star.png',
                        width: 12,
                      ),
                    ),
                    CustomText(
                      text: clientData.companyName ?? "",
                      textSize: 9,
                      textColor: pinkColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
                subtitle: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CustomText(
                      text:
                          "Phone: ${(PhoneNumberFormatter.formattedPhoneNumber(clientData.mobile ?? ""))}",
                      textSize: 9,
                      textColor: shadowColor,
                    ),
                    const SizedBox(height: 10, child: VerticalDivider()),
                    CustomText(
                      text: "Email: ${(clientData.email ?? "")}",
                      textSize: 9,
                      textColor: lightWhiteColor,
                    ),
                  ],
                ),
                dense: true,
                isThreeLine: true,
              ),
            );
          },
        ),
      );
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Set up search listener with debounce
            searchController.addListener(() {
              // Skip listener updates if the dialog is no longer active
              if (!isDialogActive) return;

              if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();

              debounceTimer = Timer(const Duration(milliseconds: 500), () {
                // Check if the dialog is still active before proceeding
                if (!isDialogActive) return;

                String searchTerm = searchController.text.trim();
                if (searchTerm.length >= 2) {
                  setState(() {
                    isSearching = true;
                  });

                  manageClient.hitGetActiveUser(search: searchTerm).then((_) {
                    // Check if the dialog is still active before updating state
                    if (!isDialogActive) return;

                    setState(() {
                      filterClients = manageClient.getSearchActiveClients;
                      isSearching = false;
                    });
                  });
                } else if (searchTerm.isEmpty) {
                  setState(() {
                    filterClients = manageClient.getActiveClients;
                    isSearching = false;
                  });
                }
              });
            });

            return AlertDialog(
              contentPadding: EdgeInsets.zero,
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.black,
              content: Material(
                child: Wrap(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: pinkColor, width: 2.0),
                      ),
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: MediaQuery.of(context).size.height * 0.8,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // TextField widget
                          CustomTextField(
                            maxLines: 1,
                            underLine: false,
                            hintText: "Search and Add Clients",
                            controller: searchController,
                            borderColor: pinkColor,
                          ),

                          const SizedBox(height: 16),

                          Expanded(
                            child: activeClientList(filterClients, isSearching),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Checkbox(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                value: sentEmailToClientOnAssign,
                                activeColor: pinkColor,
                                side: const BorderSide(color: whiteColor),
                                onChanged: (bool? value) {
                                  setState(() {
                                    sentEmailToClientOnAssign = value ?? false;
                                  });
                                },
                              ),
                              const Expanded(
                                child: CustomText(
                                  text:
                                      "Send an email to client informing account creation",
                                  textColor: whiteColor,
                                  textSize: 10,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),

                          Row(
                            children: [
                              Expanded(
                                child: CustomStrokeBtn(
                                  onTap: () {
                                    Get.back();
                                    setState(() {
                                      selectedClient.clear();
                                    });
                                  },
                                  title: "Close",
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CustomButton(
                                  onTap: () async {
                                    if (selectedClient.isEmpty) {
                                      CustomWidgets.errorSnackBar(
                                          content:
                                              "Please select at least one client");
                                      return;
                                    }

                                    // Find unapproved clients from selected
                                    List<UserData> unapprovedClients =
                                        filterClients
                                            .where((client) =>
                                                selectedClient
                                                    .contains(client.sId) &&
                                                (client.isApproved == false))
                                            .toList();

                                    if (unapprovedClients.isNotEmpty) {
                                      // Show dialog to approve unapproved clients
                                      CustomAlertDialog.showAlertDialog(
                                          onTap: () async {
                                            // Approve all unapproved clients
                                            await hitApproveMultiClient(
                                              unapprovedClients
                                                  .map((c) =>
                                                      {"id": c.sId ?? ""})
                                                  .toList(),
                                            );
                                            Get.back();
                                            // After approval, assign all selected clients
                                            await manageClient
                                                .hitAssignSecondaryClientApi(
                                                    selectedClient,
                                                    widget.eventId,
                                                    sentEmailToClientOnAssign);
                                            setState(() {
                                              selectedClient.clear();
                                            });
                                          },
                                          title: "Alert!",
                                          btnText: "Verify and Assign",
                                          subTitle:
                                              "The following profiles are not verified. Do you want to veriry and assign?",
                                          additionalWidgets: [
                                            Container(
                                              constraints: BoxConstraints(
                                                  maxHeight: 50.h),
                                              child: SingleChildScrollView(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                    const Center(
                                                      child: CustomText(
                                                        text: "Client Details:",
                                                        textSize: 12,
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    ...unapprovedClients
                                                        .map(
                                                            (client) =>
                                                                Container(
                                                                  margin: const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          6),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          8),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    border: Border.all(
                                                                        color:
                                                                            pinkColor,
                                                                        width:
                                                                            1),
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            12),
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      if (client.companyName !=
                                                                              null &&
                                                                          client
                                                                              .companyName!
                                                                              .isNotEmpty)
                                                                        Row(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            const CustomText(
                                                                              text: "Company: ",
                                                                              textSize: 10,
                                                                              textColor: pinkColor,
                                                                              fontWeight: FontWeight.w500,
                                                                            ),
                                                                            Expanded(
                                                                              child: CustomText(
                                                                                text: client.companyName ?? "",
                                                                                textSize: 10,
                                                                                textColor: whiteColor,
                                                                                fontWeight: FontWeight.w500,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "Name: ",
                                                                            textSize:
                                                                                10,
                                                                            textColor:
                                                                                pinkColor,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                CustomText(
                                                                              text: "${(client.firstName ?? "")} ${(client.lastName) ?? ""}",
                                                                              textSize: 10,
                                                                              textColor: whiteColor,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "Email: ",
                                                                            textSize:
                                                                                10,
                                                                            textColor:
                                                                                pinkColor,
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                CustomText(
                                                                              text: (client.email ?? ""),
                                                                              textSize: 10,
                                                                              textColor: whiteColor,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "Phone: ",
                                                                            textSize:
                                                                                10,
                                                                            textColor:
                                                                                pinkColor,
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                CustomText(
                                                                              text: PhoneNumberFormatter.formattedPhoneNumber(client.mobile ?? ""),
                                                                              textSize: 10,
                                                                              textColor: whiteColor,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                )),
                                                  ],
                                                ),
                                              ),
                                            )
                                          ]);
                                      return;
                                    }

                                    // All clients are approved, proceed as usual
                                    await manageClient
                                        .hitAssignSecondaryClientApi(
                                            selectedClient,
                                            widget.eventId,
                                            sentEmailToClientOnAssign);
                                    setState(() {
                                      selectedClient.clear();
                                    });
                                  },
                                  color: pinkColor,
                                  title: "Assign Client",
                                ),
                              ),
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
        );
      },
    ).then((_) {
      // Mark dialog as inactive
      isDialogActive = false;

      // Clean up when dialog is closed
      debounceTimer?.cancel();
      // searchController.dispose();
    });
  }

  hitApproveMultiClient(List<Map<String, String>> clientIds) async {
    var map = {"ids": clientIds};
    await DioClient()
        .put(ApiUrls.approveMultipleClient, map)
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<BaseResponse>.fromJson(
          value.data,
          (json) => BaseResponse.fromJson(json),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(
              content: "Clients approved successfully!");
          Future.delayed(const Duration(milliseconds: 500));
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}

class ManageClientController extends GetxController {
  var getAllClientsModel = UserData().obs;
  var getSecondaryClients = <UserData>[].obs;
  var getActiveClients = <UserData>[].obs;
  var getSearchActiveClients = <UserData>[].obs;
  UserModel userModel = Get.find<Storage>().restoreUserData();

  late RxBool isFilteringByCompany;

  @override
  void onInit() {
    super.onInit();
    isFilteringByCompany = (userModel.userRole == "client").obs;
  }

  Future<void> hitGetClientsUser({required String id}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.getClient}/$id").then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllClientsModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetSecondaryClients({required String id}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getSecondaryClients}?eventId=$id")
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getSecondaryClients.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetActiveUser({String? search}) async {
    String url = "${ApiUrls.getActiveClients}?search=$search";

    try {
      await DioClient().get(url).then((value) {
        if (value != null) {
          var response = ListResponse<UserData>.fromJson(
            value.data,
            (json) => UserData.fromJson(json),
          );
          if (response.success ?? false) {
            List<UserData> allClients = response.data ?? [];

            if (search == null || search.isEmpty) {
              // Initial load: set both lists to all clients
              getActiveClients.value = allClients;
              getSearchActiveClients.value = allClients;
            } else {
              // Search load: only update search list
              getSearchActiveClients.value = allClients;
            }

            // Apply company filtering only to the search list
            if (isFilteringByCompany.value &&
                getAllClientsModel.value.companyName != null &&
                getAllClientsModel.value.companyName!.isNotEmpty) {
              getSearchActiveClients.value = getSearchActiveClients
                  .where((client) =>
                      client.companyName?.toLowerCase() ==
                      getAllClientsModel.value.companyName?.toLowerCase())
                  .toList();

              if (getSearchActiveClients.isEmpty) {
                getSearchActiveClients.value = allClients;
                isFilteringByCompany.value = false;
              }
            }
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      debugPrint("Error in active user ${e.toString()}");
    }
  }

  Future<void> hitAssignSecondaryClientApi(List<String> clientsId,
      String eventId, bool sentEmailToClientOnAssign) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    try {
      final response = await DioClient().patch(
        "${ApiUrls.assignSecondaryClients}?eventId=$eventId",
        {
          "secUserIds": clientsId,
          "sentEmailToClientOnAssign": sentEmailToClientOnAssign,
        },
      );

      Get.back();
      if (response != null) {
        var parsedResponse = SingleResponse<UserData>.fromJson(
          response.data,
          (json) => UserData.fromJson(json),
        );

        if (parsedResponse.success ?? false) {
          Get.back();
          await hitGetSecondaryClients(id: eventId);

          UserModel userModel = Get.find<Storage>().restoreUserData();

          await Future.wait(clientsId.map((clientId) async {
            UserData clientData =
                getActiveClients.firstWhere((client) => client.sId == clientId);

            String description =
                "${clientData.firstName ?? ''} ${clientData.lastName ?? ''} added to the event as secondary client";

            await DioClient().put("${ApiUrls.addLog}/$eventId", {
              "actionById": userModel.id,
              "userId": clientId,
              "description": description,
            });
          }));

          CustomWidgets.successSnackBar(content: "Clients added successfully!");
        } else {
          CustomWidgets.errorSnackBar(
              content: parsedResponse.message.toString());
        }
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Failed to assign clients: $error");
    }
  }
}
