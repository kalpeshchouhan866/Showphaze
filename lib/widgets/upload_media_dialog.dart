// Replace upload_media_dialog.dart with this updated version:

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:intl/intl.dart';

import 'custom_storke_btn.dart';

class UploadMediaDialog {
  static Future<void> show(
    BuildContext context, {
    required Function(
            List<File> files, String caption, String date, String time)
        onUpload,
  }) {
    return showDialog(
      context: context,
      builder: (context) => _UploadMediaDialogContent(onUpload: onUpload),
    );
  }
}

class _UploadMediaDialogContent extends StatefulWidget {
  final Function(List<File> files, String caption, String date, String time)
      onUpload;

  const _UploadMediaDialogContent({
    required this.onUpload,
  });

  @override
  State<_UploadMediaDialogContent> createState() =>
      _UploadMediaDialogContentState();
}

class _UploadMediaDialogContentState extends State<_UploadMediaDialogContent> {
  List<File> selectedFiles = [];
  final TextEditingController captionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  static const int maxFileSizeInBytes = 50 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    timeController.text = DateFormat('hh:mm a').format(DateTime.now());
  }

  @override
  void dispose() {
    captionController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  Future<bool> _validateFileSize(File file) async {
    final fileSize = await file.length();
    if (fileSize > maxFileSizeInBytes) {
      final fileSizeInMB = (fileSize / (1024 * 1024)).toStringAsFixed(2);
      Get.snackbar(
        "File Too Large",
        "File size is ${fileSizeInMB}MB. Maximum allowed is 50MB.",
        backgroundColor: redColor,
        colorText: whiteColor,
        duration: const Duration(seconds: 3),
      );
      return false;
    }
    return true;
  }

  void _showMediaOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: blackColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(3.h),
        decoration: BoxDecoration(
          color: blackColor,
          border: Border.all(color: pinkColor),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomText(
              text: "Select Media Source",
              textColor: whiteColor,
              fontWeight: FontWeight.bold,
              textSize: 16,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: pinkColor, size: 28),
              title: const CustomText(
                text: "Camera",
                textColor: whiteColor,
                textSize: 14,
              ),
              onTap: () {
                Get.back();
                _showCameraOptions();
              },
            ),
            const Divider(color: pinkColor, height: 1),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: pinkColor, size: 28),
              title: const CustomText(
                text: "Gallery",
                textColor: whiteColor,
                textSize: 14,
              ),
              subtitle: const CustomText(
                text: "Select photos and videos",
                textColor: whiteColor,
                fontWeight: FontWeight.w300,
                textSize: 10,
              ),
              onTap: () {
                Get.back();
                _pickFromGallery();
              },
            ),
            const Divider(color: pinkColor, height: 1),
            ListTile(
              leading: const Icon(Icons.folder, color: pinkColor, size: 28),
              title: const CustomText(
                text: "Files",
                textColor: whiteColor,
                textSize: 14,
              ),
              subtitle: const CustomText(
                text: "Browse all files",
                textColor: whiteColor,
                fontWeight: FontWeight.w300,
                textSize: 10,
              ),
              onTap: () {
                Get.back();
                _pickFiles();
              },
            ),
            SizedBox(height: 2.h),
            CustomButton(
              onTap: () => Get.back(),
              color: Colors.transparent,
              title: "Cancel",
            ),
          ],
        ),
      ),
    );
  }

  void _showCameraOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: blackColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(3.h),
        decoration: BoxDecoration(
          color: blackColor,
          border: Border.all(color: pinkColor),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomText(
              text: "Choose Camera Mode",
              textColor: whiteColor,
              fontWeight: FontWeight.bold,
              textSize: 16,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading:
                  const Icon(Icons.photo_camera, color: pinkColor, size: 28),
              title: const CustomText(
                text: "Take Photo",
                textColor: whiteColor,
                textSize: 14,
              ),
              onTap: () {
                Get.back();
                _pickPhotoFromCamera();
              },
            ),
            const Divider(color: pinkColor, height: 1),
            ListTile(
              leading: const Icon(Icons.videocam, color: pinkColor, size: 28),
              title: const CustomText(
                text: "Record Video",
                textColor: whiteColor,
                textSize: 14,
              ),
              onTap: () {
                Get.back();
                _recordVideoFromCamera();
              },
            ),
            SizedBox(height: 2.h),
            CustomButton(
              onTap: () => Get.back(),
              color: Colors.transparent,
              title: "Cancel",
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhotoFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      File file = File(photo.path);
      if (await _validateFileSize(file)) {
        setState(() {
          selectedFiles = [file]; // Replace instead of add
        });
      }
    }
  }

  Future<void> _recordVideoFromCamera() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        // maxDuration: const Duration(minutes: 10), // Add max duration
      );
      if (video != null) {
        File file = File(video.path);
        if (await _validateFileSize(file)) {
          setState(() {
            selectedFiles = [file];
          });
        }
      }
    } catch (e) {
      print('Error recording video: $e');
      if (mounted) {
        Get.snackbar(
          "Error",
          "Failed to record video. Please check camera permissions.",
          backgroundColor: redColor,
          colorText: whiteColor,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.media,
      allowMultiple: false, // Changed from true to false
    );

    if (result != null && result.paths.first != null) {
      File file = File(result.paths.first!);
      if (await _validateFileSize(file)) {
        setState(() {
          selectedFiles = [file]; // Replace instead of add
        });
      }
    }
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false, // Changed from true to false
      allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'mov'],
    );

    if (result != null && result.paths.first != null) {
      File file = File(result.paths.first!);
      if (await _validateFileSize(file)) {
        setState(() {
          selectedFiles = [file]; // Replace instead of add
        });
      }
    }
  }

  void _removeFile(File file) {
    setState(() {
      selectedFiles.remove(file);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      content: Container(
        width: 90.w,
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: pinkColor, width: 2),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: "Upload Media",
                textColor: whiteColor,
                fontWeight: FontWeight.bold,
                textSize: 18,
              ),
              SizedBox(height: 1.h),
              const CustomText(
                text: "Share photos or videos",
                textColor: whiteColor,
                fontWeight: FontWeight.w300,
                textSize: 12,
              ),
              SizedBox(height: 2.h),
              InkWell(
                onTap: _showMediaOptions,
                child: DottedBorder(
                  options: const RectDottedBorderOptions(
                    strokeWidth: 2,
                    color: pinkColor,
                    dashPattern: [8, 4],
                    padding: EdgeInsets.all(2),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          color: whiteColor,
                          size: 40,
                        ),
                        SizedBox(height: 2.h),
                        const CustomText(
                          text: "Add Media",
                          textColor: pinkColor,
                          fontWeight: FontWeight.w500,
                          textSize: 14,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 0.5.h),
                        const CustomText(
                          text:
                              "Accepted Formats: JPG, PNG, GIF, MP4, MOV (Max 50MB)",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (selectedFiles.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: selectedFiles.map((file) {
                    final isImage = file.path.toLowerCase().endsWith('.jpg') ||
                        file.path.toLowerCase().endsWith('.jpeg') ||
                        file.path.toLowerCase().endsWith('.png');
                    return Stack(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(color: pinkColor),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: isImage
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.file(
                                    file,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(
                                  Icons.videocam,
                                  color: whiteColor,
                                  size: 30,
                                ),
                        ),
                        Positioned(
                          right: -5,
                          top: -5,
                          child: InkWell(
                            onTap: () => _removeFile(file),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: redColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: whiteColor,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
              SizedBox(height: 2.h),
              CustomTextField(
                controller: captionController,
                heading: "Caption (Optional)",
                hintText: "Add a description or note about this file...",
                maxLines: 3,
                borderColor: pinkColor,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Date",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w400,
                          textSize: 12,
                        ),
                        SizedBox(height: 0.5.h),
                        CustomTextField(
                          controller: dateController,
                          maxLines: 1,
                          hintText: "YYYY-MM-DD",
                          borderColor: pinkColor,
                          readOnly: true,
                          suffixIcons: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.calendar_today,
                              color: whiteColor,
                              size: 20,
                            ),
                          ),
                          onClick: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setState(() {
                                dateController.text =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Time",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w400,
                          textSize: 12,
                        ),
                        SizedBox(height: 0.5.h),
                        CustomTextField(
                          controller: timeController,
                          maxLines: 1,
                          hintText: "HH:MM AM/PM",
                          borderColor: pinkColor,
                          readOnly: true,
                          suffixIcons: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.access_time,
                              color: whiteColor,
                              size: 20,
                            ),
                          ),
                          onClick: () async {
                            TimeOfDay? pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (pickedTime != null) {
                              final now = DateTime.now();
                              final dt = DateTime(
                                now.year,
                                now.month,
                                now.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );
                              setState(() {
                                timeController.text =
                                    DateFormat('hh:mm a').format(dt);
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Expanded(
                    child: CustomStrokeBtn(
                      onTap: () {
                        Get.back();
                      },
                      title: "Close",
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        if (selectedFiles.isEmpty) {
                          Get.snackbar(
                            "Error",
                            "Please select at least one file",
                            backgroundColor: redColor,
                            colorText: whiteColor,
                          );
                          return;
                        }
                        widget.onUpload(
                          selectedFiles,
                          captionController.text,
                          dateController.text,
                          timeController.text,
                        );
                      },
                      color: pinkColor,
                      title: "Upload Media",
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
}
