import 'package:flutter/material.dart';
import 'package:get/get.dart';

const forestGreenColor = Color.fromRGBO(18, 44, 52, 100);
const steelblueColor = Color.fromRGBO(66, 80, 103, 100);
const darkGreyColor = Color.fromRGBO(52, 53, 57, 100);
const rowColor1 = Color.fromRGBO(26, 26, 26, 1);
const rowColor2 = Color.fromRGBO(42, 42, 42, 1);
const whiteColor = Color(0xffffffff);
const greyColor = Color(0xFFE0E0E0);
const deepkyBlueColor = Color(0xFF00BFFF);
const flaggedColor = Color(0xfffd355a);
const restrictedColor = Color(0xffff8400);
const lightWhiteColor = Color.fromARGB(133, 245, 245, 245);
const blackColor = Color(0xff000000);
const lightPurple = Color(0xffCBC3E3);
const shadowColor = Color(0xffD9D9D9);
const purple = Color(0xff4B40D1);
const blackShadow = Color.fromRGBO(74, 75, 77, 10);
const darkGreen = Color(0xff03493e);
const yelloShade = Color(0xffface70);
const highlightedColor = Color(0xff323033);

const outSourceContainerColor = Color(0xFF6C4F00);
const outSourceTextColor = Color(0xFFF6D538);

const thirdPartyContainerColor = Color(0xFF6C4F00);
const thirdPartyTextColor = Color(0xFFF6D538);

const appBlueColor = Color(0xff454a73);
const appColor = Color(0xff000000);
const lightBlue = Color(0xffCFEDFF);
const lightTextColor = Color(0xff5E5E5E);
const dimGray = Color(0xff646464);

const bgColor = Color(0xffF8F8FF);
const highlightRed = Color(0xD97F4C4C); // 85% opacity

const redColor = Color(0xffAA1724);
const orangeColor = Colors.orange;
const darkRedColor = Color(0xff7d0100);
const oliveGreenColor = Color(0xffbab00a);
const pinkColor = Color(0xffD175B6);
const nameColor = Color(0xff00BFCD);
const greenColor = Color(0xff00EEC5);
const complianceYellow = Color(0xffF6E600);
const darkBlueColor = Color(0xff2d1a4f);
const blueColor = Color(0xff8a9eed);
// const darkBlueColor = Colors.blue;

const softerYellow = Color.fromARGB(255, 243, 219, 98);
const darkGreenColor = Colors.green;

const mustardYellowColor = Color(0xff6a61aa);
// final mustardYellowColor = const Color.fromRGBO(205, 168, 12, 0.6);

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
