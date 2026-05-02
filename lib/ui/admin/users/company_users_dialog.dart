import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/contact_info_model.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CompanyUsersDialog extends StatefulWidget {
  final String businessProfileId;
  final String companyName;

  const CompanyUsersDialog({
    super.key,
    required this.businessProfileId,
    required this.companyName,
  });

  @override
  State<CompanyUsersDialog> createState() => _CompanyUsersDialogState();
}

class _CompanyUsersDialogState extends State<CompanyUsersDialog> {
  final AdminClientAddController controller =
      Get.put(AdminClientAddController());
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });
    await controller.getCompanyUsers(widget.businessProfileId);
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: blackColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: pinkColor, width: 1),
      ),
      child: Container(
        width: 50.w,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: CustomText(
                text: widget.companyName,
                textColor: pinkColor,
                textSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),

            // Content
            if (isLoading)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: CircularProgressIndicator(
                    color: pinkColor,
                  ),
                ),
              )
            else if (controller.usersList.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: CustomText(
                    text: "No Representative Found",
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                ),
              )
            else
              Container(
                constraints: BoxConstraints(maxHeight: 50.h),
                child: SingleChildScrollView(
                  child: Column(
                    children: controller.usersList.map((user) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CustomText(
                                text: "Name : ",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                              CustomText(
                                text:
                                    "${user?.firstName ?? ''} ${user.lastName ?? ''}",
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ],
                          ),
                          SizedBox(height: 0.5.h),
                          Row(
                            children: [
                              CustomText(
                                text: "Email : ",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                              Expanded(
                                child: CustomText(
                                  text: user.email ?? 'N/A',
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 0.5.h),
                          Row(
                            children: [
                              CustomText(
                                text: "Phone : ",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                              CustomText(
                                text: user.mobile ?? 'N/A',
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ],
                          ),
                          Divider(
                            color: pinkColor,
                          )
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

            SizedBox(height: 2.h),

            // Close button
            Center(
              child: InkWell(
                onTap: () => Get.back(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: pinkColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: CustomText(
                    text: "Close",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showCompanyUsersDialog(String businessProfileId, String companyName) {
  showDialog(
    context: Get.context!,
    builder: (_) => CompanyUsersDialog(
      businessProfileId: businessProfileId,
      companyName: companyName,
    ),
  );
}
