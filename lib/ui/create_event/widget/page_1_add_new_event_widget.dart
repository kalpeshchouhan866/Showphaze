import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class Page1AddNewEventWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController lastNameController;
  final TextEditingController numberController;
  final TextEditingController emailController;
  final TextEditingController companyController;
  final Function hitAddContactInfoApi;
  const Page1AddNewEventWidget({super.key, required this.nameController, required this.lastNameController, required this.numberController, required this.emailController, required this.companyController, required this.hitAddContactInfoApi});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                SizedBox(
                  height: 1.h,
                ),
                const CustomText(
                  text: "Contact Information",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: nameController,
                  heading: "First Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  heading: "Last Name  ",
                  controller: lastNameController,
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: numberController,
                  heading: "Phone Number",
                  hintText: "(XXX) XXX XXXX",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLength: 12,
                  maxLines: 1,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  hintText: "abc@xyz.com",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: companyController,
                  heading: "Company Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 5.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              children: [const SizedBox.shrink(),
                SizedBox(
                  width: 0.w
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      hitAddContactInfoApi();
                    },
                    child: SizedBox(
                        height: 5.5.h,
                        child: Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: const Center(
                            child: CustomText(
                              text: "Next",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
        ],
      ),
    );
  }
}

// page1() {
//   return SingleChildScrollView(
//     child: Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             children: [
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomText(
//                 text: "Contact Information",
//                 fontWeight: FontWeight.w400,
//                 textAlign: TextAlign.center,
//                 textColor: whiteColor,
//                 textSize: 12,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: nameController,
//                 heading: "First Name",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 heading: "Last Name  ",
//                 controller: lastNameController,
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: numberController,
//                 heading: "Phone Number",
//                 hintText: "(XXX) XXX XXXX",
//                 textInputType: TextInputType.number,
//                 textInputAction: TextInputAction.next,
//                 maxLength: 12,
//                 maxLines: 1,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   PhoneNumberFormatter(),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: emailController,
//                 heading: "Email",
//                 hintText: "abc@xyz.com",
//                 textInputType: TextInputType.emailAddress,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: companyController,
//                 heading: "Company Name",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.done,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 5.h,
//         ),
//         Padding(
//           padding: isCreatingEvent
//               ? const EdgeInsets.symmetric(horizontal: 0)
//               : const EdgeInsets.symmetric(horizontal: 20),
//           child: Row(
//             children: [
//               isCreatingEvent
//                   ? const SizedBox.shrink()
//                   : Expanded(
//                 child: CustomButton(
//                   onTap: () {
//                     Get.back();
//                   },
//                   color: whiteColor,
//                   title: 'Back',
//                   textColor: pinkColor,
//                 ),
//               ),
//               SizedBox(
//                 width: isCreatingEvent ? 0.w : 4.w,
//               ),
//               Expanded(
//                 child: InkWell(
//                   onTap: () {
//                     hitAddContactInfoApi();
//                   },
//                   child: SizedBox(
//                       height: 5.5.h,
//                       child: Container(
//                         decoration: const BoxDecoration(
//                           image: DecorationImage(
//                             image: AssetImage(
//                                 "assets/images/ic_gredient_btn.png"),
//                             fit: BoxFit.fill,
//                           ),
//                         ),
//                         child: Center(
//                           child: CustomText(
//                             text: "Next",
//                             textColor: whiteColor,
//                             textSize: 12,
//                             fontWeight: FontWeight.w400,
//                             textAlign: TextAlign.center,
//                           ),
//                         ),
//                       )),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 1.h,
//         ),
//       ],
//     ),
//   );
// }