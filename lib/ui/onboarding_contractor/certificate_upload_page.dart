import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/certificate_upload_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:url_launcher/url_launcher.dart';

class CertificateUploadPage extends StatefulWidget {
  final int jumpToPage;
  final String id;
  final String? userToken;
  final PageController pageController;
  const CertificateUploadPage(
      {super.key,
      required this.jumpToPage,
      required this.id,
      this.userToken,
      required this.pageController});

  @override
  State<CertificateUploadPage> createState() => _CertificateUploadPageState();
}

class _CertificateUploadPageState extends State<CertificateUploadPage> {
  final certificateNames = [
    'OSHA_10',
    'OSHA_30',
    'CTS',
    'ETC',
    'Aerial_Scissor_Lifts',
    'Forklift',
  ];
  Map<String, List<String>> uploadedCertificates = {};
  Map<String, List<String>> uploadedFileUrls = {};

  List<Map<String, dynamic>> otherCertification = [];
  OnboardingController onboardingController = Get.put(OnboardingController());
  final submittedContractorsController = Get.put(SubmitContractors());
  bool? otherStatus = false;
  final addNewCertificate = TextEditingController();
  late bool isAddCertificate = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: 15, bottom: 15, right: 15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              widget.jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomText(
                text: widget.jumpToPage == 8 ? "Certifications" : "",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 12,
              ),
              ...certificateNames.map((e) {
                return commonCertificationWidget(e);
              }),
              otherCertificationWidget(),
              widget.jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    widget.pageController.jumpToPage(3);
                  },
                  color: const Color(0xff0087D1),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        InkWell(
          onTap: () {
            widget.pageController.jumpToPage(1);
          },
          child: const CustomText(
            text: "Go Back",
            textSize: 12,
            underline: true,
            textColor: whiteColor,
          ),
        ),
        SizedBox(
          height: 20.h,
        ),
      ],
    );
  }

  Widget commonCertificationWidget(String name) {
    final uploadedFiles = uploadedCertificates[name] ?? [];
    final uploadedUrls = uploadedFileUrls[name] ?? [];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: whiteColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: name,
                textColor: whiteColor,
                textSize: 11,
              ),
              customSwitch(uploadedFiles.isNotEmpty, (e) async {
                if (!e) {
                  CustomAlertDialog.showAlertDialog(
                    title: "Alert",
                    subTitle:
                        "This will delete all of your certificates for $name!",
                    onTap: () async {
                      final formData = {"certificateName": name};
                      await emptyCertificateFilesApi(widget.id, formData, name);
                    },
                    btnText: "Ok",
                  );
                } else {
                  showUploadCertificateDialog(
                      name: name, contractorId: widget.id);
                }
              }),
            ],
          ),
          // const SizedBox(height: 8),
          if (uploadedFiles.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(uploadedFiles.length, (index) {
                final fileName = uploadedFiles[index];
                final fileUrl =
                    index < uploadedUrls.length ? uploadedUrls[index] : null;
                return GestureDetector(
                  onTap: () async {
                    if (fileUrl != null) {
                      if (fileUrl.startsWith("file://")) {
                        // Open local file
                        final result = await OpenFilex.open(
                            fileUrl.replaceFirst("file://", ""));
                        if (result.type != ResultType.done) {
                          CustomWidgets.errorSnackBar(
                            content: "Could not open the file: $fileName",
                          );
                        }
                      } else {
                        // Open remote URL
                        final Uri fileUri = Uri.parse(fileUrl);
                        if (await canLaunchUrl(fileUri)) {
                          await launchUrl(fileUri);
                        } else {
                          CustomWidgets.errorSnackBar(
                            content: "Could not open the file: $fileName",
                          );
                        }
                      }
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: "File URL is not available for $fileName");
                    }
                  },
                  child: Container(
                    width: 100,
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: CustomText(
                        text: fileName,
                        textColor: whiteColor,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                        textSize: 11,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget otherCertificationWidget() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: whiteColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: "Other",
                textColor: whiteColor,
                textSize: 11,
              ),
              customSwitch(otherStatus!, (e) {
                if (otherStatus == false) {
                  setState(() {
                    otherStatus = true;
                  });
                } else if (otherStatus == true && otherCertification.isEmpty) {
                  setState(() {
                    otherStatus = false;
                  });
                }
                if (!e && otherCertification.isNotEmpty) {
                  CustomAlertDialog.showAlertDialog(
                    title: "Alert",
                    subTitle:
                        "This will delete all of your certificates for Other!",
                    onTap: () async {
                      final formData = {"certificateName": "Other"};
                      await emptyCertificateFilesApi(
                          widget.id, formData, "Other",
                          isOtherCertificate: true);
                      setState(() {
                        otherStatus = false;
                      });
                    },
                    btnText: "Ok",
                  );
                }
              }),
            ],
          ),
          SizedBox(
            height: 0.5.h,
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: otherCertification.length,
            itemBuilder: (BuildContext context, int index) {
              final certificate = otherCertification[index];
              final fileUrls = certificate["fileUrls"] ??
                  []; // Assuming you are storing file URLs here
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        text: certificate["title"],
                        textColor: whiteColor,
                        textSize: 11,
                      ),
                      customSwitch(true, (e) {
                        CustomAlertDialog.showAlertDialog(
                          title: "Alert",
                          subTitle:
                              "This will delete all of your certificates for ${certificate["title"]}!",
                          onTap: () async {
                            final formData = {
                              "certificateName": "Other",
                              "certificateId": certificate["id"]
                            };
                            await emptyCertificateFilesApi(
                                widget.id, formData, "Other",
                                isOtherCertificate: true,
                                otherCertificateName: certificate["title"]);
                          },
                          btnText: "Ok",
                        );
                      }),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: (certificate["fileNames"] ?? [])
                        .map<Widget>((fileName) {
                      final fileUrl = fileUrls.isNotEmpty
                          ? fileUrls[certificate["fileNames"].indexOf(fileName)]
                          : null;
                      return GestureDetector(
                        onTap: () async {
                          if (fileUrl != null) {
                            if (fileUrl.startsWith("file://")) {
                              // Open local file
                              final result = await OpenFilex.open(
                                  fileUrl.replaceFirst("file://", ""));
                              if (result.type != ResultType.done) {
                                CustomWidgets.errorSnackBar(
                                  content: "Could not open the file: $fileName",
                                );
                              }
                            } else {
                              // Open remote URL
                              final Uri fileUri = Uri.parse(fileUrl);
                              if (await canLaunchUrl(fileUri)) {
                                await launchUrl(fileUri);
                              } else {
                                CustomWidgets.errorSnackBar(
                                  content: "Could not open the file: $fileName",
                                );
                              }
                            }
                          }
                        },
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 6),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: CustomText(
                              text: fileName,
                              textColor: whiteColor,
                              maxlines: 1,
                              overflow: TextOverflow.ellipsis,
                              textSize: 11,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
          SizedBox(
            height: 2.h,
          ),
          if (otherStatus == true)
            isAddCertificate
                ? CustomTextField(
                    controller: addNewCertificate,
                    hintText: "Please enter the value...",
                    suffixIcon: "assets/images/tick.png",
                    onTapSurfix: () {
                      if (addNewCertificate.text.trim().isNotEmpty) {
                        showUploadCertificateDialog(
                            name: "Other",
                            isOtherCertificate: true,
                            otherCertificateName: addNewCertificate.text,
                            contractorId: widget.id);
                        setState(() {
                          isAddCertificate = false;
                          addNewCertificate.clear();
                        });
                      }
                    },
                  )
                : InkWell(
                    onTap: () {
                      setState(() {
                        isAddCertificate = true;
                      });
                    },
                    child: const CustomText(
                      text: "Add New Certificate",
                      textSize: 10,
                      textColor: pinkColor,
                    ),
                  ),
        ],
      ),
    );
  }

  Future<void> emptyCertificateFilesApi(String id, formData, String name,
      {bool isOtherCertificate = false, String? otherCertificateName}) async {
    CustomWidgets.showLoader();
    await DioClient()
        .patch("${ApiUrls.emptyCertificateFiles}?contractorId=$id", formData,
            loginToken: widget.userToken)
        .then((value) {
      Get.back();
      Get.back();
      if (value != null) {
        var response = SingleResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(value.data),
        );
        if (response.success ?? false) {
          if (isOtherCertificate && otherCertificateName == null) {
            setState(() {
              otherCertification.clear();
            });
          } else if (isOtherCertificate && otherCertificateName != null) {
            setState(() {
              otherCertification.removeWhere(
                  (element) => element["title"] == otherCertificateName);
            });
          } else {
            setState(() {
              uploadedCertificates.remove(name);
            });
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: value!.statusMessage!);
      }
    });
  }

  Widget customSwitch(bool value, Function(bool) onChanged) {
    return Transform.scale(
      scale: 0.70,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: pinkColor,
        activeTrackColor: whiteColor,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.white,
      ),
    );
  }

  showUploadCertificateDialog({
    required String name,
    bool isOtherCertificate = false,
    String? otherCertificateName,
    required String contractorId,
  }) async {
    await showDialog(
      context: Get.context!,
      builder: (_) {
        List<String> selectedFiles = [];

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            Future<void> pickFiles() async {
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowMultiple: true,
                allowedExtensions: ["pdf", "jpeg"],
              );

              if (result != null) {
                List<PlatformFile> files = result.files;

                // Check for invalid file types
                bool hasInvalidFile = files.any((file) {
                  String fileType =
                      file.path?.split('.').last.toLowerCase() ?? "";
                  return fileType != "jpeg" && fileType != "pdf";
                });

                if (hasInvalidFile) {
                  CustomWidgets.errorSnackBar(
                      content: "Select PDF and JPEG format only.");
                  return;
                }

                // Check for exceeding file limit
                if (selectedFiles.length + files.length > 3) {
                  CustomWidgets.errorSnackBar(
                      content: "You can select up to 3 files only.");
                  return;
                }

                // Add valid files to the selectedFiles list
                setState(() {
                  selectedFiles.addAll(
                    files
                        .map((file) => file.path!)
                        .where((filePath) =>
                            filePath.endsWith(".pdf") ||
                            filePath.endsWith(".jpeg"))
                        .take(3 - selectedFiles.length), // Limit selection to 3
                  );
                });
              }
            }

            return AlertDialog(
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
                      border: Border.all(color: pinkColor, width: 1),
                    ),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        if (selectedFiles.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: selectedFiles.map((filePath) {
                              String fileName = filePath.split('/').last;
                              return GestureDetector(
                                onTap: () async {
                                  try {
                                    await OpenFilex.open(filePath);
                                  } catch (e) {
                                    CustomWidgets.errorSnackBar(
                                        content: "Failed to open file");
                                  }
                                },
                                child: Container(
                                  width: 100,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: pinkColor,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: CustomText(
                                    text: fileName,
                                    textColor: whiteColor,
                                    maxlines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textSize: 11,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        SizedBox(height: 2.h),
                        GestureDetector(
                          onTap: () async {
                            await pickFiles();
                          },
                          child: CertificateUploadWidget(),
                        ),
                        SizedBox(height: 2.h),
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
                            SizedBox(width: 2.h),
                            Expanded(
                              child: CustomButton(
                                onTap: () async {
                                  if (selectedFiles.isEmpty) {
                                    await pickFiles();
                                  } else {
                                    if (selectedFiles.isNotEmpty) {
                                      try {
                                        // Prepare files for upload
                                        List<Dio.MultipartFile> uploadFiles =
                                            selectedFiles.map((filePath) {
                                          return Dio.MultipartFile.fromFileSync(
                                            filePath,
                                            filename: filePath.split('/').last,
                                          );
                                        }).toList();

                                        // Create FormData
                                        Dio.FormData formData =
                                            Dio.FormData.fromMap({
                                          "files": uploadFiles,
                                          "certificateName": name,
                                          if (isOtherCertificate)
                                            "otherCertificateName":
                                                otherCertificateName,
                                        });

                                        // Show loading dialog
                                        CustomWidgets.showLoader();

                                        // API call
                                        var response = await DioClient()
                                            .putMultipart(
                                                "${ApiUrls.uploadCertificateFile}?contractorId=$contractorId",
                                                formData,
                                                userToken: widget.userToken);

                                        // Close loader
                                        Get.back();

                                        if (response != null) {
                                          var parsedResponse = SingleResponse<
                                              Contractor>.fromJson(
                                            response.data,
                                            (json) => Contractor.fromJson(json),
                                          );

                                          if (parsedResponse.success ?? false) {
                                            List<String> uploadedUrls =
                                                selectedFiles.map((filePath) {
                                              return "file://$filePath";
                                            }).toList();
                                            if (isOtherCertificate &&
                                                otherCertificateName != null) {
                                              var otherCertificateId = parsedResponse
                                                  .data
                                                  ?.certifications
                                                  ?.first
                                                  .other
                                                  ?.certificates
                                                  .firstWhere(
                                                      (cert) =>
                                                          cert.otherCertificateName ==
                                                          otherCertificateName,
                                                      orElse: () =>
                                                          OtherCertificate())
                                                  .id;
                                              setState(() {
                                                otherCertification.add({
                                                  "title": otherCertificateName,
                                                  "id": otherCertificateId,
                                                  "fileNames": selectedFiles
                                                      .map((filePath) {
                                                    return filePath
                                                        .split('/')
                                                        .last;
                                                  }).toList(),
                                                  "fileUrls": uploadedUrls,
                                                });
                                              });
                                            } else {
                                              setState(() {
                                                uploadedCertificates[name] =
                                                    selectedFiles
                                                        .map((filePath) {
                                                  return filePath
                                                      .split('/')
                                                      .last;
                                                }).toList();
                                                uploadedFileUrls[name] =
                                                    uploadedUrls;
                                              });
                                            }
                                            await Future.delayed(const Duration(
                                                milliseconds: 700));
                                            Get.back();
                                          } else {
                                            CustomWidgets.errorSnackBar(
                                                content: parsedResponse.message
                                                    .toString());
                                          }
                                        }
                                      } catch (e) {
                                        Get.back();
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Failed to upload files: $e");
                                      }
                                    } else {
                                      CustomWidgets.errorSnackBar(
                                          content:
                                              "Please select at least one file.");
                                    }
                                  }
                                },
                                color: pinkColor,
                                title:
                                    selectedFiles.isEmpty ? "Select" : "Upload",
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
          },
        );
      },
    );
  }
}
