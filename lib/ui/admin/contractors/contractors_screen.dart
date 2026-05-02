import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_dialog.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/widget/add_event_icon.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_three_option_menu.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:sizer/sizer.dart';

import '../home/approved_events/helpers/sms_consent_helper.dart';
import '../widget/controller/text_message_dialog_controller.dart';
import '../widget/edit_contractor_dialog.dart';
import '../widget/contractor_compliance_status_widget.dart';
import '../widget/bulk_edit_contractors_dialog.dart';

class ContractorsScreen extends StatefulWidget {
  const ContractorsScreen({super.key});

  @override
  State<ContractorsScreen> createState() => _ContractorsScreenState();
}

class _ContractorsScreenState extends State<ContractorsScreen> {
  final submittedContractorsController = Get.put(SubmitContractors());
  final onboardingController = Get.put(OnboardingController());
  UserModel? userModel;
  List<String> selectedFilters = [];
  // List<String> selectedContractorTypeFilters = [];
  String? searchQuery;
  final airportFilterController = Get.put(AirportFilterController());
  bool isLoading = true;

  // Mapping between the display names and filter values
  Map<String, String> filterMapping = {
    'Name': 'name',
    'Roles': 'rolesWorked',
    'Location': 'city',
    'Certifications': 'certifications',
    'Only Flagged': 'isFlagged',
    'Exclude Flagged': 'hideFlagged',
    'Contractor ID': 'profileId',
    'WorkMarket ID': 'workBookId',
    'Accepted Agreement': 'isAgreementAccepted',
    'Pending Agreement': 'isAgreementPending',
    'Accepted SMS Consent': 'isSMSAccepted',
    'Pending SMS Consent': 'isSMSPending',
  };

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData();
    submittedContractorsController.page.value = 1;

    airportFilterController.airportRadius.value = 50;
    airportFilterController.preferredSelectedAirport.clear();
    airportFilterController.otherSelectedAirport.clear();
    airportFilterController.isSameAirport.value = false;
    // selectedFilters = ['name', 'rolesWorked', 'city', 'certifications'];

    submittedContractorsController.isMultiSelectMode.value = false;
    submittedContractorsController.selectedContractorIds.clear();

    _loadInitialData();
    super.initState();
  }

  Future<void> _loadInitialData() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      // Load contractors and positions data
      await Future.wait<void>([
        submittedContractorsController.hitGetAllContractorsApi(),
        onboardingController.hitGetPositionsApi(showLoader: false),
      ]);

      if (mounted) {
        setState(() {
          isLoading = false;
        });

        // Load airports after main data is loaded
        WidgetsBinding.instance.addPostFrameCallback((_) {
          airportFilterController.hitGetAllAirportsApi();
        });
      }
    } catch (error) {
      debugPrint("Error loading initial data: $error");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        CustomWidgets.errorSnackBar(
          content: "Failed to load contractors. Please try again.",
        );
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    submittedContractorsController.additionalAirports.clear();
    submittedContractorsController.localAirports.clear();
    submittedContractorsController.getAllContractorsListSearchEnable.value =
        false;
    super.dispose();
  }

  String? selectedItem;
  TextEditingController searchController = TextEditingController();

  Future<void> _refreshList() async {
    String filters = selectedFilters.join(',');
    await submittedContractorsController.hitGetAllContractorsApi(
      showLoader: true,
      search: searchController.text.isNotEmpty ? searchController.text : null,
      filter: filters,
      isContractorFlagged: selectedFilters.contains('isFlagged')
          ? true
          : selectedFilters.contains('hideFlagged')
              ? false
              : null,
      contractorType: submittedContractorsController
              .selectedContractorTypeFilters.isNotEmpty
          ? submittedContractorsController.selectedContractorTypeFilters
              .join(',')
          : null,
      isAgreementAccepted:
          selectedFilters.contains('isAgreementAccepted') ? true : null,
      isAgreementPending:
          selectedFilters.contains('isAgreementPending') ? true : null,
      isSMSAccepted: selectedFilters.contains('isSMSAccepted') ? true : null,
      isSMSPending: selectedFilters.contains('isSMSPending') ? true : null,
      workBookId: selectedFilters.contains('workBookId') ? true : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      floatingActionButton: Obx(() {
        if (submittedContractorsController.selectedContractorIds.isNotEmpty) {
          return InkWell(
            onTap: () {
              BulkEditContractorsDialog.show(context,
                  contractorController: submittedContractorsController);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFF00FF),
                      Color(0xFF8F00FF),
                    ],
                    begin: FractionalOffset(0.0, 0.0),
                    end: FractionalOffset(1.0, 0.0),
                    stops: [0.0, 1.0],
                    tileMode: TileMode.clamp),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit, color: whiteColor),
                  const SizedBox(width: 8),
                  Text(
                      "Bulk Edit (${submittedContractorsController.selectedContractorIds.length})",
                      style: const TextStyle(color: whiteColor)),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      }),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Contractors",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Center(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: searchController,
                              iscrossbtn: true,
                              onSumbit: (value) {
                                if ((value ?? "").isNotEmpty) {
                                  submittedContractorsController
                                      .getAllContractorsListSearchEnable
                                      .value = true;

                                  String filters = selectedFilters.join(',');
                                  submittedContractorsController.page.value = 1;
                                  submittedContractorsController
                                      .hitGetAllContractorsApi(
                                    search: value ?? "",
                                    filter: filters,
                                    isContractorFlagged:
                                        selectedFilters.contains('isFlagged')
                                            ? true
                                            : selectedFilters
                                                    .contains('hideFlagged')
                                                ? false
                                                : null,
                                    contractorType:
                                        submittedContractorsController
                                                .selectedContractorTypeFilters
                                                .isNotEmpty
                                            ? submittedContractorsController
                                                .selectedContractorTypeFilters
                                                .join(',')
                                            : null,
                                    workBookId:
                                        selectedFilters.contains('workBookId')
                                            ? true
                                            : null,
                                  );
                                } else {
                                  submittedContractorsController
                                      .getAllContractorsListSearchEnable
                                      .value = false;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                if ((value ?? "").isNotEmpty) {
                                } else {
                                  submittedContractorsController
                                      .getAllContractorsListSearchEnable
                                      .value = false;
                                }
                                return null;
                              },
                              hintText: "Search here",
                              onTapDown: (tapDownDetails) {
                                _showFilterOptions(
                                    tapDownDetails.globalPosition);
                              },
                              prefixIcon: "assets/images/ic_search.png",
                              suffixIcon: "assets/images/sort.png",
                            ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          AddEventIcon(
                            onTap: () async {
                              onboardingController.fetchThirdPartyContractors();
                              OnboardingController.isDataSavedGlobal = false;
                              await Get.toNamed(Routes.onboardingScreen,
                                  arguments: {"isFromLogin": false});
                              if (OnboardingController.isDataSavedGlobal) {
                                _loadInitialData();
                              }
                            },
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          GestureDetector(
                            onTap: () {
                              submittedContractorsController
                                      .isMultiSelectMode.value =
                                  !submittedContractorsController
                                      .isMultiSelectMode.value;
                              if (!submittedContractorsController
                                  .isMultiSelectMode.value) {
                                submittedContractorsController
                                    .selectedContractorIds
                                    .clear();
                              }
                            },
                            child: Obx(() => Container(
                                  height: 48,
                                  width: 48,
                                  decoration: BoxDecoration(
                                    color: submittedContractorsController
                                            .isMultiSelectMode.value
                                        ? pinkColor
                                        : blackColor.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: whiteColor, width: 1.5),
                                  ),
                                  child: Center(
                                    child: Icon(Icons.checklist,
                                        color: whiteColor,
                                        size: isTab() ? 28 : 25),
                                  ),
                                )),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          GestureDetector(
                            onTapDown: (tap) async {
                              // get the position of the tap
                              showMenuOptions(tap.globalPosition);
                              // showThreeOptionsDialog(
                              //     tap.globalPosition, Contractor());
                            },
                            child: Container(
                              height: 5.0.h,
                              width: 4.5.h,
                              // margin: const EdgeInsets.only(bottom: 5),
                              decoration: BoxDecoration(
                                color: blackColor.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: whiteColor, width: 1.5),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.more_vert,
                                  color: whiteColor,
                                  size: isTab() ? 30 : 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Obx(
                      () => Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () =>
                                showAirportFilterDialog(context, onTap: () {
                              Get.back();
                              submittedContractorsController
                                  .hitGetAllContractorsApi();
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: pinkColor,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.airplanemode_active,
                                      color: whiteColor, size: 3.h),
                                  SizedBox(
                                      height: 3.h,
                                      child: const VerticalDivider()),
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: whiteColor,
                                      ),
                                      child: CustomText(
                                        text:
                                            "${airportFilterController.airportRadius.value} km",
                                        textSize: 10,
                                        textColor: pinkColor,
                                      ))
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <dynamic>{
                                ...airportFilterController
                                    .preferredSelectedAirport,
                                ...airportFilterController.otherSelectedAirport
                              }
                                  .map(
                                    (e) => Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: pinkColor,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border:
                                              Border.all(color: whiteColor)),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          CustomText(
                                              text: e.airportCode ?? "",
                                              textColor: whiteColor,
                                              textSize: 9),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          if (airportFilterController
                                  .preferredSelectedAirport.isNotEmpty ||
                              airportFilterController
                                  .otherSelectedAirport.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: whiteColor,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  airportFilterController
                                      .preferredSelectedAirport
                                      .clear();
                                  airportFilterController.otherSelectedAirport
                                      .clear();
                                  airportFilterController.airportRadius.value =
                                      50;
                                  airportFilterController.isSameAirport.value =
                                      false;
                                  await submittedContractorsController
                                      .hitGetAllContractorsApi();
                                },
                              ),
                            ),
                          Obx(() {
                            final ctrl = submittedContractorsController;
                            if (!ctrl.isMultiSelectMode.value) {
                              return const SizedBox.shrink();
                            }
                            final contractors =
                                ctrl.getAllContractorsList.toList();
                            final bool allSelected = contractors.isNotEmpty &&
                                contractors.every((c) =>
                                    ctrl.selectedContractorIds.contains(c.id));
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomText(
                                  text: "Select All Loaded",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 12 : 11,
                                ),
                                Checkbox(
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  activeColor: pinkColor,
                                  side: const BorderSide(color: pinkColor),
                                  value: allSelected,
                                  onChanged: (val) {
                                    if (val == true) {
                                      for (var c in contractors) {
                                        if (c.id != null &&
                                            !ctrl.selectedContractorIds
                                                .contains(c.id)) {
                                          ctrl.selectedContractorIds.add(c.id!);
                                        }
                                      }
                                    } else {
                                      for (var c in contractors) {
                                        if (c.id != null) {
                                          ctrl.selectedContractorIds
                                              .remove(c.id);
                                        }
                                      }
                                    }
                                  },
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    // Display the selected filters using the filterMapping
                    if (selectedFilters.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: CustomText(
                                text:
                                    "Selected Filters: ${selectedFilters.map((filter) => filterMapping.keys.firstWhere((key) => filterMapping[key] == filter)).join(', ')}",
                                textSize: 10,
                                textColor: whiteColor,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: InkWell(
                              child: const Icon(
                                Icons.close,
                                color: whiteColor,
                                size: 20,
                              ),
                              onTap: () {
                                setState(() {
                                  selectedFilters.clear();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    SizedBox(
                      height: 1.h,
                    ),
                    commonList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showContractorTypeFilterMenu(TapDownDetails details) {
    showMenu(
      color: blackColor,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: pinkColor)),
      context: context,
      position: RelativeRect.fromLTRB(
        details.globalPosition.dx,
        details.globalPosition.dy,
        details.globalPosition.dx,
        details.globalPosition.dy,
      ),
      items: [
        PopupMenuItem(
          onTap: () {
            setState(() {
              if (submittedContractorsController.selectedContractorTypeFilters
                  .contains("w2")) {
                submittedContractorsController.selectedContractorTypeFilters
                    .remove("w2");
              } else {
                submittedContractorsController.selectedContractorTypeFilters
                    .add("w2");
              }
              showContractorTypeFilterMenu(details);
            });
          },
          value: "w2",
          child: Row(
            children: [
              Checkbox(
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

                  // checkColor: pinkColor,
                  activeColor: pinkColor,
                  side: BorderSide(color: pinkColor),
                  value: submittedContractorsController
                      .selectedContractorTypeFilters
                      .contains("w2"),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .add("w2");
                      } else {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .remove("w2");
                      }
                      Navigator.pop(context);
                      showContractorTypeFilterMenu(details);
                    });
                  }),
              SizedBox(width: 0.5.h),
              CustomText(
                text: "W2",
                textSize: 10,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "1099",
          onTap: () {
            setState(() {
              if (submittedContractorsController.selectedContractorTypeFilters
                  .contains("1099")) {
                submittedContractorsController.selectedContractorTypeFilters
                    .remove("1099");
              } else {
                submittedContractorsController.selectedContractorTypeFilters
                    .add("1099");
              }
              // Navigator.pop(context);
              showContractorTypeFilterMenu(details);
            });
          },
          child: Row(
            children: [
              Checkbox(
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

                  // checkColor: pinkColor,
                  activeColor: pinkColor,
                  side: BorderSide(color: pinkColor),
                  value: submittedContractorsController
                      .selectedContractorTypeFilters
                      .contains("1099"),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .add("1099");
                      } else {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .remove("1099");
                      }
                      Navigator.pop(context);

                      showContractorTypeFilterMenu(details);
                    });
                  }),
              SizedBox(width: 0.5.h),
              CustomText(
                text: "1099",
                textSize: 10,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "v.c",
          onTap: () {
            setState(() {
              if (submittedContractorsController.selectedContractorTypeFilters
                  .contains("v.c")) {
                submittedContractorsController.selectedContractorTypeFilters
                    .remove("v.c");
              } else {
                submittedContractorsController.selectedContractorTypeFilters
                    .add("v.c");
              }
              // Navigator.pop(context);
              showContractorTypeFilterMenu(details);
            });
          },
          child: Row(
            children: [
              Checkbox(
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

                  // checkColor: pinkColor,
                  activeColor: pinkColor,
                  side: BorderSide(color: pinkColor),
                  value: submittedContractorsController
                      .selectedContractorTypeFilters
                      .contains("v.c"),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .add("v.c");
                      } else {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .remove("v.c");
                      }
                      Navigator.pop(context);

                      showContractorTypeFilterMenu(details);
                    });
                  }),
              SizedBox(width: 0.5.h),
              CustomText(
                text: "V.C",
                textSize: 10,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "OutSource",
          onTap: () {
            setState(() {
              if (submittedContractorsController.selectedContractorTypeFilters
                  .contains("OutSource")) {
                submittedContractorsController.selectedContractorTypeFilters
                    .remove("OutSource");
              } else {
                submittedContractorsController.selectedContractorTypeFilters
                    .add("OutSource");
              }
              // Navigator.pop(context);
              showContractorTypeFilterMenu(details);
            });
          },
          child: Row(
            children: [
              Checkbox(
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

                  // checkColor: pinkColor,
                  activeColor: pinkColor,
                  side: BorderSide(color: pinkColor),
                  value: submittedContractorsController
                      .selectedContractorTypeFilters
                      .contains("OutSource"),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .add("OutSource");
                      } else {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .remove("OutSource");
                      }
                      Navigator.pop(context);

                      showContractorTypeFilterMenu(details);
                    });
                  }),
              SizedBox(width: 0.5.h),
              CustomText(
                text: "OutSource",
                textSize: 10,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: "ThirdParty",
          onTap: () {
            setState(() {
              if (submittedContractorsController.selectedContractorTypeFilters
                  .contains("ThirdParty")) {
                submittedContractorsController.selectedContractorTypeFilters
                    .remove("ThirdParty");
              } else {
                submittedContractorsController.selectedContractorTypeFilters
                    .add("ThirdParty");
              }
              // Navigator.pop(context);
              showContractorTypeFilterMenu(details);
            });
          },
          child: Row(
            children: [
              Checkbox(
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

                  // checkColor: pinkColor,
                  activeColor: pinkColor,
                  side: BorderSide(color: pinkColor),
                  value: submittedContractorsController
                      .selectedContractorTypeFilters
                      .contains("ThirdParty"),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .add("ThirdParty");
                      } else {
                        submittedContractorsController
                            .selectedContractorTypeFilters
                            .remove("ThirdParty");
                      }
                      Navigator.pop(context);

                      showContractorTypeFilterMenu(details);
                    });
                  }),
              SizedBox(width: 0.5.h),
              CustomText(
                text: "Third Party",
                textSize: 10,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
      ],
    ).then((_) {
      _refreshList();
    });
  }

  PopupMenuItem<String> _buildFilterItem(
      String title, String filterKey, dynamic offset) {
    return PopupMenuItem<String>(
      padding: EdgeInsets.zero,
      child: ListTile(
        horizontalTitleGap: 0,
        minTileHeight: 0,
        title: CustomText(
          text: title,
          textSize: 10,
          textColor: whiteColor,
        ),
        leading: Checkbox(
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          value: selectedFilters.contains(filterKey),
          activeColor: pinkColor,
          side: const BorderSide(color: pinkColor),
          onChanged: (bool? value) {
            setState(() {
              if (value == true) {
                selectedFilters.add(filterKey);
              } else {
                selectedFilters.remove(filterKey);
              }
            });
            Navigator.pop(context);
            _showFilterOptions(offset);
          },
        ),
      ),
    );
  }

  void _showFilterOptions(dynamic offset) {
    showMenu(
      context: context,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      color: blackColor,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: pinkColor)),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          height: 30,
          padding: const EdgeInsets.only(left: 16, bottom: 8, top: 8),
          child: const CustomText(
            text: "Search Filters",
            textSize: 12,
            textColor: pinkColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        _buildFilterItem('Name', 'name', offset),
        _buildFilterItem('Roles', 'rolesWorked', offset),
        _buildFilterItem('City', 'city', offset),
        _buildFilterItem('Certifications', 'certifications', offset),
        _buildFilterItem('Contractor ID', 'profileId', offset),
        _buildFilterItem('WorkMarket ID', 'workBookId', offset),

        const PopupMenuItem<String>(
          enabled: false,
          height: 16,
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Divider(color: whiteColor, thickness: 0.5),
        ),

        PopupMenuItem<String>(
          enabled: false,
          height: 30,
          padding: const EdgeInsets.only(left: 16, bottom: 8, top: 8),
          child: const CustomText(
            text: "Filters",
            textSize: 12,
            textColor: pinkColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        _buildFilterItem('Exclude Flagged', 'hideFlagged', offset),
        _buildFilterItem('Only Flagged', 'isFlagged', offset),
        _buildFilterItem('Accepted Agreement', 'isAgreementAccepted', offset),
        _buildFilterItem('Pending Agreement', 'isAgreementPending', offset),
        _buildFilterItem('Accepted SMS Consent', 'isSMSAccepted', offset),
        _buildFilterItem('Pending SMS Consent', 'isSMSPending', offset),

        const PopupMenuItem<String>(
          enabled: false,
          height: 16,
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Divider(color: whiteColor, thickness: 0.5),
        ),

        PopupMenuItem(
          enabled: false,
          child: InkWell(
            onTapDown: (details) {
              showContractorTypeFilterMenu(details);
            },
            child: Obx(
              () => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: pinkColor),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListTile(
                  // horizontalTitleGap: 0,
                  minTileHeight: 0,
                  title: CustomText(
                    text: submittedContractorsController
                            .selectedContractorTypeFilters.isNotEmpty
                        ? "Contractor Type: ${submittedContractorsController.selectedContractorTypeFilters.length == 1 ? submittedContractorsController.selectedContractorTypeFilters[0] : "Multiple"}"
                        : 'Contractor Type',
                    textColor: whiteColor,
                    textSize: 10,
                  ),
                  trailing: const Icon(
                    Icons.arrow_drop_down,
                    color: whiteColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Clear filter
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            horizontalTitleGap: 0,
            minTileHeight: 0,
            trailing: InkWell(
              onTap: () {
                if (selectedFilters.isEmpty &&
                    submittedContractorsController
                        .selectedContractorTypeFilters.isEmpty) {
                  return;
                }
                selectedFilters.clear();
                submittedContractorsController.selectedContractorTypeFilters
                    .clear();
                Navigator.pop(context);
                _showFilterOptions(offset);

                submittedContractorsController.hitGetAllContractorsApi();
              },
              child: const CustomText(
                text: "Clear all",
                underline: true,
                textSize: 11,
                textColor: whiteColor,
              ),
            ),
          ),
        )
      ],
    ).then((_) {
      submittedContractorsController.hitGetAllContractorsApi(
        filter: selectedFilters.join(','),
        isContractorFlagged: selectedFilters.contains('isFlagged')
            ? true
            : selectedFilters.contains('hideFlagged')
                ? false
                : null,
        contractorType: submittedContractorsController
                .selectedContractorTypeFilters.isNotEmpty
            ? submittedContractorsController.selectedContractorTypeFilters
                .join(',')
            : null,
        isAgreementAccepted:
            selectedFilters.contains('isAgreementAccepted') ? true : null,
        isAgreementPending:
            selectedFilters.contains('isAgreementPending') ? true : null,
        isSMSAccepted: selectedFilters.contains('isSMSAccepted') ? true : null,
        isSMSPending: selectedFilters.contains('isSMSPending') ? true : null,
        workBookId: selectedFilters.contains('workBookId') ? true : null,
      );
    });
  }

  // hitUpdateContractorsIsApproveApi({value}) async {
  //   CustomWidgets.showLoader();
  //   await DioClient().patch(
  //     "${ApiUrls.approveContractor}/$value",
  //     {},
  //   ).then((value) {
  //     Get.back();
  //     if (value != null) {
  //       var response = SingleResponse<UserData>.fromJson(
  //         value.data,
  //             (json) => UserData.fromJson(value.data),
  //       );
  //       if (response.success ?? false) {
  //         CustomWidgets.successSnackBar(content: response.message.toString());
  //         await Future.delayed(const Duration(milliseconds: 700));
  //
  //         WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //         submittedContractorsController.hitGetAllContractorsApi();
  //           Get.back();
  //         });
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }else {
  //       CustomWidgets.errorSnackBar(content: value!.statusMessage!);
  //     }
  //   });
  // }

  // void _showEditDialog(Contractor userModel) {
  //   TextEditingController nameController = TextEditingController();
  //   TextEditingController lastNameController = TextEditingController();
  //   TextEditingController middleNameController = TextEditingController();
  //   TextEditingController emailController = TextEditingController();
  //   TextEditingController numberController = TextEditingController();
  //   TextEditingController addressController = TextEditingController();
  //   TextEditingController cityController = TextEditingController();
  //   TextEditingController stateController = TextEditingController();
  //   TextEditingController postalCodeController = TextEditingController();
  //   TextEditingController companyNameController = TextEditingController();
  //   TextEditingController preferredNameController = TextEditingController();
  //   // TextEditingController einNumberController = TextEditingController();
  //   submittedContractorsController.selectedPlaces.clear();
  //   submittedContractorsController.additionalAirports.clear();
  //   submittedContractorsController.localAirports.clear();
  //   bool showCompanyDropdown = false;
  //   List<ThirdPartyContractor> filteredThirdPartyContractors = [];
  //   bool isLoadingCompanies = false;
  //   if (userModel.contractorType == "outSource") {
  //     onboardingController.fetchThirdPartyContractors();
  //   }

  //   nameController.text = (userModel.firstName ?? "");
  //   lastNameController.text = (userModel.lastName ?? "");
  //   middleNameController.text = (userModel.middleName ?? "");
  //   emailController.text = CustomWidgets.getDisplayEmail(userModel.email);
  //   numberController.text =
  //       CustomWidgets.formatMobileNumber(userModel.mobile ?? "");
  //   addressController.text = userModel.mailingAddress ?? "";
  //   cityController.text = userModel.city ?? "";
  //   stateController.text = userModel.state ?? "";
  //   postalCodeController.text = userModel.zipCode ?? "";
  //   companyNameController.text = userModel.companyName ?? "";
  //   preferredNameController.text = userModel.preferredName ?? "";
  //   // userModel.preferredAirports?.forEach((airport) {
  //   //   submittedContractorsController.selectedPlaces.add({
  //   //     "name": airport.value ?? "",
  //   //     "type": airport.type ?? "",
  //   //   });
  //   // });
  //   userModel.preferredAirportIds?.forEach((airportId) {
  //     if (airportId.id is Id) {
  //       final Id id = airportId.id as Id;
  //       submittedContractorsController.localAirports.add(
  //         Airport(
  //           id: id.id,
  //           airportName: id.airportName,
  //           city: id.city,
  //           state: id.state,
  //           airportCode: id.airportCode,
  //           airportLocation: id.airportLocation,
  //           isDeleted: id.isDeleted,
  //           status: id.status,
  //           createdAt: id.createdAt,
  //           updatedAt: id.updatedAt,
  //           radius:
  //               airportId.radius?.toInt() ?? 50, // using radius from AirportId
  //         ),
  //       );
  //     }
  //   });
  //   userModel.additionalAirportIds?.forEach((airportId) {
  //     if (airportId.id is Id) {
  //       final Id id = airportId.id as Id;
  //       submittedContractorsController.additionalAirports.add(
  //         Airport(
  //           id: id.id,
  //           airportName: id.airportName,
  //           city: id.city,
  //           state: id.state,
  //           airportCode: id.airportCode,
  //           airportLocation: id.airportLocation,
  //           isDeleted: id.isDeleted,
  //           status: id.status,
  //           createdAt: id.createdAt,
  //           updatedAt: id.updatedAt,
  //           radius:
  //               airportId.radius?.toInt() ?? 50, // using radius from AirportId
  //         ),
  //       );
  //     }
  //   });

  //   // einNumberController.text = (userModel.einNumber ?? '').toString();

  //   bool validate() {
  //     if (nameController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter first name");
  //       return false;
  //     }
  //     if (lastNameController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter last name");
  //       return false;
  //     }
  //     if (emailController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter email");
  //       return false;
  //     }
  //     if (!CustomWidgets.validateEmail(emailController.text.trim())) {
  //       CustomWidgets.errorSnackBar(content: "Please enter valid email");
  //       return false;
  //     }
  //     if (numberController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter phone number");
  //       return false;
  //     }
  //     if (numberController.text.length < 10) {
  //       CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
  //       return false;
  //     }
  //     // if (addressController.text.trim().isEmpty) {
  //     //   CustomWidgets.errorSnackBar(content: "Please enter mailing address");
  //     //   return false;
  //     // }
  //     if (cityController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter city");
  //       return false;
  //     }
  //     if (stateController.text.trim().isEmpty) {
  //       CustomWidgets.errorSnackBar(content: "Please enter state");
  //       return false;
  //     }
  //     // if (postalCodeController.text.trim().isEmpty) {
  //     //   CustomWidgets.errorSnackBar(content: "Please enter zip code");
  //     //   return false;
  //     // }
  //     if (submittedContractorsController.localAirports.isEmpty) {
  //       CustomWidgets.errorSnackBar(
  //           content: "At least 1 preferred airport is required");
  //       return false;
  //     }

  //     return true;
  //   }

  //   showDialog(
  //     context: Get.context!,
  //     builder: (_) => AlertDialog(
  //       contentPadding: EdgeInsets.zero,
  //       insetPadding: EdgeInsets.zero,
  //       backgroundColor: Colors.black,
  //       content: Container(
  //         width: double.infinity,
  //         height: 75.h,
  //         margin: const EdgeInsets.all(15),
  //         decoration: BoxDecoration(
  //             color: blackColor,
  //             borderRadius: BorderRadius.circular(6),
  //             border: Border.all(color: pinkColor, width: 1)),
  //         padding: const EdgeInsets.all(15),
  //         child: Column(
  //           children: [
  //             const Center(
  //               child: CustomText(
  //                 text: "Edit Contractor",
  //                 textColor: whiteColor,
  //                 textSize: 15,
  //               ),
  //             ),
  //             SizedBox(
  //               height: 1.h,
  //             ),
  //             Expanded(
  //               child: SingleChildScrollView(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     CustomTextField(
  //                       controller: nameController,
  //                       hintText: "Type here",
  //                       heading: "First Name",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: middleNameController,
  //                       hintText: "Type here",
  //                       heading: "Middle Name",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: lastNameController,
  //                       hintText: "Type here",
  //                       heading: "Last Name",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: preferredNameController,
  //                       hintText: "Type here",
  //                       heading: "Preferred Name",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     if ((userModel.companyName != null &&
  //                             userModel.companyName!.isNotEmpty) ||
  //                         userModel.contractorType == "thirdParty" ||
  //                         userModel.contractorType == "outSource")
  //                       Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           if (userModel.contractorType == "outSource")
  //                             StatefulBuilder(
  //                               builder: (BuildContext context,
  //                                   StateSetter setModalState) {
  //                                 return Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     Text(
  //                                       "Company",
  //                                       style: TextStyle(
  //                                         color: Colors.white,
  //                                         fontWeight: FontWeight.w300,
  //                                         fontSize: 12.sp,
  //                                       ),
  //                                     ),
  //                                     SizedBox(height: .5.h),
  //                                     Container(
  //                                       decoration: BoxDecoration(
  //                                         borderRadius:
  //                                             BorderRadius.circular(5),
  //                                         border: Border.all(color: whiteColor),
  //                                       ),
  //                                       child: Column(
  //                                         children: [
  //                                           TextFormField(
  //                                             controller: companyNameController,
  //                                             style: TextStyle(
  //                                               color: Colors.white,
  //                                               fontSize:
  //                                                   isTab() ? 8.sp : 12.sp,
  //                                               fontWeight: FontWeight.w400,
  //                                             ),
  //                                             decoration: InputDecoration(
  //                                               border: InputBorder.none,
  //                                               hintText:
  //                                                   "Search business name",
  //                                               hintStyle: TextStyle(
  //                                                 color: Colors.grey,
  //                                                 fontSize:
  //                                                     isTab() ? 8.sp : 12.sp,
  //                                                 fontWeight: FontWeight.w400,
  //                                               ),
  //                                               contentPadding:
  //                                                   const EdgeInsets.symmetric(
  //                                                 horizontal: 15,
  //                                                 vertical: 12,
  //                                               ),
  //                                               suffixIcon: const Icon(
  //                                                 Icons.arrow_drop_down,
  //                                                 color: Colors.white,
  //                                               ),
  //                                             ),
  //                                             onTap: () async {
  //                                               if (onboardingController
  //                                                   .thirdPartyContractors
  //                                                   .isEmpty) {
  //                                                 setModalState(() {
  //                                                   isLoadingCompanies = true;
  //                                                   showCompanyDropdown = true;
  //                                                 });

  //                                                 await onboardingController
  //                                                     .fetchThirdPartyContractors();
  //                                               }

  //                                               setModalState(() {
  //                                                 filteredThirdPartyContractors =
  //                                                     List.from(onboardingController
  //                                                         .thirdPartyContractors);
  //                                                 showCompanyDropdown = true;
  //                                                 isLoadingCompanies = false;
  //                                               });
  //                                             },
  //                                             onChanged: (value) async {
  //                                               if (value.isEmpty) {
  //                                                 if (onboardingController
  //                                                     .thirdPartyContractors
  //                                                     .isEmpty) {
  //                                                   setModalState(() {
  //                                                     isLoadingCompanies = true;
  //                                                     showCompanyDropdown =
  //                                                         true;
  //                                                   });

  //                                                   await onboardingController
  //                                                       .fetchThirdPartyContractors();
  //                                                 }

  //                                                 setModalState(() {
  //                                                   filteredThirdPartyContractors =
  //                                                       List.from(
  //                                                           onboardingController
  //                                                               .thirdPartyContractors);
  //                                                   isLoadingCompanies = false;
  //                                                   showCompanyDropdown = true;
  //                                                 });
  //                                               } else {
  //                                                 setModalState(() {
  //                                                   filteredThirdPartyContractors =
  //                                                       onboardingController
  //                                                           .thirdPartyContractors
  //                                                           .where((contractor) =>
  //                                                               contractor
  //                                                                   .companyName
  //                                                                   ?.toLowerCase()
  //                                                                   .contains(value
  //                                                                       .toLowerCase()) ??
  //                                                               false)
  //                                                           .toList();
  //                                                   showCompanyDropdown = true;
  //                                                 });
  //                                               }
  //                                             },
  //                                           ),
  //                                           if (showCompanyDropdown)
  //                                             Container(
  //                                               constraints:
  //                                                   const BoxConstraints(
  //                                                 maxHeight: 150,
  //                                               ),
  //                                               decoration: BoxDecoration(
  //                                                 color: blackColor,
  //                                                 border: Border(
  //                                                   top: BorderSide(
  //                                                       color: pinkColor
  //                                                           .withOpacity(0.3)),
  //                                                 ),
  //                                               ),
  //                                               child: isLoadingCompanies
  //                                                   ? const SizedBox(
  //                                                       height: 80,
  //                                                       child: Center(
  //                                                         child:
  //                                                             CircularProgressIndicator(
  //                                                           color: pinkColor,
  //                                                           strokeWidth: 2.0,
  //                                                         ),
  //                                                       ),
  //                                                     )
  //                                                   : filteredThirdPartyContractors
  //                                                           .isNotEmpty
  //                                                       ? SingleChildScrollView(
  //                                                           child: Column(
  //                                                             mainAxisSize:
  //                                                                 MainAxisSize
  //                                                                     .min,
  //                                                             children:
  //                                                                 filteredThirdPartyContractors
  //                                                                     .map((contractor) =>
  //                                                                         InkWell(
  //                                                                           onTap:
  //                                                                               () {
  //                                                                             companyNameController.text = contractor.companyName ?? "";
  //                                                                             setModalState(() {
  //                                                                               showCompanyDropdown = false;
  //                                                                             });
  //                                                                             FocusScope.of(context).unfocus();
  //                                                                           },
  //                                                                           child:
  //                                                                               Container(
  //                                                                             width: double.infinity,
  //                                                                             padding: const EdgeInsets.symmetric(
  //                                                                               horizontal: 15,
  //                                                                               vertical: 10,
  //                                                                             ),
  //                                                                             decoration: BoxDecoration(
  //                                                                               border: Border(
  //                                                                                 bottom: BorderSide(
  //                                                                                   color: whiteColor.withOpacity(0.1),
  //                                                                                 ),
  //                                                                               ),
  //                                                                             ),
  //                                                                             child: Text(
  //                                                                               contractor.companyName ?? "",
  //                                                                               style: const TextStyle(
  //                                                                                 color: whiteColor,
  //                                                                                 fontSize: 12,
  //                                                                               ),
  //                                                                             ),
  //                                                                           ),
  //                                                                         ))
  //                                                                     .toList(),
  //                                                           ),
  //                                                         )
  //                                                       : const SizedBox(
  //                                                           height: 60,
  //                                                           child: Center(
  //                                                             child: Text(
  //                                                               "No companies found",
  //                                                               style:
  //                                                                   TextStyle(
  //                                                                 color: Colors
  //                                                                     .grey,
  //                                                                 fontSize: 12,
  //                                                               ),
  //                                                             ),
  //                                                           ),
  //                                                         ),
  //                                             ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 );
  //                               },
  //                             )
  //                           else
  //                             // Regular text field for third party and other contractors
  //                             CustomTextField(
  //                               controller: companyNameController,
  //                               hintText: "Type here",
  //                               heading: "Company",
  //                             ),
  //                         ],
  //                       ),
  //                     if ((userModel.companyName != null &&
  //                             userModel.companyName!.isNotEmpty) ||
  //                         userModel.contractorType == "thirdParty" ||
  //                         userModel.contractorType == "outSource")
  //                       SizedBox(
  //                         height: 0.5.h,
  //                       ),
  //                     CustomTextField(
  //                       controller: emailController,
  //                       hintText: "Type here",
  //                       heading: "Email",
  //                       isDisableText: true,
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: numberController,
  //                       hintText: "Type here",
  //                       heading: "Phone",
  //                       textInputType: TextInputType.number,
  //                       textInputAction: TextInputAction.next,
  //                       maxLength: 12,
  //                       inputFormatters: [
  //                         FilteringTextInputFormatter.digitsOnly,
  //                         PhoneNumberFormatter(),
  //                       ],
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: addressController,
  //                       hintText: "Type here",
  //                       heading: "Mailing Address",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     // CustomTextField(
  //                     //   controller: cityController,
  //                     //   hintText: "Type here",
  //                     //   heading: "City",
  //                     // ),
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       mainAxisAlignment: MainAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           "City",
  //                           style: TextStyle(
  //                             color: Colors.white,
  //                             fontWeight: FontWeight.w300,
  //                             fontSize: 12.sp,
  //                           ),
  //                         ),
  //                         SizedBox(height: .5.h),
  //                         GooglePlaceAutoCompleteTextField(
  //                           boxDecoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(5),
  //                             border: Border.all(color: whiteColor),
  //                           ),
  //                           isCrossBtnShown: false,
  //                           textEditingController: cityController,
  //                           googleAPIKey: ApiUrls.googleBaseUrl,
  //                           inputDecoration: InputDecoration(
  //                             border: InputBorder.none,
  //                             hintText: "Type here...",
  //                             hintStyle: TextStyle(
  //                               color: Colors.grey,
  //                               fontSize: isTab() ? 8.sp : 12.sp,
  //                               fontWeight: FontWeight.w400,
  //                             ),
  //                             constraints: const BoxConstraints(
  //                                 maxHeight: 48), // Example
  //                           ),
  //                           containerHorizontalPadding: 15,
  //                           textStyle: TextStyle(
  //                             color: Colors.white,
  //                             fontSize: isTab() ? 8.sp : 12.sp,
  //                             fontWeight: FontWeight.w400,
  //                           ),

  //                           debounceTime: 800,
  //                           // default 600 ms,
  //                           isLatLngRequired: true,

  //                           getPlaceDetailWithLatLng:
  //                               (Prediction prediction) async {
  //                             submittedContractorsController.lat.value =
  //                                 prediction.lat ?? "";
  //                             submittedContractorsController.long.value =
  //                                 prediction.lng ?? "";
  //                             List<Placemark> p =
  //                                 await placemarkFromCoordinates(
  //                                     double.parse(
  //                                         submittedContractorsController
  //                                             .lat.value),
  //                                     double.parse(
  //                                         submittedContractorsController
  //                                             .long.value));

  //                             if (p.isNotEmpty) {
  //                               Placemark place = p[0];

  //                               if (place.locality.toString().isNotEmpty) {
  //                                 cityController.text = place.locality ?? "";
  //                               } else {
  //                                 cityController.text =
  //                                     place.administrativeArea ?? "";
  //                               }
  //                               if (place.country == 'Saudi Arabia') {
  //                                 cityController.text = 'Riyadh';
  //                               }
  //                               String? shortState = await getStateShortName(
  //                                   prediction.placeId!);

  //                               stateController.text = shortState ??
  //                                   place.administrativeArea ??
  //                                   "";
  //                               postalCodeController.text =
  //                                   place.postalCode ?? "";
  //                             }
  //                           },
  //                           itemClick: (Prediction prediction) async {
  //                             // final fullAddress = prediction.description ?? "";
  //                             // final parts = fullAddress.split(',');

  //                             // // Set Address Line 1 to the first part of the address.
  //                             // venueAddress1Controller.text =
  //                             //     parts.isNotEmpty ? parts[0].trim() : "";

  //                             cityController.selection =
  //                                 TextSelection.fromPosition(
  //                               TextPosition(
  //                                   offset: cityController.text.length),
  //                             );
  //                           },
  //                         ),
  //                         SizedBox(
  //                           height: 0.5.h,
  //                         ),
  //                       ],
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: stateController,
  //                       hintText: "Type here",
  //                       heading: "State",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     CustomTextField(
  //                       controller: postalCodeController,
  //                       hintText: "Type here",
  //                       heading: "Zip",
  //                     ),
  //                     SizedBox(
  //                       height: 0.5.h,
  //                     ),
  //                     // PreferredAirportsInputBoxWithChip(
  //                     //   googleApiKey: ApiUrls.googleBaseUrl,
  //                     //   selectedPlaces:
  //                     //       submittedContractorsController.selectedPlaces,
  //                     // ),
  //                     PreferredAirportsInput(
  //                       heading: "Preferred Local Airports",
  //                       selectedAirports:
  //                           submittedContractorsController.localAirports,
  //                     ),
  //                     PreferredAirportsInput(
  //                       heading: "Additional Airports",
  //                       showTooltip: true,
  //                       selectedAirports:
  //                           submittedContractorsController.additionalAirports,
  //                     ),
  //                     SizedBox(height: 0.5.h),

  //                     // if (userModel.ownCompany == true)
  //                     //   CustomTextField(
  //                     //     controller: einNumberController,
  //                     //     hintText: "Type here",
  //                     //     heading: "EIN Number",
  //                     //   ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //             SizedBox(
  //               height: 0.5.h,
  //             ),
  //             // Update Button
  //             SizedBox(
  //               height: 2.h,
  //             ),
  //             CustomButton(
  //               onTap: () async {
  //                 if (validate()) {
  //                   // List<Map<String, dynamic>> preferredAirports =
  //                   //     submittedContractorsController.selectedPlaces
  //                   //         .map((place) {
  //                   //   return {
  //                   //     "type": place["type"], // "cities" or "states"
  //                   //     "value": place["name"], // The place name
  //                   //   };
  //                   // }).toList();
  //                   List<Map<String, dynamic>> preferredAirports = [];
  //                   for (var airport
  //                       in submittedContractorsController.localAirports) {
  //                     preferredAirports.add({
  //                       "Id": airport.id,
  //                       "radius": airport.radius,
  //                     });
  //                   }

  //                   List<Map<String, dynamic>> additionalAirports = [];
  //                   for (var airport
  //                       in submittedContractorsController.additionalAirports) {
  //                     additionalAirports.add({
  //                       "Id": airport.id,
  //                       "radius": airport.radius,
  //                     });
  //                   }

  //                   await submittedContractorsController
  //                       .hitUpdateContractorsInfoApi(
  //                     id: userModel.id,
  //                     firstName: nameController.text,
  //                     lastName: lastNameController.text,
  //                     middleName: middleNameController.text,
  //                     email: emailController.text,
  //                     mobile: numberController.text,
  //                     mailingAddress: addressController.text,
  //                     city: cityController.text,
  //                     state: stateController.text,
  //                     zipCode: postalCodeController.text,
  //                     companyName: companyNameController.text,
  //                     additionalAiports: additionalAirports,
  //                     localAirports: preferredAirports,
  //                     preferredName: preferredNameController.text,
  //                     // einNumber: einNumberController.text,
  //                   );
  //                   Get.back();
  //                   // refresh the page
  //                   submittedContractorsController.hitGetAllContractorsApi();
  //                 }
  //               },
  //               color: pinkColor,
  //               title: "Updates",
  //               textSize: 12,
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void _showDialog(Contractor model, String type) {
    TextEditingController remarkController = TextEditingController();
    bool isCurrentlyFlagged = model.isContractorFlagged ?? false;
    bool isCurrentlyRestricted = model.isContractorRestricted ?? false;

    if (type == "flag") {
      if (isCurrentlyFlagged) {
        // Show unflag confirmation dialog
        CustomAlertDialog.showAlertDialog(
          onTap: () async {
            Get.back();
            await submittedContractorsController.hitToggleContractorUnFlag(
              id: model.id!,
            );
          },
          title: "Alert",
          subTitle: "Are you sure you want to unflag this contractor?",
          btnText: "Unflag Contractor",
        );
        return;
      }
    } else if (type == "restrict") {
      if (isCurrentlyRestricted) {
        // Show unrestrict confirmation dialog
        CustomAlertDialog.showAlertDialog(
          onTap: () async {
            Get.back();
            await submittedContractorsController.hitToggleContractorUnRestrict(
              id: model.id!,
            );
          },
          title: "Alert",
          subTitle: "Are you sure you want to unrestrict this contractor?",
          btnText: "Unrestrict Contractor",
        );
        return;
      }
    }

    // Show flag dialog with remark input (existing code)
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
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CustomText(
                  text: type == "flag"
                      ? "Flag Contractor"
                      : "Restrict Contractor",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  const CustomText(
                    text: "Name: ",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  CustomText(
                    text: (model.preferredName != null &&
                            model.preferredName!.isNotEmpty)
                        ? model.preferredName!
                        : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}",
                    textColor: greenColor,
                    textSize: 12,
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: remarkController,
                hintText: "Write your message here",
                heading: "Remark:",
                maxLines: 4,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        Get.back();
                      },
                      color: Colors.grey,
                      title: "Close",
                      textSize: 12,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () async {
                        if (remarkController.text.trim().isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please enter a remark");
                          return;
                        }

                        Get.back();
                        if (type == "flag") {
                          await submittedContractorsController
                              .hitToggleContractorFlag(
                            id: model.id!,
                            remark: remarkController.text.trim(),
                          );
                        } else {
                          await submittedContractorsController
                              .hitToggleContractorRestrict(
                            id: model.id!,
                            remark: remarkController.text.trim(),
                          );
                        }
                      },
                      color: pinkColor,
                      title: "Send",
                      textSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Three options dialog
  showThreeOptionsDialog(dynamic offset, Contractor model) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          if (model.contractorType == "thirdParty" &&
              (userModel!.userRole == "superAdmin" ||
                  userModel!.canManageGusto == true))
            PopupMenuItem(
              onTap: () async {
                // Show confirmation dialog for offboarding
                if (model.isOnBoarding == true) {
                  CustomAlertDialog.showAlertDialog(
                    onTap: () async {
                      Get.back(); // Close confirmation dialog
                      await submittedContractorsController
                          .hitToggleOnboardingContractor(
                        contractorId: model.id!,
                      );
                    },
                    title: "Alert",
                    subTitle:
                        "Are you sure you want to offboard this third-party contractor?",
                    btnText: "Offboard",
                  );
                } else {
                  // Direct onboarding without confirmation
                  await submittedContractorsController
                      .hitToggleOnboardingContractor(
                    contractorId: model.id!,
                  );
                }
              },
              child: Row(
                children: [
                  Icon(
                    model.isOnBoarding!
                        ? Icons.person_remove
                        : Icons.person_add,
                    color: pinkColor,
                    size: isTab() ? 30 : 24,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: model.isOnBoarding!
                        ? "Offboard Contractor"
                        : "Onboard Contractor",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp,
                  ),
                ],
              ),
            ),
          PopupMenuItem(
            onTap: () async {
              await submittedContractorsController.hitGetContractorsById(
                  Id: model.id);

              // // Get.back();
              // _showEditDialog(
              //     submittedContractorsController.getAllContractorsModel.value);
              EditContractorDialog.show(
                context: context,
                userModel:
                    submittedContractorsController.getAllContractorsModel.value,
                submittedContractorsController: submittedContractorsController,
                onboardingController: onboardingController,
                onUpdateSuccess: () {
                  submittedContractorsController.hitGetAllContractorsApi();
                },
              );
            },
            child: Row(
              children: [
                Icon(
                  Icons.edit,
                  color: pinkColor,
                  size: isTab() ? 30 : 24,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                    text: "Edit",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp),
              ],
            ),
          ),
          // Show Flag always, but only show Unflag if user has permission or is superadmin
          if ((model.isContractorFlagged ?? false) == false ||
              userModel!.userRole == "superAdmin" ||
              userModel!.canUnflagContractors == true)
            PopupMenuItem(
              onTap: () async {
                _showDialog(model, "flag");
              },
              child: Row(
                children: [
                  Icon(
                    Icons.flag,
                    color: pinkColor,
                    size: isTab() ? 30 : 24,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: (model.isContractorFlagged ?? false)
                        ? "Unflag"
                        : "Flag",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp,
                  ),
                ],
              ),
            ),
          // Show Restrict always, but only show Unrestrict if user has permission or is superadmin
          if ((model.isContractorRestricted ?? false) == false ||
              userModel!.userRole == "superAdmin" ||
              userModel!.canUnrestrictContractors == true)
            PopupMenuItem(
              onTap: () async {
                _showDialog(model, "restrict");
              },
              child: Row(
                children: [
                  Icon(
                    Icons.block,
                    color: pinkColor,
                    size: isTab() ? 30 : 24,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: (model.isContractorRestricted ?? false)
                        ? "Unrestrict"
                        : "Restrict",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp,
                  ),
                ],
              ),
            ),
          if (userModel!.userRole != "coordinator")
            PopupMenuItem(
              onTap: () async {
                // Get.back();
                CustomAlertDialog.showAlertDialog(
                  title: "Confirmation!",
                  subTitle:
                      "Are you sure you want to delete ${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}?",
                  onTap: () async {
                    Get.back();
                    submittedContractorsController.hitDeleteContractorsInfoApi(
                        Id: model.id);
                  },
                );
                // Delete
                // CustomWidgets.showLoader();
                // await DioClient().patch(
                //   "${ApiUrls.deleteCoordinator}/${model.id}",
                //   {},
                // ).then((value) {
                //   CustomWidgets.hideLoader();
                //   submittedContractorsController.hitGetAllContractorsApi();
                // });
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.delete,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                      text: "Delete",
                      textColor: pinkColor,
                      textSize: isTab() ? 4.sp : 8.sp),
                ],
              ),
            ),
          PopupMenuItem(
            onTap: () {
              // Get.back();
              // View
              Get.toNamed(Routes.adminContractorsDetailsScreen,
                  arguments: {"id": model.id});
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.remove_red_eye,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                    text: "View",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp),
              ],
            ),
          ),
          if (userModel!.userRole != "coordinator")
            PopupMenuItem(
              onTap: () {
                // Get.back();

                Get.toNamed(Routes.adminContractorVideoStatusScreen,
                    arguments: {"id": model.id});
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.video_library_rounded,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                      text: "Video Status",
                      textColor: pinkColor,
                      textSize: isTab() ? 4.sp : 8.sp),
                ],
              ),
            ),
          if (model.contractorType != "thirdParty" &&
              model.smsPermissionStatus == false &&
              model.smsConsentStatusBySms == false)
            PopupMenuItem(
              onTap: () async {
                if (model.id == null) {
                  CustomWidgets.errorSnackBar(
                      content: "Contractor ID not found");
                  return;
                }
                if (model.email == null || model.email!.isEmpty) {
                  CustomWidgets.errorSnackBar(
                      content: "Contractor email not found");
                  return;
                }

                String userName = model.preferredName != null &&
                        model.preferredName!.isNotEmpty
                    ? model.preferredName!
                    : "${model.firstName ?? ''} ${model.lastName ?? ''}".trim();

                if (userName.isEmpty) {
                  userName = "User";
                }

                final controller = Get.put(TextMessageDialogController());
                final result = await controller.sendConsentEmail(
                  userId: model.id!,
                  userName: userName,
                  userEmail: model.email!,
                );

                if (result['success']) {
                  CustomWidgets.successSnackBar(content: result['message']);
                }
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.email_outlined,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                      text: "Send Consent Email",
                      textColor: pinkColor,
                      textSize: isTab() ? 4.sp : 8.sp),
                ],
              ),
            ),
          if (model.contractorType != "thirdParty" &&
              model.smsConsentStatusBySms == false)
            PopupMenuItem(
              onTap: () async {
                if (model.id == null) {
                  CustomWidgets.errorSnackBar(
                      content: "Contractor ID not found");
                  return;
                }

                final controller = Get.put(TextMessageDialogController());
                final result = await controller.sendConsentSms(model.id!);

                if (result['success']) {
                  CustomWidgets.successSnackBar(content: result['message']);
                }
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.sms_outlined,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                      text: "Send SMS Consent",
                      textColor: pinkColor,
                      textSize: isTab() ? 4.sp : 8.sp),
                ],
              ),
            ),
          if (userModel!.userRole == "superAdmin" ||
              (userModel!.userRole == "admin" &&
                  userModel!.allowResendCredentials == true))
            PopupMenuItem(
              onTap: () {
                CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    Get.back();
                    submittedContractorsController.hitResendCredentialsApi(
                        id: model.id!);
                  },
                  title: "Reset Password",
                  subTitle:
                      "Are you sure you want to reset the password for ${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}?",
                );
              },
              child: Row(
                children: [
                  Icon(
                    Icons.lock_reset,
                    color: pinkColor,
                    size: isTab() ? 30 : 24,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Reset password",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp,
                  ),
                ],
              ),
            ),
        ]);
  }

  showMenuOptions(dynamic offset) {
    return customMenuThreeOptionsDialog(
        offset: offset,
        context: context,
        menuItems: [
          PopupMenuItem(
            // height: 15,
            onTap: () async {
              // Get.back();
              submittedContractorsController.uploadCsv();
            },
            child: Container(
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
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: whiteColor),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: "Bulk Upload From File",
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                ],
              ),
            ),
          ),
          PopupMenuItem(
            onTap: () async {
              // Get.back();
              final List<String> positions = [];
              for (var item in onboardingController.positionsList) {
                positions.add(item.positionName.toString().trim());
              }

              generateExcelWithDropdown(positions);
            },
            child: Container(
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
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: whiteColor),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: "Download Sample File",
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                ],
              ),
            ),
          ),
        ]);
  }

  commonList() {
    return Expanded(
        child: isLoading
            ? CustomWidgets.cupertino()
            : Obx(() {
                List<Contractor> getAllAdminUserData =
                    submittedContractorsController
                            .getAllContractorsListSearchEnable.value
                        ? submittedContractorsController
                            .getAllContractorsSearchList
                        : submittedContractorsController.getAllContractorsList;
                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        backgroundColor: pinkColor,
                        color: whiteColor,
                        onRefresh: () async {
                          submittedContractorsController.page.value = 1;
                          await submittedContractorsController
                              .hitGetAllContractorsApi();
                        },
                        child: ListView.builder(
                            controller: submittedContractorsController
                                .contractorsScroll,
                            shrinkWrap: true,
                            // itemExtent: MediaQuery.of(context).size.height * 0.2,
                            itemCount: getAllAdminUserData.length + 1,
                            itemBuilder: (context, index) {
                              if (index == getAllAdminUserData.length) {
                                // Show loading indicator at the end of the list
                                return Obx(() => submittedContractorsController
                                        .isLoadingMore.value
                                    ? Container(
                                        padding: const EdgeInsets.all(16),
                                        alignment: Alignment.center,
                                        child: const CupertinoActivityIndicator(
                                          color: whiteColor,
                                          radius: 15,
                                        ),
                                      )
                                    : const SizedBox.shrink());
                              }
                              Contractor model = getAllAdminUserData[index];
                              Color? messageIconColor =
                                  SmsConsentHelper.getMessageIconColor(model);
                              return InkWell(
                                onTap: () {
                                  if (submittedContractorsController
                                      .isMultiSelectMode.value) {
                                    if (submittedContractorsController
                                        .selectedContractorIds
                                        .contains(model.id)) {
                                      submittedContractorsController
                                          .selectedContractorIds
                                          .remove(model.id!);
                                    } else {
                                      submittedContractorsController
                                          .selectedContractorIds
                                          .add(model.id!);
                                    }
                                  } else {
                                    Get.toNamed(
                                        Routes.adminContractorsDetailsScreen,
                                        arguments: {"id": model.id});
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      color: blackColor.withOpacity(0.6),
                                      border: Border.all(
                                          color: pinkColor, width: 1),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    // crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Obx(() {
                                        if (submittedContractorsController
                                            .isMultiSelectMode.value) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                right: 8.0),
                                            child: Checkbox(
                                              visualDensity:
                                                  const VisualDensity(
                                                      horizontal: -4,
                                                      vertical: -4),
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              activeColor: pinkColor,
                                              side: const BorderSide(
                                                  color: pinkColor),
                                              value:
                                                  submittedContractorsController
                                                      .selectedContractorIds
                                                      .contains(model.id),
                                              onChanged: (val) {
                                                if (val == true) {
                                                  submittedContractorsController
                                                      .selectedContractorIds
                                                      .add(model.id!);
                                                } else {
                                                  submittedContractorsController
                                                      .selectedContractorIds
                                                      .remove(model.id!);
                                                }
                                              },
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      }),
                                      Expanded(
                                        flex: 4,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              "${model.firstName ?? "N/A"}${model.middleName != null ? " ${model.middleName}" : " "} ${model.lastName ?? "N/A"}",
                                                          // text: (model.preferredName !=
                                                          //             null &&
                                                          //         model.preferredName!
                                                          //             .isNotEmpty)
                                                          //     ? model.preferredName! +
                                                          //         (model.abbreviatedCityName !=
                                                          //                     null &&
                                                          //                 model.abbreviatedStateName !=
                                                          //                     null
                                                          //             ? ', ${CustomWidgets.twoLetters(model.abbreviatedCityName)}, ${CustomWidgets.twoLetters(model.abbreviatedStateName)}'
                                                          //             : '')
                                                          //     : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}${model.abbreviatedCityName != null && model.abbreviatedStateName != null ? ', ${CustomWidgets.twoLetters(model.abbreviatedCityName)}, ${CustomWidgets.twoLetters(model.abbreviatedStateName)}' : ''}",
                                                          textAlign:
                                                              TextAlign.start,
                                                          textColor: model
                                                                      .isContractorRestricted ==
                                                                  true
                                                              ? restrictedColor
                                                              : (model.isContractorFlagged ??
                                                                      false)
                                                                  ? flaggedColor
                                                                  : whiteColor,
                                                          maxlines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize:
                                                              isTab() ? 10 : 10,
                                                        ),
                                                      ),
                                                      if (model
                                                              .isContractorRestricted ==
                                                          true)
                                                        const Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 3.0),
                                                          child: Icon(
                                                            Icons.block,
                                                            color:
                                                                restrictedColor,
                                                            size: 20,
                                                          ),
                                                        ),
                                                      if (model.isContractorRestricted ==
                                                              false &&
                                                          model.isContractorFlagged ==
                                                              true)
                                                        const Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 3.0),
                                                          child: Icon(
                                                            Icons.flag,
                                                            color: flaggedColor,
                                                            size: 20,
                                                          ),
                                                        ),
                                                      SizedBox(width: 2.w),
                                                      if (model.matchReason !=
                                                              null &&
                                                          model.matchReason!
                                                              .isNotEmpty)
                                                        Tooltip(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: blackColor,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          triggerMode:
                                                              TooltipTriggerMode
                                                                  .tap,
                                                          richMessage: TextSpan(
                                                            children: [
                                                              ...model
                                                                  .matchReason!
                                                                  .map(
                                                                      (reason) {
                                                                final parts =
                                                                    reason.split(
                                                                        ':'); // Split into key and value
                                                                final key =
                                                                    parts[0];
                                                                final value = parts
                                                                            .length >
                                                                        1
                                                                    ? parts
                                                                        .sublist(
                                                                            1)
                                                                        .join(
                                                                            ':')
                                                                    : '';

                                                                return TextSpan(
                                                                  children: [
                                                                    TextSpan(
                                                                      text:
                                                                          "$key: ",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              nameColor,
                                                                          fontSize:
                                                                              14),
                                                                    ),
                                                                    TextSpan(
                                                                      text:
                                                                          "$value\n",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              whiteColor,
                                                                          fontSize:
                                                                              14),
                                                                    ),
                                                                  ],
                                                                );
                                                              })
                                                            ],
                                                          ),
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(5),
                                                            decoration:
                                                                const BoxDecoration(
                                                                    color:
                                                                        dimGray,
                                                                    shape: BoxShape
                                                                        .circle),
                                                            child:
                                                                const CustomText(
                                                              text: "❔",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 7,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      CustomText(
                                                        text: "Mobile:",
                                                        textAlign:
                                                            TextAlign.center,
                                                        textColor: model
                                                                    .isContractorRestricted ==
                                                                true
                                                            ? restrictedColor
                                                            : (model.isContractorFlagged ??
                                                                    false)
                                                                ? flaggedColor
                                                                : whiteColor,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        textSize:
                                                            isTab() ? 10 : 9,
                                                        maxlines: 1,
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text: model.mobile ==
                                                                      null ||
                                                                  model.mobile!
                                                                      .isEmpty
                                                              ? "⚠ Missing Info"
                                                              : CustomWidgets
                                                                  .formatMobileNumber(
                                                                      model
                                                                          .mobile),
                                                          textAlign:
                                                              TextAlign.center,
                                                          textColor: (model
                                                                          .mobile ==
                                                                      null ||
                                                                  model.mobile!
                                                                      .isEmpty)
                                                              ? orangeColor
                                                              : model.isContractorRestricted ==
                                                                      true
                                                                  ? restrictedColor
                                                                  : (model.isContractorFlagged ??
                                                                          false)
                                                                      ? flaggedColor
                                                                      : greenColor,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          textSize:
                                                              isTab() ? 10 : 9,
                                                          maxlines: 1,
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                  if (userModel!.userRole !=
                                                      "coordinator")
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                  if (userModel!.userRole !=
                                                      "coordinator")
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomText(
                                                          text: "Verify By:",
                                                          textColor: model
                                                                      .isContractorRestricted ==
                                                                  true
                                                              ? restrictedColor
                                                              : (model.isContractorFlagged ??
                                                                      false)
                                                                  ? flaggedColor
                                                                  : whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize:
                                                              isTab() ? 10 : 9,
                                                        ),
                                                        SizedBox(
                                                          width: 1.w,
                                                        ),
                                                        Expanded(
                                                          child: CustomText(
                                                            text: model
                                                                    .approvedBy
                                                                    ?.name ??
                                                                "N/A",
                                                            textColor: model
                                                                        .isContractorRestricted ==
                                                                    true
                                                                ? restrictedColor
                                                                : (model.isContractorFlagged ??
                                                                        false)
                                                                    ? flaggedColor
                                                                    : greenColor,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            textSize: isTab()
                                                                ? 10
                                                                : 9,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  // if (userModel!.userRole !=
                                                  //     "coordinator")
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                  // if (userModel!.userRole !=
                                                  // "coordinator")
                                                  ContractorComplianceStatusWidget(
                                                    model: model,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 2.w),
                                          ],
                                        ),
                                      ),

                                      Expanded(
                                        flex: 6,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                          child: CustomText(
                                                              text: "Enabled:",
                                                              textSize: isTab()
                                                                  ? 10
                                                                  : 9,
                                                              textColor: model
                                                                          .isContractorRestricted ==
                                                                      true
                                                                  ? restrictedColor
                                                                  : (model.isContractorFlagged ??
                                                                          false)
                                                                      ? flaggedColor
                                                                      : whiteColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400)),
                                                      CustomSwitch(
                                                        isActive:
                                                            model.isActive ??
                                                                false,
                                                        onChanged: (value) {
                                                          CustomAlertDialog
                                                              .showAlertDialog(
                                                                  onTap:
                                                                      () async {
                                                                    Get.back();
                                                                    await submittedContractorsController.hitUpdateContractorsIsActiveApi(
                                                                        id: model
                                                                            .id,
                                                                        value:
                                                                            value);
                                                                    _refreshList();
                                                                  },
                                                                  btnText:
                                                                      "Proceed",
                                                                  title:
                                                                      "Alert",
                                                                  subTitle:
                                                                      "Are you sure you want to ${value ? "enable" : "disable"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?");
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                      height:
                                                          userModel!.userRole ==
                                                                  "coordinator"
                                                              ? 1.h
                                                              : 1.h),
                                                  if (userModel!.userRole ==
                                                      "coordinator")
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                            child: CustomText(
                                                                text:
                                                                    "Verify Profile:",
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 9,
                                                                textColor: model
                                                                            .isContractorRestricted ==
                                                                        true
                                                                    ? restrictedColor
                                                                    : (model.isContractorFlagged ??
                                                                            false)
                                                                        ? flaggedColor
                                                                        : whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400)),
                                                        CustomSwitch(
                                                          isActive: model
                                                                  .isApproved ??
                                                              false,
                                                          onChanged: (value) {
                                                            CustomAlertDialog
                                                                .showAlertDialog(
                                                                    onTap:
                                                                        () async {
                                                                      Get.back();
                                                                      await submittedContractorsController
                                                                          .hitUpdateContractorsIsApproveApi(
                                                                              id: model.id);
                                                                      _refreshList();
                                                                    },
                                                                    btnText:
                                                                        "Proceed",
                                                                    title:
                                                                        "Alert",
                                                                    subTitle:
                                                                        "Do you want to ${value ? "verify" : "unverify"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?");
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  if (userModel!.userRole ==
                                                      "coordinator")
                                                    SizedBox(height: 2.h),
                                                  if (model.contractorType !=
                                                          "thirdParty" &&
                                                      model.contractorType !=
                                                          "outSource" &&
                                                      (userModel!.userRole ==
                                                              "superAdmin" ||
                                                          userModel
                                                                  ?.canManageGusto ==
                                                              true))
                                                    Column(children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                              child: CustomText(
                                                                  text:
                                                                      "HR Approved:",
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 9,
                                                                  textColor: model
                                                                              .isContractorRestricted ==
                                                                          true
                                                                      ? restrictedColor
                                                                      : (model.isContractorFlagged ??
                                                                              false)
                                                                          ? flaggedColor
                                                                          : whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400)),
                                                          CustomSwitch(
                                                            isActive: model
                                                                    .isGustoApproved ??
                                                                false,
                                                            onChanged: (value) {
                                                              if (model
                                                                      .isApproved ==
                                                                  false) {
                                                                CustomWidgets
                                                                    .errorSnackBar(
                                                                        content:
                                                                            'You have to verify contractor first.');
                                                                return;
                                                              }
                                                              if (model.contractorType !=
                                                                      null &&
                                                                  model.contractorType !=
                                                                      'NA') {
                                                                CustomAlertDialog
                                                                    .showAlertDialog(
                                                                  onTap:
                                                                      () async {
                                                                    Get.back();
                                                                    await submittedContractorsController
                                                                        .hitToggleGustoContractor(
                                                                            value:
                                                                                model.id);
                                                                    _refreshList();
                                                                  },
                                                                  title:
                                                                      "Alert!",
                                                                  subTitle:
                                                                      "Are you sure you want to HR ${value ? "approve" : "unapprove"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?",
                                                                  btnText:
                                                                      "Proceed",
                                                                );
                                                              } else {
                                                                CustomWidgets
                                                                    .errorSnackBar(
                                                                        content:
                                                                            'You have to assign contractor type first.');
                                                              }
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(height: 1.h),
                                                    ]),
                                                  if (model.contractorType !=
                                                          "thirdParty" &&
                                                      model.contractorType !=
                                                          "outSource" &&
                                                      (userModel!.userRole ==
                                                              "superAdmin" ||
                                                          userModel
                                                                  ?.canManageGusto ==
                                                              true))
                                                    Column(
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Expanded(
                                                                child: CustomText(
                                                                    text: "Payroll Approved:",
                                                                    textSize: isTab() ? 10 : 9,
                                                                    textColor: model.isContractorRestricted == true
                                                                        ? restrictedColor
                                                                        : (model.isContractorFlagged ?? false)
                                                                            ? flaggedColor
                                                                            : whiteColor,
                                                                    fontWeight: FontWeight.w400)),
                                                            CustomSwitch(
                                                              isActive: model
                                                                      .isADPCompleted ??
                                                                  false,
                                                              onChanged:
                                                                  (value) {
                                                                if (value ==
                                                                    true) {
                                                                  final ct = model
                                                                      .contractorType;
                                                                  final isTypeMissing = ct == null ||
                                                                      ct
                                                                          .trim()
                                                                          .isEmpty ||
                                                                      ct.toLowerCase() ==
                                                                          'na' ||
                                                                      ct.toLowerCase() ==
                                                                          'n/a' ||
                                                                      ct.toLowerCase() ==
                                                                          'tbd';
                                                                  if (isTypeMissing) {
                                                                    showDialog(
                                                                      context: Get
                                                                          .context!,
                                                                      builder:
                                                                          (_) =>
                                                                              Dialog(
                                                                        insetPadding:
                                                                            EdgeInsets.zero,
                                                                        backgroundColor:
                                                                            Colors.black,
                                                                        child:
                                                                            Wrap(
                                                                          children: [
                                                                            Container(
                                                                              width: double.infinity,
                                                                              margin: const EdgeInsets.all(15),
                                                                              decoration: BoxDecoration(
                                                                                color: blackColor,
                                                                                borderRadius: BorderRadius.circular(6),
                                                                                border: Border.all(color: pinkColor, width: 1),
                                                                              ),
                                                                              padding: const EdgeInsets.all(15),
                                                                              child: Column(
                                                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                                                children: [
                                                                                  const CustomText(text: "Warning", textSize: 14, fontWeight: FontWeight.w500, textColor: pinkColor),
                                                                                  SizedBox(height: 1.5.h),
                                                                                  const CustomText(text: "Please select a contractor type before approving payroll.", textSize: 12, textColor: whiteColor, textAlign: TextAlign.center),
                                                                                  SizedBox(height: 2.h),
                                                                                  Align(
                                                                                    alignment: Alignment.centerRight,
                                                                                    child: CustomStrokeBtn(onTap: () => Get.back(), title: "Close"),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    );
                                                                    return;
                                                                  }
                                                                }
                                                                CustomAlertDialog
                                                                    .showAlertDialog(
                                                                  onTap:
                                                                      () async {
                                                                    Get.back();
                                                                    await submittedContractorsController
                                                                        .hitToggleADP(
                                                                            value:
                                                                                model.id);
                                                                    _refreshList();
                                                                  },
                                                                  title:
                                                                      "Alert!",
                                                                  subTitle:
                                                                      "Are you sure you want to ${value ? "approve" : "unapprove"} payroll for ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?",
                                                                  btnText:
                                                                      "Proceed",
                                                                );
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(height: 1.h),
                                                      ],
                                                    ),
                                                  if (userModel!.userRole ==
                                                      "coordinator")
                                                    SizedBox(height: 1.h),
                                                  if (userModel!.userRole ==
                                                      "coordinator")
                                                    Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                              child: CustomText(
                                                                  text: CustomWidgets.formattedStringDateYy(
                                                                      model.gustoApprovedOn ??
                                                                          "N/A"),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 9,
                                                                  textColor: model
                                                                              .isContractorRestricted ==
                                                                          true
                                                                      ? restrictedColor
                                                                      : (model.isContractorFlagged ??
                                                                              false)
                                                                          ? flaggedColor
                                                                          : whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400)),
                                                          const SizedBox(
                                                              width: 44),
                                                        ]),
                                                  if (userModel!.userRole !=
                                                      "coordinator")
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                            child: CustomText(
                                                                text:
                                                                    "Verify Profile:",
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 9,
                                                                textColor: model
                                                                            .isContractorRestricted ==
                                                                        true
                                                                    ? restrictedColor
                                                                    : (model.isContractorFlagged ??
                                                                            false)
                                                                        ? flaggedColor
                                                                        : whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400)),
                                                        CustomSwitch(
                                                          isActive: model
                                                                  .isApproved ??
                                                              false,
                                                          onChanged: (value) {
                                                            CustomAlertDialog
                                                                .showAlertDialog(
                                                                    onTap:
                                                                        () async {
                                                                      Get.back();
                                                                      await submittedContractorsController
                                                                          .hitUpdateContractorsIsApproveApi(
                                                                              id: model.id);
                                                                      _refreshList();
                                                                    },
                                                                    btnText:
                                                                        "Proceed",
                                                                    title:
                                                                        "Alert",
                                                                    subTitle:
                                                                        "Do you want to ${value ? "verify" : "unverify"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?");
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 3.w),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                if (messageIconColor != null)
                                                  InkWell(
                                                    onTap: () {
                                                      if (CustomWidgets
                                                              .getDisplayEmail(
                                                                  model.email)
                                                          .isEmpty) {
                                                        SmsConsentHelper
                                                            .showEmailNotDialog(
                                                                context);
                                                      } else {
                                                        SmsConsentHelper
                                                            .handleMessageIconTap(
                                                                context,
                                                                model,
                                                                messageIconColor);
                                                      }
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      child: Icon(Icons.message,
                                                          color:
                                                              messageIconColor,
                                                          size: 20),
                                                    ),
                                                  ),
                                                SizedBox(height: 1.5.h),
                                                ThreeDotsButton(onTapDown:
                                                    (tapDownDetails) {
                                                  showThreeOptionsDialog(
                                                      tapDownDetails
                                                          .globalPosition,
                                                      model);
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      // three dots
                                    ],
                                  ),
                                ),
                              );
                            }),
                      ),
                    ),
                  ],
                );
              }));
  }
}
