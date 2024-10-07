import 'dart:convert';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:sizer/sizer.dart';

import '../routes/Routes.dart';
import 'colors.dart';
import 'custom_button.dart';
import 'custom_text.dart';

class CustomWidgets {
  static customAppBar(
      {String? title,
      String? assetImage,
      Color? color,
      Function()? onTap,
      List<Widget>? actions,
      bool isTab = false,
      bool isDark = false,
      bool showBackIcon = true}) {
    return AppBar(
        backgroundColor: color ?? (isDark ? Colors.black : appColor),
        title: CustomText(
          text: (title ?? ""),
          fontWeight: FontWeight.w500,
          textColor: Colors.white,
          textSize: isTab ? 10 : 14,
        ),
        leading: showBackIcon
            ? IconButton(
                icon: const Icon(
                  CupertinoIcons.arrow_left,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => Get.back(),
              )
            : Container(),
        centerTitle: true,
        elevation: 0,
        actions: actions ?? [],
        systemOverlayStyle: SystemUiOverlayStyle.light);
  }

  static noAppBar({bool isDark = false}) {
    return AppBar(
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: appColor,
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.light);
  }

  static bool validateEmail(String email) {
    bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
    return emailValid;
  }

  static bool validatePassword(String password) {
    bool passwordValid =
        RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$')
            .hasMatch(password);
    return passwordValid;
  }

  static showToast({message}) {
    // return Fluttertoast.showToast(
    //   msg: message,
    //   toastLength: Toast.LENGTH_SHORT,
    //   gravity: ToastGravity.BOTTOM,
    //   backgroundColor: AppColor.blackColor,
    //   textColor: AppColor.whiteColor,
    //   fontSize: 13.0,
    // );
  }

  static showLoader() {
    return showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            margin: const EdgeInsets.all(30),
            decoration: BoxDecoration(
                color: blackColor, borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    CustomText(
                      text: "Please wait...",
                      textSize: 12,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w500,
                      textColor: Colors.white,
                    ),
                  ],
                )),
          ),
        ),
      ),
    );
  }

  static showLoadingLoader() {
    return showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            margin: const EdgeInsets.all(30),
            decoration: BoxDecoration(
                color: blackColor, borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    CustomText(
                      text: "Please wait...",
                      textSize: 12,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w500,
                      textColor: Colors.white,
                    ),
                  ],
                )),
          ),
        ),
      ),
    );
  }

  static showScreenLoader() {
    return Center(
      child: Container(
        height: 15.h,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
        margin: const EdgeInsets.all(30),
        decoration: BoxDecoration(
            color: blackColor, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CupertinoActivityIndicator(
              color: whiteColor,
              radius: 15,
            ),
            const SizedBox(
              height: 15,
            ),
            CustomText(
              text: "Please wait...",
              textSize: 12,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w500,
              textColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  static String timeAgo(DateTime fatchedDate) {
    DateTime currentDate = DateTime.now();

    var different = currentDate.difference(fatchedDate);

    if (different.inDays > 365) {
      return "${(different.inDays / 365).floor()} ${(different.inDays / 365).floor() == 1 ? "year" : "years"} ago";
    }
    if (different.inDays > 30) {
      return "${(different.inDays / 30).floor()} ${(different.inDays / 30).floor() == 1 ? "month" : "months"} ago";
    }
    if (different.inDays > 7) {
      return "${(different.inDays / 7).floor()} ${(different.inDays / 7).floor() == 1 ? "week" : "weeks"} ago";
    }
    if (different.inDays > 0) {
      return "${different.inDays} ${different.inDays == 1 ? "day" : "days"} ago";
    }
    if (different.inHours > 0) {
      return "${different.inHours} ${different.inHours == 1 ? "hour" : "hours"} ago";
    }
    if (different.inMinutes > 0) {
      return "${different.inMinutes} ${different.inMinutes == 1 ? "minute" : "minutes"} ago";
    }
    if (different.inMinutes == 0) return 'Just Now';

    return fatchedDate.toString();
  }

  static showImageViewer(List<String> urls, int index) {
    // ImageViewer.showImageSlider(images: urls, startingPosition: index);
  }

  // static Future<void> share(String text) async {
  //   await FlutterShare.share(
  //     title: 'Share link',
  //     text: text,
  //   );
  // }

  static successSnackBar(
      {required String content, Color textColor = blackColor}) {
    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }
    return Get.snackbar('Success', content,
        backgroundColor: Colors.green[100]!.withOpacity(0.8),
        borderRadius: 10,
        colorText: textColor);
  }

  static errorSnackBar({
    required String content,
    Color textColor = whiteColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.closeAllSnackbars();
    // if (Get.isSnackbarOpen) {
    //   Get.closeAllSnackbars();
    // }
    return Get.snackbar('Error', content,
        backgroundColor: Colors.red[400],
        colorText: textColor,
        borderRadius: 10,
        duration: duration);
  }

  static CachedNetworkImage cachedNetworkImageCustom(
          {required String imageUrl,
          double? height,
          double? width,
          bool isShowLoader = true,
          BoxFit fit = BoxFit.cover,
          Color? color}) =>
      CachedNetworkImage(
          fit: fit,
          imageUrl: imageUrl,
          height: height,
          width: width,
          // memCacheHeight: 500,
          // memCacheHeight: 800,
          // memCacheWidth: 800,
          // cacheManager: CacheManager(Config("fluttercampus",
          //     stalePeriod: const Duration(days: 2), maxNrOfCacheObjects: 200
          //   //one week cache period
          // )),
          filterQuality: FilterQuality.high,
          placeholder: (context, url) => CupertinoActivityIndicator(
                color: color ?? Colors.grey,
              ),
          errorWidget: (context, url, error) => Container());

  static String getGreetings() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    }
    if (hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  static String formattedStringDated(String date) {
    if (date.isEmpty) return '';
    try {
      // Check if the date string has a time component and adjust parsing accordingly
      DateTime inputDate;
      if (date.contains('T') || date.contains('Z')) {
        inputDate = DateTime.parse(date); // ISO 8601 format with time
      } else {
        // Assume the date is in 'yyyy-MM-dd' format without time
        inputDate = DateFormat('yyyy-MM-dd').parse(date);
      }
      var outputFormat = DateFormat('yyyy-MM-dd');
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    } catch (e) {
      print('Error parsing date: $e');
      return ''; // or return a default value like 'Invalid Date'
    }
  }

  static String formattedStringDates(String date) {
    if (date.contains('/')) {
      return date;
    }
    if (date == '') return '';
    if (date.contains('-')) {
      var inputFormat = DateFormat('MM-dd-yyyy'); // Define the expected input format
      var inputDate = inputFormat.parse(date); // Parse the date
      var outputFormat = DateFormat('MM/dd/yyyy'); // Define the desired output format
      var outputDate = outputFormat.format(inputDate); // Format the date
      return outputDate;
    } else {
      // If the date is already in a valid format for DateTime.parse
      var inputDate = DateTime.parse(date);
      var outputFormat = DateFormat('MM/dd/yyyy');
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    }
  }

  static formattedStringDate(String date) {
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('MM/dd/yyy');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringDateYy(String date) {
    if (date.isEmpty) return '';
    if (date.contains('/')) {
      return date;
    }
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('MM/dd/yyyy');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringDateMonYyyy(String date) {
    if (date.isEmpty) return '';
    if (date.contains('/')) {
      return date;
    }
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('dd MMM, yyyy');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringTime(String date) {
    if (!date.contains("T")) {
      return date;
    }
    var inputDate = DateTime.parse(date).toLocal();
    var outputFormat = DateFormat('hh:mm a');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringDate2(String date) {
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('MM/dd/yyyy');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringDateTime(String date) {
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('yyyy-MM-dd hh:mm a');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedMSSqlDateTime(String date) {
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

/*  static formattedStringDateTimeWithFormatIOS(String date, String format) {
    var inputFormat = DateFormat('yyyy-MM-dd');
    var inputDate = inputFormat.parse(date).toLocal();
    var outputFormat = DateFormat(format);
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }*/

  static String formattedStringDateTimeWithFormatIOS(
      String date, String format) {
    try {
      if (date.isEmpty) {
        return '';
      }
      var inputFormat = DateFormat('yyyy-MM-dd');
      var inputDate = inputFormat.parse(date).toLocal();
      var outputFormat = DateFormat(format);
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    } catch (e) {
      print('Error parsing date: $e');
      return '';
    }
  }

  static String formattedStringDateTimeWithFormatIOSNotification(
      String date, String format) {
    try {
      if (date.isEmpty) {
        return '';
      }
      // var inputFormat = DateFormat('yyyy-MM-ddTHH:mm:ss.SSSZ');
      var inputDate = DateTime.parse(date).toLocal();
      var outputFormat = DateFormat(format);
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    } catch (e) {
      print('Error parsing date: $e');
      return '';
    }
  }

  static formattedStringDateTimeWithFormat(String date, String format) {
    // var inputDate = DateTime.parse(date).toLocal();
    // var outputFormat = DateFormat(format);
    // var outputDate = outputFormat.format(inputDate);
    var parts = date.split(' ');
    var dateParts = parts[0].split('-');
    var timeParts = parts[1].split(':');

    DateTime utcTime = DateTime.utc(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
      int.parse(timeParts[2].split('.')[0]),
      int.parse(timeParts[2].split('.')[1]),
    );
    // Convert to local time
    DateTime localTime = utcTime.toLocal();
    var outputFormat = DateFormat(format);
    var outputDate = outputFormat.format(localTime);
    return outputDate;
  }

  static String formatMobileNumber(String? rawNumber) {
    if (rawNumber == null || rawNumber.isEmpty || rawNumber == 'null') {
      return '';
      // throw ArgumentError('Mobile number cannot be null or empty');
    }

    // Remove any non-digit characters from the raw number
    String digitsOnly = rawNumber.replaceAll(RegExp(r'\D'), '');

    // Check if the number of digits is exactly 10
    // if (digitsOnly.length != 10) {
    // return '';
    // throw ArgumentError('Mobile number must contain exactly 10 digits');
    // }

    // Format the number as XXX-XXX-XXXX
    String formattedNumber =
        '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';

    return formattedNumber;
  }

  static String combineDateAndTime(String date, String timeString) {
// Parse date
    DateTime parsedDate = date.contains('/')
        ? DateFormat('MM/dd/yyyy').parse(date)
        : DateTime.parse(date);
    int hour = int.parse(timeString.split(":")[0]);
    hour = timeString.contains("AM")
        ? (hour == 12 ? 0 : hour) // Convert 12 AM to 0 hours
        : (hour == 12
            ? 12
            : hour + 12); // Keep 12 PM as 12 hours, add 12 for other PM times
    // Parse time
    TimeOfDay parsedTime = TimeOfDay(
      hour: hour,
      minute: int.parse(timeString.split(":")[1].split(" ")[0]),
    );

    // Combine date and time into a DateTime object
    DateTime combinedDateTime = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );
    return combinedDateTime.toUtc().toIso8601String();
  }

  static double roundOfValue(double val, int places) {
    num mod = pow(10.0, places);
    return ((val * mod).round().toDouble() / mod);
  }

  static List<dynamic> getJsonListFromString(dynamic similarList) {
    List<dynamic> stringSimilarList = [];
    if (GetPlatform.isIOS) {
      stringSimilarList = similarList.map((item) {
        Map<String, String> stringMap = {};
        item.forEach((key, value) {
          stringMap[key] = value.toString();
        });
        return jsonEncode(stringMap);
      }).toList();
    } else {
      stringSimilarList = jsonDecode(similarList);
    }
    return stringSimilarList;
  }

  static String formatEventAddress(
      {String? venue,
      String? venueAddressLine1,
      String? venueAddressLine2,
      String? venueCity,
      String? venueState,
      String? venueZipCode}) {
    String address = '';
    address = venue ?? '';
    if (venueAddressLine1 != null && venueAddressLine1.isNotEmpty) {
      address += ', $venueAddressLine1';
    }
    if (venueAddressLine2 != null && venueAddressLine2.isNotEmpty) {
      address += '\n$venueAddressLine2';
    }
    if (venueCity != null && venueCity.isNotEmpty) {
      address += '\n$venueCity';
    }
    if (venueState != null && venueState.isNotEmpty) {
      address += ', $venueState';
    }
    if (venueZipCode != null && venueZipCode.isNotEmpty) {
      address += ', $venueZipCode';
    }

    return address;
  }

  static noDataPlaceHolder() {
    return Container(
        height: Get.height / 2,
        child: Center(
            child: CustomText(
          text: "No data found",
          textColor: whiteColor,
        )));
  }

  static String removeStringNullValue(String value) {
    return (value ?? "0").isNotEmpty && (value ?? "0") != "<null>"
        ? value ?? "0"
        : "N/A";
  }

  static String getFormattedDateTime() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(DateTime.now().toUtc());
  }

  static Widget commonMoreDataInItem(String title, String value) {
    return Row(
      children: [
        CustomText(
          text: title,
          textSize: 13,
        ),
        Expanded(
          child: CustomText(
            text: value,
            textSize: 13,
            fontWeight: FontWeight.w500,
            textColor: appColor,
          ),
        ),
      ],
    );
  }

  static Widget commonHomeItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          textSize: 13,
        ),
        CustomText(
          text: value,
          textSize: 14,
          fontWeight: FontWeight.w500,
          textColor: appColor,
        ),
      ],
    );
  }

  static bool getIsTab() {
    final data = MediaQueryData.fromWindow(WidgetsBinding.instance.window);

    return data.size.shortestSide >= 600;
  }
}
