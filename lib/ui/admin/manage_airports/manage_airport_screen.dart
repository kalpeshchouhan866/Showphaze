import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import 'controller/airport_controller.dart';
import 'widgets/aiport_search_inputobx.dart';

class AdminAirportManagementScreen extends StatefulWidget {
  const AdminAirportManagementScreen({super.key});

  @override
  State<AdminAirportManagementScreen> createState() =>
      _AdminAirportManagementScreenState();
}

class _AdminAirportManagementScreenState
    extends State<AdminAirportManagementScreen> {
  final airportController = Get.put(AdminAirportController());

  final TextEditingController nameController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  String lat = '';
  String lng = '';
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      airportController.page(1);
      airportController.hitGetAllAirportsApi();
      airportController.loadAirports();
    });
    super.initState();
  }

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(height: 1.h),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Manage Airports",
                        textColor: whiteColor,
                        textSize: 18,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: searchController,
                            hintText: "Search airports...",
                            prefixIcon: "assets/images/ic_search.png",
                            iscrossbtn: true,
                            onSumbit: (value) {
                              if ((value ?? "").isNotEmpty) {
                                airportController.getAllAirportsListSearchEnable
                                    .value = true;

                                airportController.page.value = 1;
                                airportController.hitGetAllAirportsApi(
                                  search: value ?? "",
                                );
                              } else {
                                airportController.getAllAirportsListSearchEnable
                                    .value = false;
                                airportController.hitGetAllAirportsApi();
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                airportController.getAllAirportsListSearchEnable
                                    .value = false;
                                airportController.hitGetAllAirportsApi();
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: 2.w),
                        InkWell(
                          onTap: () => showAirportDialog(isFromEdit: false),
                          child: Container(
                            height: 48, // Fixed height in logical pixels
                            width: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: whiteColor),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Expanded(child: _airportList())
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _airportList() {
    return Obx(
      () {
        RxList<Airport> common;
        if (airportController.getAllAirportsListSearchEnable.value == true) {
          common = airportController.getAllairportsSearchList;
        } else {
          common = airportController.airports;
        }
        return RefreshIndicator(
          backgroundColor: whiteColor,
          color: pinkColor,
          onRefresh: () async {
            airportController.page.value = 1;
            airportController.hitGetAllAirportsApi();
          },
          child: ListView.builder(
            itemCount: common.length,
            controller: airportController.airportScroll,
            itemBuilder: (context, index) {
              final airport = common[index];
              return Container(
                margin: EdgeInsets.only(bottom: 1.h),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  title: CustomText(
                    text: airport.airportName ?? "",
                    textColor: whiteColor,
                    fontWeight: FontWeight.bold,
                    textSize: 14,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "${airport.city}, ${airport.state}",
                        textColor: whiteColor.withOpacity(0.8),
                        textSize: 10,
                      ),
                      CustomText(
                        text: "Code: ${airport.airportCode ?? ""} ",
                        textColor: whiteColor.withOpacity(0.8),
                        textSize: 10,
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: airport.status ?? false,
                        onChanged: (value) => airportController
                            .hitToggleAirportStatus(airport.id ?? ""),
                        activeColor: pinkColor,
                        inactiveTrackColor: Colors.grey,
                      ),
                      SizedBox(
                        width: 0.8.w,
                      ),
                      ThreeDotsButton(
                        onTapDown: (details) =>
                            _showAirportOptions(details, airport),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void showAirportDialog({required bool isFromEdit, Airport? airport}) {
    if (isFromEdit && airport != null) {
      nameController.text = airport.airportName ?? "";
      codeController.text = airport.airportCode ?? "";
      cityController.text = airport.city ?? "";
      stateController.text = airport.state ?? "";
      locationController.text = airport.airportLocation?.location ?? "";
      lat = airport.airportLocation!.coordinates!.latitude.toString();
      lng = airport.airportLocation!.coordinates!.longitude.toString();
    }
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        shape: const RoundedRectangleBorder(side: BorderSide(color: pinkColor)),
        backgroundColor: Colors.black,
        title: Center(
          child: CustomText(
            text: isFromEdit ? "Edit Airport" : "Add Airport",
            textColor: whiteColor,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AirportSearchInput(
                airportName: nameController.text,
                allAirports: airportController.allAirports,
                googleApiKey: 'AIzaSyAPQhuPckap8IecTrmVKovVLvOU_KIEU2I',
                onAirportSelected: (data) {
                  nameController.text = data['airportName']!;
                  codeController.text = data['airportCode']!;
                  cityController.text = data['city']!;
                  stateController.text = data['state']!;
                  locationController.text = data['location']!;
                  lat = data['latitude']!;
                  lng = data['longitude']!;
                },
              ),
              SizedBox(height: 1.5.h),
              CustomTextField(
                controller: codeController,
                heading: "Airport Code",
                hintText: "Enter IATA code",
                maxLength: 3,
              ),
              SizedBox(height: 1.5.h),
              CustomTextField(
                controller: locationController,
                heading: "Location",
                hintText: "Enter location coordinates",
              ),
              SizedBox(height: 1.5.h),
              CustomTextField(
                controller: cityController,
                heading: "City",
                hintText: "Enter city name",
              ),
              SizedBox(height: 1.5.h),
              CustomTextField(
                controller: stateController,
                heading: "State",
                hintText: "Enter state name",
              ),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Expanded(
                    child: CustomStrokeBtn(
                      onTap: () {
                        if (isFromEdit && airport != null) {
                          nameController.clear();
                          codeController.clear();
                          cityController.clear();
                          stateController.clear();
                          locationController.clear();
                          lat = "";
                          lng = "";
                        } else {
                          nameController.clear();
                          codeController.clear();
                          cityController.clear();
                          stateController.clear();
                          locationController.clear();
                          lat = "";
                          lng = "";
                        }
                        Get.back();
                      },
                      title: "Cancel",
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        if (_validateForm()) {
                          Get.back();
                          final airportData = {
                            'airportName': nameController.text,
                            'airportCode': codeController.text,
                            'location': locationController.text,
                            'city': cityController.text,
                            'state': stateController.text,
                            'latitude': lat,
                            'longitude': lng
                          };

                          if (isFromEdit) {
                            airportController.hitUpdateAirport(
                                airport!.id!, airportData);
                          } else {
                            airportController
                                .hitAddAirport(airportData)
                                .then((value) {
                              nameController.clear();
                              codeController.clear();
                              cityController.clear();
                              stateController.clear();
                              locationController.clear();
                              lat = "";
                              lng = "";
                            });
                          }
                        }
                      },
                      color: pinkColor,
                      title: "Save",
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

  bool _validateForm() {
    if (nameController.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter airport name");
      return false;
    }
    // if (codeController.text.isEmpty || codeController.text.length != 3) {
    //   CustomWidgets.errorSnackBar(
    //       content: "Please enter valid 3-letter IATA code");
    //   return false;
    // }
    if (cityController.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter city name");
      return false;
    }
    if (stateController.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter state name");
      return false;
    }
    return true;
  }

  void _showAirportOptions(TapDownDetails details, Airport airport) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        details.globalPosition.dx,
        details.globalPosition.dy,
        details.globalPosition.dx,
        details.globalPosition.dy,
      ),
      items: [
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.edit, color: pinkColor),
            title: const CustomText(
              text: "Edit",
              textColor: pinkColor,
              textSize: 12,
            ),
            onTap: () {
              Get.back();
              showAirportDialog(isFromEdit: true, airport: airport);
            },
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.delete, color: pinkColor),
            title: const CustomText(
                text: "Delete", textColor: pinkColor, textSize: 12),
            onTap: () {
              Get.back();
              CustomAlertDialog.showAlertDialog(
                  title: "Delete Airport",
                  subTitle:
                      "Are you sure you want to delete ${airport.airportName}?",
                  onTap: () {
                    Get.back();

                    airportController.hitDeleteAirport(airport.id ?? "");
                  });
            },
          ),
        ),
      ],
    );
  }
}
