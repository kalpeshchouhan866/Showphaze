import 'package:flutter/material.dart';
import 'package:get/get.dart';

const forestGreenColor = Color.fromRGBO(18, 44, 52, 100);
const steelblueColor = Color.fromRGBO(66, 80, 103, 100);
const darkGreyColor = Color.fromRGBO(52, 53, 57, 100);
const whiteColor = Color(0xffffffff);
const lightWhiteColor = Color.fromARGB(133, 245, 245, 245);
const blackColor = Color(0xff000000);
const lightPurple = Color(0xffCBC3E3);
const shadowColor = Color(0xffD9D9D9);
const purple = Color(0xff4B40D1);
const blackShadow = Color.fromRGBO(74, 75, 77, 10);

const appBlueColor = Color(0xff454a73);
const appColor = Color(0xff000000);
const lightBlue = Color(0xffCFEDFF);
const lightTextColor = Color(0xff5E5E5E);

const bgColor = Color(0xffF8F8FF);

const redColor = Color(0xffAA1724);
const pinkColor = Color(0xffD175B6);
const nameColor = Color(0xff00BFCD);
const greenColor = Color(0xff00EEC5);

MaterialColor materialColor = MaterialColor(darkGreyColor.value, const {
  50: darkGreyColor,
  100: darkGreyColor,
  200: darkGreyColor,
  300: darkGreyColor,
  400: darkGreyColor,
  500: darkGreyColor,
  600: darkGreyColor,
  700: darkGreyColor,
  800: darkGreyColor,
  900: darkGreyColor
});

bool isTab() {
  return MediaQuery.of(Get.context!).size.width > 600;
}
