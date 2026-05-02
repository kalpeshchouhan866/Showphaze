import 'dart:convert';
import 'dart:developer';
import 'dart:math' as Math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:sizer/sizer.dart';

import 'colors.dart';
import 'custom_button.dart';
import 'custom_text.dart';
import 'package:timezone/timezone.dart' as tz;

class CustomWidgets {
  static bool _isLoading = false;
  static final GlobalKey<NavigatorState> _loaderNavigatorKey =
      GlobalKey<NavigatorState>();
  static const String _loaderBarrierLabel = 'loader_dialog';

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
    final emailRegex = RegExp(
        r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$");
    return emailRegex.hasMatch(email);
  }

  static String sanitizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  static String getDisplayEmail(String? email) {
    if (email == null ||
        email.isEmpty ||
        email.contains('NA') ||
        email.contains('@emaildoesnotexistforthisuser.com')) {
      return "";
    }
    return email;
  }

  static bool validatePhoneNumber(String phoneNumber) {
    // Regular expression for valid phone numbers
    String phonePattern = r'^[2-9][0-9]{9}$';
    return RegExp(phonePattern).hasMatch(phoneNumber);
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

  static Future<void> showLoader() async {
    if (_isLoading || Get.context == null) {
      log('CustomWidgets: showLoader skipped: isLoading=$_isLoading, context=${Get.context}'); // Debug log
      return;
    }
    _isLoading = true;
    log('CustomWidgets: Showing loader'); // Debug log
    try {
      await showDialog(
        context: Get.context!,
        barrierDismissible: false,
        useRootNavigator: true,
        barrierLabel: _loaderBarrierLabel,
        routeSettings: const RouteSettings(name: _loaderBarrierLabel),
        builder: (_) => const Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    SizedBox(height: 15),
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
            ),
          ),
        ),
      ).then((_) {
        _isLoading = false;
        log('CustomWidgets: Loader dialog closed via completion'); // Debug log
      });
    } catch (e) {
      _isLoading = false;
      log('CustomWidgets: Error showing loader: $e'); // Debug log
    }
  }

  static Future<void> showLoaderOpportunity() async {
    // if (_isLoading || Get.context == null) {
    //   log('CustomWidgets: showLoader skipped: isLoading=$_isLoading, context=${Get.context}'); // Debug log
    //   return;
    // }
    // _isLoading = true;
    // log('CustomWidgets: Showing loader'); // Debug log
    try {
      await showDialog(
        context: Get.context!,
        barrierDismissible: false,
        useRootNavigator: true,
        barrierLabel: _loaderBarrierLabel,
        routeSettings: const RouteSettings(name: _loaderBarrierLabel),
        builder: (_) => const Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    SizedBox(height: 15),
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
            ),
          ),
        ),
      );
      // .then((_) {
      //   _isLoading = false;
      //   log('CustomWidgets: Loader dialog closed via completion'); // Debug log
      // });
    } catch (e) {
      _isLoading = false;
      log('CustomWidgets: Error showing loader: $e'); // Debug log
    }
  }

  static cupertino() {
    return const Center(
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoActivityIndicator(
                color: whiteColor,
                radius: 15,
              ),
              SizedBox(height: 15),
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
      ),
    );
  }

  static void hideLoader() {
    if (!_isLoading || Get.context == null) {
      log('CustomWidgets: hideLoader skipped: isLoading=$_isLoading, context=${Get.context}'); // Debug log
      return;
    }
    log('CustomWidgets: Hiding loader'); // Debug log
    try {
      Navigator.of(Get.context!, rootNavigator: true).pop();
      _isLoading = false;
    } catch (e) {
      log('CustomWidgets: Error hiding loader: $e'); // Debug log
    }
  }

  static bool get isLoading => _isLoading;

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
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    SizedBox(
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
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CupertinoActivityIndicator(
              color: whiteColor,
              radius: 15,
            ),
            SizedBox(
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

  static String? getEstimateButtonText(Configuration estimate,
      {required bool isClient}) {
    final isSubmit = estimate.isEstimateSubmitted == true;
    final isReject = estimate.isEstimateRejected == true;
    final isApprove = estimate.isEstimateApproved == true;
    final isRevised = estimate.isEstimateRevised == true;

    // Case 1: Submitted AND (Approved or Rejected) => Show "Revise Estimate" (non-client only)
    if (isSubmit && (isApprove || isReject)) {
      return isClient
          ? "The estimate has been approved"
          : "Shared revised Estimate";
    }

    // Case 2: Submitted but neither approved nor rejected =>
    if (isSubmit && !isApprove && !isReject) {
      return isClient ? "Click here to Approve" : "Shared revised Estimate";
    }

    // Case 3: Nothing is submitted => show "Submit" only for non-client
    if (!isSubmit && !isApprove && !isReject && !isRevised) {
      return isClient ? null : "Share with client";
    }

    return null;
  }

  static bool isEstimateButtonEnabled(Configuration estimate,
      {required bool isClient}) {
    final isSubmit = estimate.isEstimateSubmitted == true;
    final isReject = estimate.isEstimateRejected == true;
    final isApprove = estimate.isEstimateApproved == true;
    final isRevised = estimate.isEstimateRevised == true;

    if (isClient) {
      return (isSubmit && !isApprove);
    }

    // For internal users (non-clients)
    return !isApprove; // You can tweak this logic based on revised or rejected states
  }

  static String getCurrentStatusOfEstimate(Configuration estimate,
      {required bool isClient}) {
    final isSubmit = estimate.isEstimateSubmitted == true;
    final isReject = estimate.isEstimateRejected == true;
    final isApprove = estimate.isEstimateApproved == true;
    final isRevised = estimate.isEstimateRevised == true;

    if (isSubmit && !isReject && !isApprove) {
      return isClient
          ? (isRevised
              ? "Revised Estimate Approval Pending"
              : "Estimate Approval Pending")
          : (isRevised
              ? "Revised Estimate Sent To Client"
              : "Estimate Sent To Client");
    }

    if (isSubmit && isReject && !isApprove) {
      return isRevised ? "Revised Estimate Rejected" : "Estimate Rejected";
    }

    if (isSubmit && !isReject && isApprove) {
      return isRevised ? "Revised Estimate Approved" : "Estimate Approved";
    }

    return "";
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

  /// Safely closes all open snackbars and then shows a new one.
  ///
  /// The crash `!_transitionCompleter.isCompleted` in `SnackbarController
  /// ._removeEntry` happens when two close/show operations race:
  ///   1. A snackbar starts its dismiss animation.
  ///   2. Before the animation finishes, `closeAllSnackbars()` (or a new
  ///      `Get.snackbar()`) calls `_removeEntry()` a second time on the same
  ///      controller whose `_transitionCompleter` is already completed.
  ///
  /// Fix: wrap the close in try/catch (guard against already-disposed
  /// controllers) and defer the new snackbar until the next microtask so
  /// any in-flight animation frame has a chance to settle.
  static Future<void> _safeShowSnackbar({
    required String title,
    required String message,
    required Color backgroundColor,
    Color textColor = blackColor,
    Duration duration = const Duration(seconds: 3),
  }) async {
    if (Get.context == null) return;

    // Close any currently-open snackbar safely.
    if (Get.isSnackbarOpen) {
      try {
        Get.closeAllSnackbars();
      } catch (e) {
        debugPrint(
            'CustomWidgets._safeShowSnackbar: error closing snackbars: $e');
      }
      // Give the dismiss animation exactly one frame to complete so
      // _transitionCompleter.isCompleted is true before we enqueue the next.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    // Double-check context is still valid after the await.
    if (Get.context == null) return;

    try {
      Get.snackbar(
        title,
        message,
        backgroundColor: backgroundColor,
        colorText: textColor,
        borderRadius: 10,
        duration: duration,
      );
    } catch (e) {
      debugPrint('CustomWidgets._safeShowSnackbar: error showing snackbar: $e');
    }
  }

  static Future<void> successSnackBar(
      {required String content, Color textColor = blackColor}) async {
    await _safeShowSnackbar(
      title: 'Success',
      message: content,
      backgroundColor: Colors.green[100]!.withOpacity(0.8),
      textColor: textColor,
    );
  }

  // static alertSnackBar(
  //     {required String content, Color textColor = blackColor}) {
  //   if (Get.isSnackbarOpen) {
  //     Get.closeAllSnackbars();
  //   }
  //   return Get.snackbar('Alert', content,
  //       backgroundColor: Colors.green[100]!.withOpacity(0.8),
  //       borderRadius: 10,
  //       colorText: textColor);
  // }

  static alertSnackBar(Widget message) {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.green[100]!.withOpacity(0.8),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image(
              //   image: const AssetImage("assets/images/ic_success.png"),
              //   height: 10.h,
              // ),
              // SizedBox(
              //   height: 2.h,
              // ),
              message,
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                  onTap: () {
                    Get.back();
                  },
                  color: const Color(0xff200445),
                  title: "Ok")
              // CustomStrokeBtn(
              //   borderColor: blackColor,
              //   textColor: blackColor,
              //   onTap: () {
              //     Get.back();
              //   },
              //   title: "Ok",
              // ),
            ],
          ),
        );
      },
    ).then((_) {
      Get.back();
    });
  }

  static Future<void> errorSnackBar({
    required String content,
    Color textColor = whiteColor,
    Duration duration = const Duration(seconds: 3),
  }) async {
    await _safeShowSnackbar(
      title: 'Error',
      message: content,
      backgroundColor: Colors.red[400]!,
      textColor: textColor,
      duration: duration,
    );
  }

  /// Convenience wrapper for callers that use [Get.snackbar] directly.
  /// Prefer this over raw [Get.snackbar] calls to avoid the
  /// `SnackbarController._removeEntry` assertion crash.
  static void safeSnackbar(
    String title,
    String message, {
    Color? backgroundColor,
    Color textColor = blackColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    _safeShowSnackbar(
      title: title,
      message: message,
      backgroundColor: backgroundColor ?? Colors.grey[800]!,
      textColor: textColor,
      duration: duration,
    );
  }

  static String twoLetters(String? value) {
    if (value == null || value.isEmpty) return '';
    return value.length >= 2 ? value.substring(0, 2) : value;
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
      log('Error parsing date: $e');
      return ''; // or return a default value like 'Invalid Date'
    }
  }

  static String formattedStringDates(String date) {
    if (date.contains('/')) {
      return date;
    }
    if (date == '') return '';
    if (date.contains('-')) {
      var inputFormat =
          DateFormat('yyyy-MM-dd'); // Define the expected input format
      var inputDate = inputFormat.parse(date); // Parse the date
      var outputFormat =
          DateFormat('E MM/dd/yyyy'); // Define the desired output format
      var outputDate = outputFormat.format(inputDate); // Format the date
      return outputDate;
    } else {
      // If the date is already in a valid format for DateTime.parse
      var inputDate = DateTime.parse(date);
      var outputFormat = DateFormat('E MM/dd/yyyy');
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    }
  }

  static formattedStringDate(String? date) {
    if (date == null || date.isEmpty) return 'invalid date';
    if (RegExp(r'^(Mon|Tue|Wed|Thu|Fri|Sat|Sun)\s').hasMatch(date)) {
      return date; // Already formatted, return as is
    }
    var inputDate = DateTime.parse(date);
    var outputFormat = DateFormat('E MM/dd/yyy');
    var outputDate = outputFormat.format(inputDate);
    return outputDate;
  }

  static formattedStringDateYy(String? date) {
    if (date == null || date.isEmpty) return '';

    try {
      // If the date already contains '/' assume it's already formatted
      if (date.contains('/')) {
        return date;
      }

      // Handle numeric timestamp (milliseconds since epoch)
      if (RegExp(r'^\d+$').hasMatch(date)) {
        final timestamp = int.parse(date);
        final inputDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final outputFormat = DateFormat('E MM/dd/yyyy');
        return outputFormat.format(inputDate);
      }

      // Otherwise, assume it's a regular date string (e.g., "2025-10-22T12:30:00Z")
      final inputDate = DateTime.parse(date);
      final outputFormat = DateFormat('E MM/dd/yyyy');
      return outputFormat.format(inputDate);
    } catch (e) {
      // If any parsing fails, return empty or fallback
      debugPrint('Date parse error: $e for value $date');
      return '';
    }
  }

  static String formattedStringDateMonYyyy(String date) {
    if (date.isEmpty) return '';

    if (date.contains('/')) {
      return date;
    }

    if (RegExp(r'^\d{2}-\d{2}-\d{4}$').hasMatch(date)) {
      try {
        var inputFormat = DateFormat('MM-dd-yyyy');
        var inputDate = inputFormat.parse(date);
        var outputFormat = DateFormat('dd MMM, yyyy');
        return outputFormat.format(inputDate);
      } catch (e) {
        return 'Invalid date';
      }
    }

    try {
      // Attempt to parse the date using a general DateTime parser
      var inputDate = DateTime.parse(date);
      var outputFormat = DateFormat('dd MMM, yyyy');
      return outputFormat.format(inputDate);
    } catch (e) {
      return 'Invalid date';
    }
  }

  static String formattedStringDateMonthDayYear(String date) {
    if (date.isEmpty) return '';
    try {
      DateTime inputDate;
      // Check if the date is a numeric string (Unix timestamp in milliseconds)
      if (RegExp(r'^\d+$').hasMatch(date)) {
        int timestamp = int.parse(date);
        inputDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
      } else {
        // Handle ISO 8601 or 'yyyy-MM-dd' formats
        if (date.contains('T') || date.contains('Z')) {
          inputDate = DateTime.parse(date);
        } else {
          inputDate = DateFormat('yyyy-MM-dd').parse(date);
        }
      }
      // Define the desired output format: 'E MM/dd/yyyy' (e.g., Wed 10/16/2024)
      var outputFormat = DateFormat('E MM/dd/yyyy');
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    } catch (e) {
      log('Error parsing date: $e');
      return ''; // Return an empty string if an error occurs
    }
  }

  static String formattedStringTime(String date) {
    log('date $date');
    try {
      if (date == 'TBD') {
        return 'TBD';
      }
      if (!date.contains("T")) {
        return date;
      }
      var inputDate = DateTime.parse(date).toLocal();
      var outputFormat = DateFormat('hh:mm a');
      var outputDate = outputFormat.format(inputDate);
      return outputDate;
    } catch (e) {
      return '';
    }
  }

  static String timezoneToUtc(String date, String timezone) {
    if (!date.contains("T")) {
      return date;
    }
    var inputDate = DateTime.parse(date);
    var utcDate = inputDate.toUtc();
    var outputFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    var outputDate = outputFormat.format(utcDate);
    return outputDate;
  }

  static String convertToUTC2(String timeString) {
    // Define the input format
    DateFormat inputFormat = DateFormat("hh:mm a");

    // Parse the time string into a DateTime object
    DateTime localTime = inputFormat.parse(timeString);

    // Convert to UTC
    DateTime utcTime = localTime.toUtc();

    return DateFormat('yyyy-MM-dd HH:mm:ss').format(utcTime);
  }

  static String convertToUtc(String localTime, DateTime date, String timeZone) {
    // Normalize whitespace: replace non-breaking spaces and multiple spaces
    localTime = localTime
        .replaceAll('\u00A0', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Log the normalized input for debugging
    log('Normalized Local Time: "$localTime"');

    // Determine time format (12-hour format or 24-hour format)
    DateFormat timeFormat;
    if (localTime.contains('AM') || localTime.contains('PM')) {
      timeFormat = DateFormat('hh:mm a'); // 12-hour format
    } else {
      timeFormat = DateFormat('HH:mm'); // 24-hour format
    }

    DateTime? parsedTime;

    try {
      if (localTime.isNotEmpty) {
        parsedTime = timeFormat.parse(localTime);
      }
    } catch (e) {
      log('Error parsing local time: "$localTime". Exception: $e');
      throw FormatException(
          "Error parsing local time: '$localTime'. Ensure it is in 'hh:mm a' or 'HH:mm' format.");
    }

    // Combine with the provided date
    DateTime combinedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      parsedTime?.hour ?? 0,
      parsedTime?.minute ?? 0,
    );

    // Check if the provided timezone is valid
    tz.Location? location;
    try {
      location = tz.getLocation(timeZone);
    } catch (e) {
      throw FormatException(
          "Invalid time zone: '$timeZone'. Ensure the time zone is valid.");
    }

    // Create a TZDateTime object in the specified timezone
    var localDateTime = tz.TZDateTime(
      location,
      combinedDateTime.year,
      combinedDateTime.month,
      combinedDateTime.day,
      combinedDateTime.hour,
      combinedDateTime.minute,
    );

    // Convert to UTC
    var utcDateTime = localDateTime.toUtc();

    // Format as ISO 8601 string
    String utcFormatted = utcDateTime.toIso8601String();

    return utcFormatted; // This will return the time in "2024-11-06T04:30:00.000Z" format
  }

  static String utcToTimezone(String utcDate, String timezone) {
    try {
      // Check if utcDate is empty or null
      if (utcDate.isEmpty || !utcDate.contains("T")) {
        return "";
      }

      // Parse the input UTC date
      var inputDate = DateTime.parse(utcDate).toUtc();

      // Check if timezone is empty or invalid
      if (timezone.isEmpty ||
          !tz.timeZoneDatabase.locations.containsKey(timezone)) {
        return "";
      }

      var location = tz.getLocation(timezone);

      var localTime = tz.TZDateTime.from(inputDate, location);

      var outputFormat = DateFormat('hh:mm a');
      var outputDate = outputFormat.format(localTime);

      return outputDate;
    } catch (e) {
      return "";
    }
  }

  static String utcToTimezoneDateAndTime(String utcDate, String timezone) {
    try {
      // Check if utcDate is empty or null
      if (utcDate.isEmpty || !utcDate.contains("T")) {
        return "";
      }

      // Parse the input UTC date
      var inputDate = DateTime.parse(utcDate).toUtc();

      // Check if timezone is empty or invalid
      if (timezone.isEmpty ||
          !tz.timeZoneDatabase.locations.containsKey(timezone)) {
        return "";
      }

      var location = tz.getLocation(timezone);

      var localTime = tz.TZDateTime.from(inputDate, location);

      // Optional: Format the output time as per your desired format
      var outputFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      var outputDate = outputFormat.format(localTime);

      return outputDate;
    } catch (e) {
      return "";
    }
  }

  static DateTime? utcToLocalDateTime(DateTime utcDate, String timezone) {
    try {
      // Check if timezone is valid
      if (timezone.isEmpty ||
          !tz.timeZoneDatabase.locations.containsKey(timezone)) {
        return null;
      }

      // Get the timezone location
      tz.Location location = tz.getLocation(timezone);

      // Convert UTC DateTime to the given timezone
      tz.TZDateTime localTime = tz.TZDateTime.from(utcDate, location);

      var outputFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
      var outputDate = outputFormat.parse(localTime.toString());

      log("Milliseconds: ${outputDate.millisecondsSinceEpoch}");

      return localTime; // Returns DateTime in local timezone
    } catch (e) {
      return null;
    }
  }

  static String utcDateAndTimeToLocal(String utcDate,
      [String format = "MMMM d, yyyy 'at' hh:mm a"]) {
    if (!utcDate.contains("T")) {
      return utcDate;
    }

    // Parse the UTC date string
    var inputDate = DateTime.parse(utcDate).toUtc();

    // Convert to local time
    var localTime = inputDate.toLocal();

    // Format the date in the required format
    var outputFormat = DateFormat(format);
    var outputDate = outputFormat.format(localTime);

    return outputDate;
  }

  static String utcDateAndTimeToTimezone(String utcDate, String timezone,
      [String format = "MMMM d, yyyy 'at' hh:mm a"]) {
    if (!utcDate.contains("T")) {
      return utcDate;
    }

    // Parse the UTC date string
    var inputDate = DateTime.parse(utcDate).toUtc();

    // Get the timezone location
    var location = tz.getLocation(timezone);

    // Convert the UTC time to the desired timezone
    var localTime = tz.TZDateTime.from(inputDate, location);

    // Format the date in the required format
    var outputFormat = DateFormat(format);
    var outputDate = outputFormat.format(localTime);

    return outputDate;
  }

  static String utcToLocalInMDYT(String utcDate) {
    if (!utcDate.contains("T")) {
      return utcDate;
    }

    // Parse the UTC date string
    var inputDate = DateTime.parse(utcDate).toUtc();

    var outputFormat = DateFormat("MMM d, yyyy 'at' hh:mm a");
    var outputDate = outputFormat.format(inputDate.toLocal());

    return outputDate;
  }

  static String utcToTimezoneWithDate(String utcDate, String timezone) {
    if (timezone.isEmpty) {
      return DateFormat("E MM/dd/yyyy 'at' hh:mm a")
          .format(DateTime.parse(utcDate).toLocal());
    }
    if (!utcDate.contains("T")) {
      return utcDate;
    }
    var inputDate = DateTime.parse(utcDate).toUtc();

    var location = tz.getLocation(timezone);

    var localTime = tz.TZDateTime.from(inputDate, location);

    var outputFormat = DateFormat("E MM/dd/yyyy 'at' hh:mm a");
    var outputDate = outputFormat.format(inputDate.toLocal());

    return outputDate;
  }

  static int calculateTimeDifference(
      String utcDate1, String utcDate2, String timezone) {
    try {
      // Check if the input dates are empty or invalid
      if (utcDate1.isEmpty ||
          utcDate2.isEmpty ||
          !utcDate1.contains("T") ||
          !utcDate2.contains("T")) {
        return 0;
      }

      // Parse the input UTC dates
      var inputDate1 = DateTime.parse(utcDate1).toUtc();
      var inputDate2 = DateTime.parse(utcDate2).toUtc();

      // Check if the timezone is empty or invalid
      if (timezone.isEmpty ||
          !tz.timeZoneDatabase.locations.containsKey(timezone)) {
        return 0;
      }

      // Get the timezone location
      var location = tz.getLocation(timezone);

      // Convert the UTC dates to the specified timezone
      var localDate1 = tz.TZDateTime.from(inputDate1, location);
      var localDate2 = tz.TZDateTime.from(inputDate2, location);

      // Calculate the time difference
      var difference = localDate2.difference(localDate1);

      // Format the difference in hours and minutes
      // var hours = difference.inHours;
      // var minutes = difference.inMinutes.remainder(60);

      return difference.inHours.abs();
    } catch (e) {
      return 0;
    }
  }

  static bool isAfterTimeOutInTimeZone(DateTime timeOut, String timeZone) {
    final location = tz.getLocation(timeZone);

    final tzTimeOut = tz.TZDateTime.from(timeOut, location);
    final tzNow = tz.TZDateTime.now(location);

    return tzNow.isAfter(tzTimeOut);
  }

  static bool isPoEnable(String timeIn, String timeOut, String timezone) {
    DateTime? timeInUtc = DateTime.tryParse(timeIn);
    DateTime? timeOutUtc = DateTime.tryParse(timeOut);

    // String timezone = 'Your/Timezone';

    // Check if both timeIn and timeOut are valid
    if (timeIn != "TBD" && timeOut != "TBD") {
      if (timeInUtc != null && timeOutUtc != null) {
        // Convert UTC time to the specified timezone
        var location = tz.getLocation(timezone);
        var timeInLocal = tz.TZDateTime.from(timeInUtc, location);
        var timeOutLocal = tz.TZDateTime.from(timeOutUtc, location);
        var nowLocal = tz.TZDateTime.now(location);

        if (nowLocal.isBefore(timeOutLocal)) {
          return false;
        } else if (nowLocal.isAfter(timeOutLocal)) {
          return true;
        }
      }
    } else {
      return true;
    }

    return false;
  }

  static formattedStringDate2(String date) {
    if (date.isEmpty) {
      return "";
    }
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

  static String formattedStringDateAndTime(String date, bool isNextTimeInLine) {
    // Parse the incoming date string (assumes it's in UTC)
    DateTime inputDate = DateTime.parse(date).toLocal();

    // Define the output format
    var outputFormat = isNextTimeInLine
        ? DateFormat('E MM/dd/yyyy \n\'at\' hh:mm a')
        : DateFormat('E MM/dd/yyyy, \'at\' hh:mm a');

    // Format the date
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

  static String convertToIsoDateTime(String date, String time) {
    try {
      // Parse the date (format: yyyy-MM-dd)
      var inputFormat = DateFormat('yyyy-MM-dd');
      var inputDate = inputFormat.parse(date);

      // Parse the time (format: hh:mm a)
      var timeFormat = DateFormat('hh:mm a');
      var parsedTime = timeFormat.parse(time);

      // Combine date and time
      var dateTime = DateTime(
        inputDate.year,
        inputDate.month,
        inputDate.day,
        parsedTime.hour,
        parsedTime.minute,
        parsedTime.second,
      );

      // Convert to UTC and ISO format
      return dateTime.toUtc().toIso8601String();
    } catch (e) {
      log("Error converting to ISO format: $e");
      return DateTime.now().toUtc().toIso8601String();
    }
  }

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
      log('Error parsing date: $e');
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
      log('Error parsing date: $e');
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

    // Return empty if no digits found
    if (digitsOnly.isEmpty) {
      return '';
    }

    // Format the number as XXX-XXX-XXXX
    String formattedNumber;
    if (digitsOnly.length <= 3) {
      formattedNumber = digitsOnly;
    } else if (digitsOnly.length <= 6) {
      formattedNumber =
          '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}';
    } else {
      formattedNumber =
          '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';
    }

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
    num mod = Math.pow(10.0, places);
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
    if (venueAddressLine2 != null &&
        venueAddressLine2.isNotEmpty &&
        venueAddressLine2 != "line2") {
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
    return SizedBox(
        height: Get.height / 2,
        child: const Center(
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
    final data = MediaQueryData.fromView(WidgetsBinding.instance.window);

    return data.size.shortestSide >= 600;
  }

  static void showSmsConsentDialog() {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black.withOpacity(0.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "SMS Consent Terms – ShowPhaze",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("WHY WE SEND SMS:"),
                  Text(
                    "YOU WILL RECEIVE SMS UPDATES RELATED TO YOUR ACCOUNT, EVENT SCHEDULE, AND IMPORTANT SERVICE NOTIFICATIONS. THESE MAY INCLUDE BOOKING CONFIRMATIONS, SCHEDULE CHANGES, LOGIN CREDENTIALS, SUPPORT MESSAGES, OR TIME-SENSITIVE ALERTS."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("MESSAGE FREQUENCY:"),
                  Text(
                    "MESSAGE FREQUENCY MAY VARY DEPENDING ON YOUR USE OF THE SHOWPHAZE PLATFORM."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("CONSENT AND CHARGES:"),
                  Text(
                    "BY OPTING IN, YOU CONFIRM THAT YOU ARE THE OWNER OF THE PROVIDED PHONE NUMBER AND AGREE TO RECEIVE TEXT MESSAGES FROM SHOWPHAZE. STANDARD MESSAGE AND DATA RATES MAY APPLY AS PER YOUR CARRIER PLAN."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("OPTING OUT:"),
                  Text(
                    "REPLY STOP TO UNSUBSCRIBE FROM SMS UPDATES AT ANY TIME. YOU WILL RECEIVE NO FURTHER MESSAGES UNLESS YOU RE-SUBSCRIBE."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("GETTING HELP:"),
                  Text(
                    "REPLY HELP TO GET SUPPORT INFO VIA SMS, OR CONTACT US AT [SUPPORT EMAIL/PHONE]."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSectionTitle("RE-SUBSCRIBING:"),
                  Text(
                    "TO RE-ENABLE SMS AFTER OPTING OUT, REPLY START TO A PREVIOUS MESSAGE OR CONTACT SUPPORT."
                        .capitalizeFirst
                        .toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.withOpacity(0.3),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 1.5.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        "Close",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper method to style section titles
  static Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: pinkColor,
        fontSize: 12.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  static showCustomDatePicker({
    required BuildContext context,
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required Function(DateTime) onDateSelected,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      // builder: (context, child) {
      //   return Theme(
      //     data: ThemeData(
      //       primaryColor: appColor,
      //       dialogBackgroundColor: Colors.white,
      //       colorScheme: ColorScheme.fromSwatch()
      //           .copyWith(secondary: appColor, primary: appColor),
      //       textTheme: const TextTheme(
      //         labelLarge: TextStyle(color: Colors.white),
      //       ),
      //     ),
      //     child: child!,
      //   );
      // },
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }
}
