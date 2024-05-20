import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ContentDetailScreen extends StatefulWidget {
  const ContentDetailScreen({super.key});

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                    horizontal: 15, vertical: 15),
                margin: EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    border: Border.all(
                        color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  children: [
                    CustomText(
                      text: "Kentucky Derby",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                    CustomText(
                      text: "Client: Inspire",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                    CustomText(
                      text: "Crew Lead : AK Lamoza - 504.717.8252",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomText(
                text: 'Power Point Presentations',
                textAlign: TextAlign.start,
                textColor: greenColor,
                fontWeight: FontWeight.w600,
                textSize: 17,
              ),
              SizedBox(
                height: 2.h,
              ),
          Expanded(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: 4,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: (){
                      Get.toNamed(Routes.contentDetailScreen);
                    },
                    child: Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 8, vertical:8),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          color: index.isEven
                              ? whiteColor.withAlpha(30)
                              : Colors.transparent,
                          border: Border.all(
                              color: whiteColor.withAlpha(30), width: 1.5),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Image(
                            image: AssetImage("assets/images/ic_powerpoint.png"),
                            height: 4.h,
                          ),
                          SizedBox(
                            width: 4.w,
                          ),
                          Expanded(
                              child: CustomText(
                                text: 'File Name',
                                textAlign: TextAlign.start,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w500,
                                textSize: 10,
                              )),
                          Expanded(
                              child: CustomText(
                                text: 'Added: 12 May, 2024',
                                textAlign: TextAlign.end,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w500,
                                textSize: 10,
                              )),
                        ],
                      ),
                    ),
                  );
                }
          ),
          ),
              CustomButton(
                  onTap: (){
                  },
                  color: greenColor,
                  title: 'Upload Presentation'
              ),
              SizedBox(
                height: 2.h,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


