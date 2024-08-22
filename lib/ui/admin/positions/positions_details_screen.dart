import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/ui/admin/positions/positions_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PositionsDetailsScreen extends StatefulWidget {
  const PositionsDetailsScreen({super.key});

  @override
  State<PositionsDetailsScreen> createState() => _PositionsDetailsScreenState();
}

class _PositionsDetailsScreenState extends State<PositionsDetailsScreen> {
  Position model = Position();
  final submittedPositionsController = Get.put(SubmitPositions());

  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final einNumberController = TextEditingController();

  final listRolesController = TextEditingController();
  final whatPreferController = TextEditingController();
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();
  @override
  void initState() {
    model = Get.arguments;
    submittedPositionsController.hitGetPositionsById(Id: model.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Position positions =
            submittedPositionsController.getAllPositionsModel.value;
        return Container(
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: positions.positionName ?? "",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 12.sp,
                              maxlines: 1,
                            ),
                            // Added on
                            CustomText(
                              text:
                                  "Added on: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                positions.createdAt ?? "",
                                "MM/dd/yyyy",
                              )}",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 11,
                              maxlines: 1,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                // _showEditDialog(positions);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 4.25.h,
                              ),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            InkWell(
                              onTap: () {
                                submittedPositionsController
                                    .hitDeletePositionsInfoApi(
                                        Id: positions.id);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 4.2.h,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Default Rate: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        "\$${positions.defaultRate?.toStringAsFixed(2)}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Contractor Rate: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        "\$${positions.contractorRate?.toStringAsFixed(2)}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        CustomText(
                          text: "Equipment Provided:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        RolesChips(roles: positions.equipmentRequired),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Short Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionDescription ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Tags: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        RolesChips(roles: positions.tag),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Contractor Count: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        positions.contractorCount?.toString() ??
                                            "",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Active: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text: positions.isActive == true
                                        ? "Yes"
                                        : "No",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionBrief ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitUpdateContractorsIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/${model.id}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(Id: model.id);
    });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(Id: model.id);
    });
  }

  /* void _showEditDialog(Position userModel) {
    //userModel = Get.find<Storage>().restoreUserData();

    nameController.text = (userModel.firstName ?? "").split(" ")[0];
    lastNameController.text = (userModel.lastName ?? "").split(" ")[1];
    emailController.text = userModel.email ?? "";
    numberController.text = userModel.mobile ?? "";
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    einNumberController.text = (userModel.einNumber ?? 0).toString();

    */ /*if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }*/ /*

    listRolesController.text = userModel.rolesWorked ?? "";
    whatPreferController.text = userModel.preferredPiecesOfGear ?? "";
    certificateController.text = userModel.certificatesAccreditations ?? "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";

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
              ],
            ),
          ),
        ),
      ),
    );
  }*/
}

class RolesChips extends StatelessWidget {
  final List<String>? roles;

  RolesChips({this.roles});

  @override
  Widget build(BuildContext context) {
    // Ensure roles is not null, and if it is, default to an empty list
    List<String> roleList = roles ?? [];

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: roleList
          .map((role) => Chip(
                label: Text(
                  role,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}
