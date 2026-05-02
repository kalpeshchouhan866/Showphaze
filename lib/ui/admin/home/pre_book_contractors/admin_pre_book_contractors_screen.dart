import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/pre_book_contractor_model.dart';
import 'package:showphaze/ui/admin/home/pre_book_contractors/controller/pre_book_contractors_controller.dart';
import 'package:showphaze/ui/admin/widget/add_event_icon.dart';
import 'package:showphaze/ui/admin/widget/multiple_contractor_select_dropdown.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';

import 'package:showphaze/widgets/custom_calendar_with_range.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminPreBookContractorsScreen extends StatefulWidget {
  const AdminPreBookContractorsScreen({super.key});

  @override
  State<AdminPreBookContractorsScreen> createState() =>
      _AdminPreBookContractorsScreenState();
}

class _AdminPreBookContractorsScreenState
    extends State<AdminPreBookContractorsScreen> {
  final preBookContractorsController = Get.put(PreBookContractorsController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      preBookContractorsController.hitAdminPreBookContractorsApi();
    });
    super.initState();
  }

  @override
  void dispose() {
    preBookContractorsController.preBookContractorsSearchEnable.value = false;
    preBookContractorsController.page.value = 1;
    super.dispose();
  }

  final commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Pre Book Contractors",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: TextEditingController(),
                      onSumbit: (value) {
                        if ((value ?? "").isNotEmpty) {
                          preBookContractorsController
                              .preBookContractorsSearchEnable.value = true;

                          preBookContractorsController.page.value = 1;
                          preBookContractorsController
                              .hitAdminPreBookContractorsApi(
                            search: value ?? "",
                          );
                        } else {
                          preBookContractorsController
                              .preBookContractorsSearchEnable.value = false;
                        }
                        return null;
                      },
                      onChanged: (value) {
                        if ((value ?? "").isNotEmpty) {
                        } else {
                          preBookContractorsController
                              .preBookContractorsSearchEnable.value = false;
                        }
                        return null;
                      },
                      maxLines: 1,
                      hintText: "Search here",
                      prefixIcon: "assets/images/ic_search.png",
                    ),
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  AddEventIcon(onTap: () => showAddPreBookContDialog()),
                ],
              ),
              SizedBox(
                height: 2.h,
              ),
              Expanded(
                child: Obx(() {
                  List<PreBookContractorModel> list = [];
                  list = preBookContractorsController
                          .preBookContractorsSearchEnable.value
                      ? preBookContractorsController
                          .preBookContractorsSearchList
                      : preBookContractorsController.preBookContractorsList;
                  return RefreshIndicator(
                    backgroundColor: pinkColor,
                    color: whiteColor,
                    onRefresh: () async {
                      preBookContractorsController.page.value = 1;
                      await preBookContractorsController
                          .hitAdminPreBookContractorsApi();
                    },
                    child: ListView.builder(
                        controller:
                            preBookContractorsController.scrollController,
                        itemCount: list.length + 1,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          if (index == list.length) {
                            return preBookContractorsController
                                    .isLoadingMore.value
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : const SizedBox.shrink();
                          }
                          PreBookContractorModel data = list[index];

                          return InkWell(
                            onTap: () {
                              showPreBookContractorDetailDialog(data);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  border: Border.all(
                                      color: whiteColor.withAlpha(30),
                                      width: 1.5),
                                  borderRadius: BorderRadius.circular(5)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                          flex: 40,
                                          child: CustomText(
                                            // start date - end date
                                            text:
                                                "Booked Date: ${formatBookingDates(data.bookings)}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                            // maxlines: 2,
                                          )),
                                      Expanded(
                                          flex: 38,
                                          child: CustomText(
                                            text:
                                                "${data.bookings?.first.contractorDetails?.firstName ?? ""} ${data.bookings?.first.contractorDetails?.lastName ?? ""}",
                                            // text: data.eventName ?? "N/A",
                                            textAlign: TextAlign.center,
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                          )),
                                      Expanded(
                                        flex: 38,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            CustomText(
                                              text:
                                                  "PreBooked on: \n${CustomWidgets.formattedStringDates(data.bookings?.first.createdAt ?? '')}",
                                              textAlign: TextAlign.end,
                                              // maxlines: 1,
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 9,
                                            ),
                                            SizedBox(
                                              height: .5.h,
                                            ),
                                            CustomText(
                                              text:
                                                  "PreBooked By ${data.bookings?.first.bookedByDetails?.fullName}",
                                              textAlign: TextAlign.end,
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 9,
                                              maxlines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  CustomText(
                                    text:
                                        "Comment: ${data.bookings?.first.comment} ",
                                    // textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    maxlines: 2,
                                    textSize: 10,
                                  )
                                ],
                              ),
                            ),
                          );
                        }),
                  );
                }),
              )
            ],
          ),
        ),
      ),
    );
  }

  void showPreBookContractorDetailDialog(PreBookContractorModel model) {
    preBookContractorsController.selectedDates.clear();

    preBookContractorsController.selectedDates.addAll(model.bookings!.map((e) {
      return DateTime.parse(e.date!);
    }));
    showDialog(
        context: Get.context!,
        builder: (_) => Dialog(
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.black,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pinkColor, width: 1)),
                padding: const EdgeInsets.all(15),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: CustomText(
                          text: "Pre Booking Details",
                          textSize: 12,
                          textColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      CustomCalendarWithRange(
                        isEnabled: false,
                        initialDate: DateTime.now(),
                        startDate: DateTime.now(),
                        endDate: DateTime(2030),
                        onDatesSelected: (dates) =>
                            log(dates.length.toString()),
                        externalRangeStart: preBookContractorsController
                            .selectedStartDate.value,
                        externalRangeEnd:
                            preBookContractorsController.selectedEndDate.value,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      const CustomText(
                        text: "Contractors",
                        textSize: 10,
                        textColor: whiteColor,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final data = model.bookings?[index];
                            return Container(
                              decoration: BoxDecoration(
                                  color: blackColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border:
                                      Border.all(color: pinkColor, width: 1)),
                              child: ListTile(
                                title: Row(
                                  children: [
                                    const CustomText(
                                      text: "Name:",
                                      textColor: greenColor,
                                      textSize: 10,
                                    ),
                                    CustomText(
                                      text:
                                          "${data?.contractorDetails?.firstName ?? ""} ${data?.contractorDetails?.lastName ?? ""}",
                                      textColor: whiteColor,
                                      textSize: 10,
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const CustomText(
                                          text: "Phone:",
                                          textColor: greenColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              data?.contractorDetails?.mobile ??
                                                  "",
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        const CustomText(
                                          text: "Email:",
                                          textColor: greenColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              data?.contractorDetails?.email ??
                                                  "",
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (_, index) {
                            return SizedBox(
                              height: 1.h,
                            );
                          },
                          itemCount: model.bookings?.length ?? 0)
                    ],
                  ),
                ),
              ),
            )).then((_) {
      preBookContractorsController.selectedDates.clear();
    });
  }

  void showAddPreBookContDialog() {
    preBookContractorsController.selectedContractors.clear();
    preBookContractorsController.selectedDates.clear();
    preBookContractorsController.externalRangeDates.clear();
    preBookContractorsController.startDateController.clear();
    preBookContractorsController.endDateController.clear();
    preBookContractorsController.selectedStartDate.value = null;
    preBookContractorsController.selectedEndDate.value = null;
    preBookContractorsController.isRangeCheckBox.value = false;

    commentController.clear();
    showDialog(
        context: Get.context!,
        builder: (_) => StatefulBuilder(builder: (context, setState) {
              return Dialog(
                // contentPadding: EdgeInsets.zero,
                insetPadding: EdgeInsets.zero,
                backgroundColor: Colors.black,
                child: Obx(() {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: pinkColor, width: 1)),
                    padding: const EdgeInsets.all(15),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const CustomText(
                            text: "Pre book contractors",
                            textSize: 12,
                            textColor: whiteColor,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          MultipleContractorSelectDropdown(
                            selectedContractors: preBookContractorsController
                                .selectedContractors,
                            onChanged: (newList) {
                              setState(
                                () {
                                  preBookContractorsController
                                      .selectedContractors
                                    ..clear()
                                    ..addAll(newList);
                                },
                              );
                            },
                            heading: "Select Contractors",
                            isContractor: true,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          CustomCalendarWithRange(
                            initialDate: DateTime.now(),
                            startDate: DateTime.now(),
                            endDate: DateTime(2030),
                            onDatesSelected: (dates) =>
                                log(dates.length.toString()),
                            externalRangeStart: preBookContractorsController
                                .selectedStartDate.value,
                            externalRangeEnd: preBookContractorsController
                                .selectedEndDate.value,
                          ),
                          Row(
                            children: [
                              Checkbox(
                                visualDensity: VisualDensity.compact,
                                checkColor: blackColor,
                                side: const BorderSide(color: whiteColor),
                                value: preBookContractorsController
                                    .isRangeCheckBox.value,
                                onChanged: (value) {
                                  preBookContractorsController
                                      .isRangeCheckBox.value = value!;
                                  if (!value) {
                                    preBookContractorsController
                                        .selectedStartDate.value = null;
                                    preBookContractorsController
                                        .selectedEndDate.value = null;
                                    preBookContractorsController.selectedDates
                                        .clear();
                                    preBookContractorsController
                                        .selectedContractors
                                        .clear();
                                    preBookContractorsController
                                        .externalRangeDates
                                        .clear();
                                    preBookContractorsController
                                        .startDateController
                                        .clear();
                                    preBookContractorsController
                                        .endDateController
                                        .clear();
                                  }
                                },
                                activeColor: whiteColor,
                              ),
                              SizedBox(
                                width: 0.01.w,
                              ),
                              const Expanded(
                                child: CustomText(
                                  text: "Select date range",
                                  textColor: whiteColor,
                                  textSize: 11,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          if (preBookContractorsController
                              .isRangeCheckBox.value)
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _selectStartDate(context),
                                    child: CustomTextField(
                                      heading: "Start Date  ",
                                      controller: preBookContractorsController
                                          .startDateController,
                                      hintText: "Select Date",
                                      suffixIcon:
                                          'assets/images/ic_calender.png',
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      enabled: false,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _selectEndDate(context),
                                    child: CustomTextField(
                                      heading: "End Date  ",
                                      controller: preBookContractorsController
                                          .endDateController,
                                      hintText: "Select Date",
                                      suffixIcon:
                                          'assets/images/ic_calender.png',
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      enabled: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          CustomTextField(
                            controller: commentController,
                            heading: "Comment:",
                            hintText: "Type here...",
                            maxLines: 4,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          Row(
                            children: [
                              Expanded(
                                  child: CustomStrokeBtn(
                                      onTap: () {
                                        Get.back();
                                      },
                                      title: "Cancel")),
                              SizedBox(
                                width: 2.h,
                              ),
                              Expanded(
                                  child: CustomButton(
                                      onTap: () {
                                        if (preBookContractorsController
                                            .selectedContractors.isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please select at least one contractor.");
                                          return;
                                        }

                                        if (preBookContractorsController
                                            .selectedDates.isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please select at least one date.");
                                          return;
                                        }

                                        final data = {
                                          "comment": commentController.text,
                                          "contractorData":
                                              _buildContractorData(),
                                          "holdDownShift": "preBook"
                                        };
                                        Get.back();
                                        preBookContractorsController
                                            .hitBookContractorsApi(data);
                                      },
                                      color: pinkColor,
                                      title: "Submit"))
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                }),
              );
            }));
  }

  List<Map<String, dynamic>> _buildContractorData() {
    final List<Map<String, dynamic>> result = [];
    final contractors = preBookContractorsController.selectedContractors;
    final dates = preBookContractorsController.selectedDates;

    for (final date in dates) {
      for (final contractor in contractors) {
        result.add({
          "contractorId": contractor['id'],
          "date": DateFormat('yyyy-MM-dd').format(date)
        });
      }
    }
    return result;
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      preBookContractorsController.selectedStartDate.value = picked;
      preBookContractorsController.startDateController.text =
          CustomWidgets.formattedStringDate(picked.toIso8601String());

      preBookContractorsController.updateExternalRange(
        picked,
        preBookContractorsController.selectedEndDate.value,
      );
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      preBookContractorsController.selectedEndDate.value = picked;
      preBookContractorsController.endDateController.text =
          CustomWidgets.formattedStringDate(picked.toIso8601String());
      preBookContractorsController.updateExternalRange(
        preBookContractorsController.selectedStartDate.value,
        picked,
      );
    }
  }

  String formatBookingDates(List<Booking>? bookings) {
    if (bookings == null || bookings.isEmpty) return '';

    // Extract and sort all dates
    final dates =
        bookings.map((b) => b.date ?? '').where((d) => d.isNotEmpty).toList();
    if (dates.isEmpty) return '';

    dates.sort((a, b) {
      final dateA = _parseDateString(a);
      final dateB = _parseDateString(b);
      return dateA.compareTo(dateB);
    });

    // Group consecutive dates
    final List<List<String>> dateGroups = [];
    List<String> currentGroup = [dates.first];

    for (int i = 1; i < dates.length; i++) {
      final prevDate = _parseDateString(currentGroup.last);
      final currentDate = _parseDateString(dates[i]);
      final difference = currentDate.difference(prevDate).inDays;

      if (difference == 1) {
        currentGroup.add(dates[i]);
      } else {
        dateGroups.add(List.from(currentGroup));
        currentGroup = [dates[i]];
      }
    }

    if (currentGroup.isNotEmpty) {
      dateGroups.add(currentGroup);
    }

    // Format each group
    return dateGroups.map((group) {
      if (group.length == 1) {
        return CustomWidgets.formattedStringDates(group.first);
      } else {
        return '${CustomWidgets.formattedStringDates(group.first)} - ${CustomWidgets.formattedStringDates(group.last)}';
      }
    }).join(',\n');
  }

  DateTime _parseDateString(String dateStr) {
    try {
      if (dateStr.contains('T')) {
        return DateTime.parse(dateStr);
      } else if (dateStr.contains('-')) {
        return DateTime.parse(dateStr);
      } else {
        return DateTime.parse('${dateStr}T00:00:00');
      }
    } catch (e) {
      // Fallback for unexpected formats
      return DateTime.now();
    }
  }
}
