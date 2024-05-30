import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/opportunities_model.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_widgets.dart';
import '../controller/home_controller.dart';

class OpportunitiesDetailScreen extends StatefulWidget {
  const OpportunitiesDetailScreen({super.key});

  @override
  State<OpportunitiesDetailScreen> createState() =>
      _OpportunitiesDetailScreenState();
}

class _OpportunitiesDetailScreenState extends State<OpportunitiesDetailScreen> {
  OpportunitiesModel opportunitiesModel = OpportunitiesModel();

  HomeController homeController = Get.put(HomeController());

  @override
  void initState() {
    super.initState();
    opportunitiesModel = OpportunitiesModel.fromJson(Get.arguments ?? {});
  }

  late GoogleMapController mapController;

  final LatLng _currentPosition = const LatLng(37.7749, -122.4194);

  final Set<Marker> _markers = {};

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;

    // Add a marker at the initial position
    setState(() {
      _markers.add(
        Marker(
          markerId: const MarkerId('initial_marker'),
          position: _currentPosition,
          infoWindow: const InfoWindow(
            title: 'San Francisco',
            snippet: 'An interesting city',
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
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
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Image(
                        image: const AssetImage("assets/images/ic_back.png"),
                        height: 4.h,
                      ),
                    ),
                    Expanded(
                        child: Align(
                      alignment: Alignment.centerRight,
                      child: Image(
                        image: const AssetImage(
                            "assets/images/ic_splash_logo.png"),
                        height: 5.h,
                      ),
                    ))
                  ],
                ),
                SizedBox(
                  height: 2.h,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        (opportunitiesModel.response?.applied ?? false)
                            ? SizedBox(
                                height: 7.h,
                                child: CustomButton(
                                  onTap: () {},
                                  color: const Color(0xff00BFCD).withAlpha(80),
                                  title: 'APPLIED',
                                  textSize: 16,
                                ),
                              )
                            : (opportunitiesModel.response?.declined ?? false)
                                ? SizedBox(
                                    height: 7.h,
                                    child: CustomButton(
                                      onTap: () {},
                                      color: redColor.withAlpha(80),
                                      title: 'REJECTED',
                                      textSize: 16,
                                    ),
                                  )
                                : Container(),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 15),
                          margin: const EdgeInsets.only(bottom: 10),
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
                          height: 2.h,
                        ),
                        Container(
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(6)),
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Position: ",
                                          textColor: greenColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text:opportunitiesModel.positionName?? "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Date Start: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text: opportunitiesModel.startDate !=
                                                  null
                                              ? CustomWidgets
                                                  .formattedStringDate(
                                                      opportunitiesModel
                                                              .startDate ??
                                                          "")
                                              : "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Divider(
                                color: pinkColor,
                                height: 3.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Time In: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text: opportunitiesModel.timeIn !=
                                                  null
                                              ? CustomWidgets
                                                  .formattedStringDateTimeWithFormatIOS(
                                                      opportunitiesModel
                                                              .timeIn ??
                                                          "",
                                                      "hh:mm a")
                                              : "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Time End: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text: opportunitiesModel.timeEnd !=
                                                  null
                                              ? CustomWidgets
                                                  .formattedStringDateTimeWithFormatIOS(
                                                      opportunitiesModel
                                                              .timeEnd ??
                                                          "",
                                                      "hh:mm a")
                                              : "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Divider(
                                color: pinkColor,
                                height: 3.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Complexity: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text: opportunitiesModel.complexity ??
                                              "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomText(
                                          text: "Attire: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        CustomText(
                                          text: opportunitiesModel.attire ?? "",
                                          textColor: whiteColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Divider(
                                color: pinkColor,
                                height: 3.h,
                              ),
                              Row(
                                children: [
                                  CustomText(
                                    text: "Info: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  CustomText(
                                    text: opportunitiesModel.info ?? "",
                                    textColor: whiteColor,
                                    textSize: 11,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ],
                              ),
                              Divider(
                                color: pinkColor,
                                height: 3.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "Comments: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: opportunitiesModel.comments ?? "",
                                      textColor: whiteColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: pinkColor.withAlpha(100),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            children: [
                              CustomText(
                                text: 'Churchill Downs',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 11,
                              ),
                              CustomText(
                                text: '700 Central Ave, Louisvilla, KY 40208',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  height: 16.h,
                                  child: GoogleMap(
                                    zoomControlsEnabled: false,
                                    scrollGesturesEnabled: false,
                                    markers: _markers,
                                    onMapCreated: _onMapCreated,
                                    initialCameraPosition: CameraPosition(
                                      target: _currentPosition,
                                      zoom: 16.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        (opportunitiesModel.response?.applied ?? false) ||
                                (opportunitiesModel.response?.declined ?? false)
                            ? Container()
                            : Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: whiteColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Column(
                                  children: [
                                    CustomText(
                                      text: 'Accept Opportunity',
                                      textColor: pinkColor,
                                    ),
                                    SizedBox(
                                      height: 2.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                            child: SizedBox(
                                          height: 4.5.h,
                                          child: CustomButton(
                                            onTap: () {
                                              hitChangeStatusApi(true);
                                            },
                                            color: greenColor,
                                            title: 'ACCEPT',
                                          ),
                                        )),
                                        SizedBox(
                                          width: 2.w,
                                        ),
                                        Expanded(
                                            child: SizedBox(
                                          height: 4.5.h,
                                          child: CustomButton(
                                            onTap: () {
                                              hitChangeStatusApi(false);
                                            },
                                            color: pinkColor,
                                            title: 'DENY',
                                          ),
                                        ))
                                      ],
                                    )
                                  ],
                                ),
                              )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  hitChangeStatusApi(bool isApproved) async {
    var map = {
      "response": isApproved ? "applied" : "declined",
    };

    CustomWidgets.showLoader();

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .patch(
            "${ApiUrls.updateOpportunityResponse}/${opportunitiesModel.opportunityId ?? ""}",
            map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          if (isApproved) {
            opportunitiesModel.response?.applied = isApproved;
          } else {
            opportunitiesModel.response?.declined = isApproved;
          }
          setState(() {});
          homeController.hitGetOpportunitiesApi();
        }
      }
    });
  }
}
