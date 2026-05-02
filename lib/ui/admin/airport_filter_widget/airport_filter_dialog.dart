import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class AirportFilterDialog extends StatefulWidget {
  final VoidCallback? onTap;
  const AirportFilterDialog({super.key, this.onTap});

  @override
  State<AirportFilterDialog> createState() => _AirportFilterDialogState();
}

class _AirportFilterDialogState extends State<AirportFilterDialog> {
  final airportFilterController = Get.put(AirportFilterController());

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pinkColor, width: 1)),
      padding: const EdgeInsets.all(15),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 1.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Center(
                  child: CustomText(
                    text: "Search Airport",
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    airportFilterController.preferredSelectedAirport.clear();
                    airportFilterController.otherSelectedAirport.clear();
                    airportFilterController.airportRadius.value = 50;
                    airportFilterController.isSameAirport.value = false;
                  },
                  child: const CustomText(
                      text: "Clear All",
                      textColor: whiteColor,
                      textSize: 12,
                      fontWeight: FontWeight.w300),
                )
              ],
            ),
            SizedBox(
              height: 2.h,
            ),
            CustomAirportSelectDropdown(
                isFromPreferredAirport: true,
                selectedValue: "Search Airport",
                onChanged: (e) {},
                heading: "Preferred Local Airport"),
            SizedBox(
              height: 1.h,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: airportFilterController.preferredSelectedAirport
                  .map(
                    (e) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: pinkColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: whiteColor)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: CustomText(
                                overflow: TextOverflow.ellipsis,
                                text:
                                    "${e.airportName} (${e.airportCode ?? ""})",
                                textColor: whiteColor,
                                textSize: 9),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          InkWell(
                            onTap: () {
                              airportFilterController.preferredSelectedAirport
                                  .remove(e);
                            },
                            child: const Icon(
                              Icons.close,
                              color: whiteColor,
                              size: 20,
                            ),
                          )
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(
              height: 2.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    airportFilterController.isSameAirport.value =
                        !airportFilterController.isSameAirport.value;
                  },
                  child: airportFilterController.isSameAirport.value
                      ? Image(
                          image: const AssetImage(
                              "assets/images/ic_pink_check_box.png"),
                          height: 2.5.h,
                        )
                      : Container(
                          height: 2.5.h,
                          width: 2.5.h,
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(4)),
                        ),
                ),
                SizedBox(
                  width: 2.w,
                ),
                const Expanded(
                  child: CustomText(
                    text: "Add Same In Additional Airports",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 2.h,
            ),
            if (!airportFilterController.isSameAirport.value)
              CustomAirportSelectDropdown(
                  isFromPreferredAirport: false,
                  selectedValue: "Search Airport",
                  onChanged: (e) {},
                  heading: "Other Additional Airport"),
            if (!airportFilterController.isSameAirport.value)
              SizedBox(
                height: 1.h,
              ),
            if (!airportFilterController.isSameAirport.value)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: airportFilterController.otherSelectedAirport
                    .map(
                      (e) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: whiteColor)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: CustomText(
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text:
                                      "${e.airportName} (${e.airportCode ?? ""})",
                                  textColor: whiteColor,
                                  textSize: 9),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            InkWell(
                              onTap: () {
                                airportFilterController.otherSelectedAirport
                                    .remove(e);
                              },
                              child: const Icon(
                                Icons.close,
                                color: whiteColor,
                                size: 20,
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            SizedBox(
              height: 2.h,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomText(
                    text: "Radius", textColor: whiteColor, textSize: 12),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: airportFilterController.airportRadius.value
                            .toDouble(),
                        max: 70,
                        divisions: 70,
                        label: airportFilterController.airportRadius
                            .round()
                            .toString(),
                        activeColor: pinkColor,
                        inactiveColor: whiteColor,
                        onChanged: (double value) {
                          airportFilterController.airportRadius.value =
                              value.round();
                        },
                      ),
                    ),
                    CustomText(
                        text:
                            "${airportFilterController.airportRadius.round()} km",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300),
                  ],
                ),
              ],
            ),
            CustomButton(
              onTap: widget.onTap ??
                  () async {
                    Get.back();
                  },
              color: pinkColor,
              title: "Done",
            )
          ],
        );
      }),
    );
  }
}

void showAirportFilterDialog(BuildContext context, {VoidCallback? onTap}) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: Wrap(
          children: [
            AirportFilterDialog(
              onTap: onTap,
            ),
          ],
        ),
      );
    },
  );
}

class CustomAirportSelectDropdown extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final ValueChanged<Map<String, String?>> onChanged;
  final bool? isMenuOption;
  final bool isFromPreferredAirport;
  final GestureTapDownCallback? onMenuClick;

  const CustomAirportSelectDropdown({
    super.key,
    required this.selectedValue,
    required this.onChanged,
    required this.heading,
    this.isMenuOption,
    this.onMenuClick,
    required this.isFromPreferredAirport,
  });

  @override
  _CustomAirportSelectDropdownState createState() =>
      _CustomAirportSelectDropdownState();
}

class _CustomAirportSelectDropdownState
    extends State<CustomAirportSelectDropdown> {
  final airportFilterController = Get.put(AirportFilterController());
  String searchQuery = "";
  bool isDropdownOpen = false;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
    // Fetch airports when initializing
    // airportFilterController.hitGetAllAirportsApi();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Get filtered airport list based on search query
      final filteredAirports =
          airportFilterController.getAllairportsSearchList.where((airport) {
        return airport.airportName
                ?.toLowerCase()
                .contains(searchQuery.toLowerCase()) ??
            false;
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: (widget.heading ?? "").isNotEmpty,
                child: CustomText(
                  text: widget.heading ?? "",
                  textSize: 12,
                  textColor: whiteColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: whiteColor, width: 0.8),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: whiteColor,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.selectedValue ?? "Select Airport",
                            hintStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                          ),
                          onTap: () {
                            setState(() {
                              isDropdownOpen = !isDropdownOpen;
                            });
                          },
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            isDropdownOpen = !isDropdownOpen;
                          });
                        },
                        child: const Icon(Icons.keyboard_arrow_down,
                            color: whiteColor),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.isMenuOption == true) const SizedBox(width: 10),
              if (widget.isMenuOption == true)
                InkWell(
                  onTapDown: widget.onMenuClick,
                  child: const Icon(
                    Icons.more_vert_rounded,
                    color: whiteColor,
                    size: 26,
                  ),
                ),
            ],
          ),
          if (isDropdownOpen) ...[
            filteredAirports.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      "No airports found",
                      style: TextStyle(color: whiteColor, fontSize: 14),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(
                      minHeight: 80,
                      minWidth: double.infinity,
                      maxHeight: 250,
                    ),
                    child: ListView.separated(
                      itemCount: filteredAirports.length,
                      shrinkWrap: true,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final airport = filteredAirports[index];
                        return Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: pinkColor)),
                          child: ListTile(
                            title: CustomText(
                              text:
                                  "${airport.airportName ?? "Unnamed Airport"} (${airport.airportCode ?? ""})",
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                            onTap: () {
                              if (widget.isFromPreferredAirport) {
                                if (!airportFilterController
                                    .preferredSelectedAirport
                                    .any((a) => a.id == airport.id)) {
                                  airportFilterController
                                      .preferredSelectedAirport
                                      .add(airport);
                                }
                              } else {
                                if (!airportFilterController
                                    .otherSelectedAirport
                                    .any((a) => a.id == airport.id)) {
                                  airportFilterController.otherSelectedAirport
                                      .add(airport);
                                }
                              }

                              setState(() {
                                isDropdownOpen = false;
                                searchController.clear();
                                searchQuery = "";
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ],
      );
    });
  }
}
