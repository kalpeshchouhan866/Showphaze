import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

import 'custom_button.dart';

class ImagePickerUtility {
  // /// Pick image from Gallery and return cropped image
  static Future<File?> pickImageFromGallery() async {
    checkPermsissions();
    var path = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (path == null) return null; // User cancelled
    CroppedFile? croppedPath = await cropSelectedImage(path.path);
    if (croppedPath == null) return null; // User cancelled cropping
    return File(croppedPath.path);
  }

  /// Pick image from Camera and return cropped image
  static Future<File?> pickImageFromCamera() async {
    checkPermsissions();
    var path = await ImagePicker().pickImage(source: ImageSource.camera);
    if (path == null) return null; // User cancelled
    CroppedFile? croppedPath = await cropSelectedImage(path.path);
    if (croppedPath == null) return null; // User cancelled cropping
    return File(croppedPath.path);
  }

  static String generateRandomString(int len) {
    var r = Random();
    return String.fromCharCodes(
        List.generate(len, (index) => r.nextInt(33) + 89));
  }

  /// Takes image input
  static Future cropSelectedImage(String filePath) async {
    return await ImageCropper().cropImage(
        sourcePath: filePath,
        compressQuality: 100,
        aspectRatio: const CropAspectRatio(ratioX: 1.0, ratioY: 1.0),
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'Cropper',
              toolbarColor: Colors.black,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false),
          IOSUiSettings(
            title: 'Cropper',
          ),
        ]);
  }

  static Future checkPermsissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.photos,
      Permission.camera,
      Permission.storage
    ].request();
  }

  static openPermissionDialog(String permission) {
    showDialog(
      context: Get.overlayContext!,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
              "You have denied the $permission permission. Please open the app settings and enable the permission"),
          actions: [
            Column(
              children: [
                const SizedBox(height: 20),
                const Divider(thickness: 2),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                  child: SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      title: 'Open Settings',
                      color: pinkColor,
                      onTap: () {
                        Get.back();
                        openAppSettings();
                      },
                    ),
                  ),
                ),
              ],
            )
          ],
        );
      },
    );
  }
}
