import os

with open("lib/ui/admin/contractors/contractors_screen.dart", "r") as f:
    text = f.read()

start_str = """Expanded(
                                          flex: 3,
                                          child: Column("""

end_str = """                                                ThreeDotsButton(onTapDown:
                                                    (tapDownDetails) {
                                                  showThreeOptionsDialog(
                                                      tapDownDetails
                                                          .globalPosition,
                                                      model);
                                                }),
                                                // Spacer(),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),"""

start_idx = text.find(start_str)
end_idx = text.find(end_str, start_idx) + len(end_str)

if start_idx == -1 or end_idx == -1 + len(end_str):
    print("Failed to find boundaries!")
    exit(1)

replacement = """Expanded(
                                        flex: 6,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Expanded(child: CustomText(text: "Enabled:", textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                      CustomSwitch(
                                                        isActive: model.isActive ?? false,
                                                        onChanged: (value) {
                                                          CustomAlertDialog.showAlertDialog(
                                                              onTap: () async {
                                                                Get.back();
                                                                await submittedContractorsController.hitUpdateContractorsIsActiveApi(id: model.id, value: value);
                                                                _refreshList();
                                                              },
                                                              btnText: "Proceed",
                                                              title: "Alert",
                                                              subTitle: "Are you sure you want to ${value ? "enable" : "disable"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?"
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: userModel!.userRole == "coordinator" ? 1.h : .5.h),
                                                  if (userModel!.userRole == "coordinator")
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Expanded(child: CustomText(text: "Verify Profile:", textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                        CustomSwitch(
                                                          isActive: model.isApproved ?? false,
                                                          onChanged: (value) {
                                                            CustomAlertDialog.showAlertDialog(
                                                                onTap: () async {
                                                                  Get.back();
                                                                  await submittedContractorsController.hitUpdateContractorsIsApproveApi(id: model.id);
                                                                  _refreshList();
                                                                },
                                                                btnText: "Proceed",
                                                                title: "Alert",
                                                                subTitle: "Do you want to ${value ? "verify" : "unverify"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?"
                                                            );
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  if (userModel!.userRole == "coordinator")
                                                    SizedBox(height: 2.h),
                                                  if (model.contractorType != "thirdParty" && model.contractorType != "outSource" && (userModel!.userRole == "superAdmin" || userModel?.canManageGusto == true))
                                                    Column(
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Expanded(child: CustomText(text: "HR Approved:", textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                            CustomSwitch(
                                                              isActive: model.isGustoApproved ?? false,
                                                              onChanged: (value) {
                                                                if (model.isApproved == false) {
                                                                  CustomWidgets.errorSnackBar(content: 'You have to verify contractor first.');
                                                                  return;
                                                                }
                                                                if (model.contractorType != null && model.contractorType != 'NA') {
                                                                  CustomAlertDialog.showAlertDialog(
                                                                    onTap: () async {
                                                                      Get.back();
                                                                      await submittedContractorsController.hitToggleGustoContractor(value: model.id);
                                                                      _refreshList();
                                                                    },
                                                                    title: "Alert!",
                                                                    subTitle: "Are you sure you want to ${value ? "approve" : "unapprove"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?",
                                                                    btnText: "Proceed",
                                                                  );
                                                                } else {
                                                                  CustomWidgets.errorSnackBar(content: 'You have to assign contractor type first.');
                                                                }
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(height: .5.h),
                                                      ]
                                                    ),
                                                  if (model.contractorType != "thirdParty" && model.contractorType != "outSource" && (userModel!.userRole == "superAdmin" || userModel?.canManageGusto == true))
                                                    Column(
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Expanded(child: CustomText(text: "Payroll Approved:", textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                            CustomSwitch(
                                                              isActive: model.isADPCompleted ?? false,
                                                              onChanged: (value) {
                                                                if (value == true) {
                                                                  final ct = model.contractorType;
                                                                  final isTypeMissing = ct == null || ct.trim().isEmpty || ct.toLowerCase() == 'na' || ct.toLowerCase() == 'n/a' || ct.toLowerCase() == 'tbd';
                                                                  if (isTypeMissing) {
                                                                    showDialog(
                                                                      context: Get.context!,
                                                                      builder: (_) => Dialog(
                                                                        insetPadding: EdgeInsets.zero,
                                                                        backgroundColor: Colors.black,
                                                                        child: Wrap(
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
                                                                CustomAlertDialog.showAlertDialog(
                                                                  onTap: () async {
                                                                    Get.back();
                                                                    await submittedContractorsController.hitToggleADP(value: model.id);
                                                                    _refreshList();
                                                                  },
                                                                  title: "Alert!",
                                                                  subTitle: "Are you sure you want to ${value ? "approve" : "unapprove"} payroll for ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?",
                                                                  btnText: "Proceed",
                                                                );
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(height: .5.h),
                                                      ],
                                                    ),
                                                  if (userModel!.userRole == "coordinator")
                                                    SizedBox(height: 1.h),
                                                  if (userModel!.userRole == "coordinator")
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Expanded(child: CustomText(text: CustomWidgets.formattedStringDateYy(model.gustoApprovedOn ?? "N/A"), textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                        const SizedBox(width: 44),
                                                      ]
                                                    ),
                                                  if (userModel!.userRole != "coordinator")
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Expanded(child: CustomText(text: "Verify Profile:", textSize: isTab() ? 10 : 9, textColor: model.isContractorRestricted == true ? restrictedColor : (model.isContractorFlagged ?? false) ? flaggedColor : whiteColor, fontWeight: FontWeight.w400)),
                                                        CustomSwitch(
                                                          isActive: model.isApproved ?? false,
                                                          onChanged: (value) {
                                                            CustomAlertDialog.showAlertDialog(
                                                                onTap: () async {
                                                                  Get.back();
                                                                  await submittedContractorsController.hitUpdateContractorsIsApproveApi(id: model.id);
                                                                  _refreshList();
                                                                },
                                                                btnText: "Proceed",
                                                                title: "Alert",
                                                                subTitle: "Do you want to ${value ? "verify" : "unverify"} ${(model.preferredName != null && model.preferredName!.isNotEmpty) ? model.preferredName! : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}"}?"
                                                            );
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 3.w),
                                            Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                if (messageIconColor != null) 
                                                  InkWell(
                                                    onTap: () {
                                                      if (CustomWidgets.getDisplayEmail(model.email).isEmpty) {
                                                        SmsConsentHelper.showEmailNotDialog(context);
                                                      } else {
                                                        SmsConsentHelper.handleMessageIconTap(context, model, messageIconColor);
                                                      }
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets.all(6),
                                                      child: Icon(Icons.message, color: messageIconColor, size: 20),
                                                    ),
                                                  ),
                                                SizedBox(height: 1.5.h),
                                                ThreeDotsButton(onTapDown: (tapDownDetails) {
                                                  showThreeOptionsDialog(tapDownDetails.globalPosition, model);
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),"""

new_text = text[:start_idx] + replacement + text[end_idx:]

with open("lib/ui/admin/contractors/contractors_screen.dart", "w") as f:
    f.write(new_text)

print("Replacement successful")
