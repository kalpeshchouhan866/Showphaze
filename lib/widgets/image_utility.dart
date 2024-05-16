import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:permission_handler/permission_handler.dart';

import 'package:path/path.dart' as path;
import 'package:sizer/sizer.dart';

import 'custom_button.dart';

class ImagePickerUtility {
  // /// Pick image from Gallery and return cropped image
  // static Future<File> pickImageFromGallery() async {
  //   checkPermsissions();
  //   var path = await ImagePicker().pickImage(source: ImageSource.gallery);
  //   CroppedFile? croppedPath = await cropSelectedImage(path!.path);
  //   // print(croppedPath!.path);
  //   return File(croppedPath!.path);
  // }
  //
  // /// Pick image from Camera and return cropped image
  // static Future pickImageFromCamera() async {
  //   checkPermsissions();
  //   var path = await ImagePicker().pickImage(source: ImageSource.camera);
  //   CroppedFile? croppedPath = await cropSelectedImage(path!.path);
  //   return File(croppedPath!.path);
  // }

  static String generateRandomString(int len) {
    var r = Random();
    return String.fromCharCodes(
        List.generate(len, (index) => r.nextInt(33) + 89));
  }

  /// Takes image input
  // static Future cropSelectedImage(String filePath) async {
  //   return await ImageCropper().cropImage(
  //       sourcePath: filePath,
  //       compressFormat: ImageCompressFormat.png,
  //       aspectRatioPresets: [
  //         CropAspectRatioPreset.square,
  //       ],
  //       aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
  //       uiSettings: [
  //         AndroidUiSettings(
  //             toolbarTitle: 'Cropper',
  //             toolbarColor: Colors.black,
  //             toolbarWidgetColor: Colors.white,
  //             initAspectRatio: CropAspectRatioPreset.original,
  //             lockAspectRatio: false),
  //         IOSUiSettings(
  //           title: 'Cropper',
  //         ),
  //       ]);
  // }

  static Future checkPermsissions() async {
    // Map<Permission, PermissionStatus> statuses = await [
    //   Permission.photos,
    //   Permission.camera,
    //   Permission.storage,
    //   Permission.accessMediaLocation,
    //   Permission.manageExternalStorage,
    // ].request();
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
                      color: Colors.grey,
                      onTap: () {
                        Get.back();
                        // openAppSettings();
                      },
                      title: 'Open Settings',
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
