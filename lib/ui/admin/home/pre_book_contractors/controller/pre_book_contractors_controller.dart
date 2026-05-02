import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/duplicate_contractor_booking_model.dart';
import 'package:showphaze/network/model/pre_book_contractor_model.dart';
import 'package:showphaze/ui/admin/home/pre_book_contractors/widgets/pre_book_duplicate_data_alert.dart';
import 'package:showphaze/ui/home/controller/opportunity_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class PreBookContractorsController extends GetxController {
  var preBookContractorsSearchList = <PreBookContractorModel>[].obs;
  var preBookContractorsList = <PreBookContractorModel>[].obs;
  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isRangeCheckBox = false.obs;

  var selectedStartDate = Rxn<DateTime>();
  var selectedEndDate = Rxn<DateTime>();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  var selectedDates = <DateTime>[].obs;
  var externalRangeDates = <DateTime>[].obs;
  var selectedContractors = <Map<String, String?>>[].obs;

  var preBookContractorsSearchEnable = false.obs;
  ScrollController scrollController = ScrollController();
  RxBool isLoadingMore = false.obs;

  void updateExternalRange(DateTime? start, DateTime? end) {
    selectedDates.clear();
    if (start != null && end != null) {
      externalRangeDates.value = _generateDateRange(start, end);
      selectedDates.value =
          [...selectedDates, ...externalRangeDates].toSet().toList();
    }
  }

  List<DateTime> _generateDateRange(DateTime start, DateTime end) {
    List<DateTime> dates = [];
    DateTime current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  Future<void> hitAdminPreBookContractorsApi(
      {String? search, String? startDate, String? endDate}) async {
    CustomWidgets.showLoader();

    final url = search != null
        ? "${ApiUrls.getGroupedContractors}?holdDownShift=preBook&search=$search"
        : "${ApiUrls.getGroupedContractors}?holdDownShift=preBook&page=${page.value}&limit=${limit.value}&sortOrder=&sortField=";
// ?holdDownShift=preBook&limit=10&page=1&search=sa&sortOrder=&sortField=
    await DioClient().get(url).then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        var response = ListResponse<PreBookContractorModel>.fromJson(
          value.data,
          (json) => PreBookContractorModel.fromJson(json),
        );
        if (response.success ?? false) {
          // totalPages.value = response.data?.totalPages ?? 1;'
          totalPages.value = value.data["totalPages"] ?? 0;

          if (search != null) {
            if (page.value == 1) {
              preBookContractorsSearchList.clear();
            }
            preBookContractorsSearchList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              preBookContractorsList.clear();
            }
            preBookContractorsList.addAll(response.data ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<void> hitCheckScheduledBookedDatesApi(payload) async {
    CustomWidgets.showLoader();

    await DioClient()
        .post(ApiUrls.checkScheduledBookedDates, payload)
        .then((value) async {
      Get.back();

      if (value?.data != null) {
        if (value?.data["success"] == true) {
          final scheduledData = value?.data["data"]["scheduledDates"];
          final List<dynamic>? scheduledDatesList = scheduledData?["dates"];

          if (scheduledDatesList != null && scheduledDatesList.isNotEmpty) {
            showDialog(
              context: Get.context!,
              builder: (BuildContext context) {
                return Wrap(
                  runAlignment: WrapAlignment.center,
                  children: [
                    Container(
                      margin: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: pinkColor, width: 1),
                      ),
                      child: AlertDialog(
                        backgroundColor: Colors.black,
                        insetPadding: EdgeInsets.zero,
                        title: const CustomText(
                          text: 'Error',
                          textSize: 14,
                          fontWeight: FontWeight.w600,
                          textColor: pinkColor,
                        ),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const CustomText(
                                text:
                                    "You won't be able to add these days to your hold down shift.",
                                textSize: 10,
                                textColor: whiteColor,
                              ),
                              const SizedBox(height: 16),
                              Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(2.5),
                                },
                                border: TableBorder.all(color: whiteColor),
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(
                                        color: dimGray,
                                        border: Border.all(color: whiteColor)),
                                    children: const [
                                      Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 8),
                                        child: Center(
                                          child: CustomText(
                                            text: 'Sl. No.',
                                            textSize: 10,
                                            fontWeight: FontWeight.bold,
                                            textColor: whiteColor,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 8),
                                        child: Center(
                                          child: CustomText(
                                            text: 'Date',
                                            textSize: 10,
                                            fontWeight: FontWeight.bold,
                                            textColor: whiteColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  ...scheduledDatesList
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    final index = entry.key + 1;
                                    final date = entry.value;
                                    final formattedDate =
                                        DateFormat('EEE MM/dd/yyyy')
                                            .format(DateTime.parse(date));

                                    return TableRow(
                                      decoration: const BoxDecoration(
                                          color: Colors.black),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 4),
                                          child: Center(
                                            child: CustomText(
                                              text: '$index',
                                              textSize: 9,
                                              textColor: whiteColor,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 4),
                                          child: Center(
                                            child: CustomText(
                                              text: formattedDate,
                                              textSize: 9,
                                              textColor: whiteColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          CustomStrokeBtn(
                              onTap: () => Get.back(), title: "Close")
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          } else {
            hitBookContractorsApi(payload, isFromCont: true);
          }
        } else {
          CustomWidgets.errorSnackBar(content: value?.data["message"]);
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<void> hitBookContractorsApi(payload, {bool isFromCont = false}) async {
    CustomWidgets.showLoader();

    await DioClient()
        .post(ApiUrls.bookContractors, payload)
        .then((value) async {
      Get.back();
      if (value?.data != null) {
        if (value?.data["success"] == true) {
          DuplicateBookingResponse? duplicateBooking;
          DuplicateBookingResponse? holdDownBooking;

          // Parse duplicateArray if available
          if (value?.data["duplicateArray"] != null) {
            duplicateBooking = DuplicateBookingResponse(
              message: value?.data["duplicateArray"]["message"] ?? '',
              contractors: (value?.data["duplicateArray"]["contractors"]
                          as List<dynamic>?)
                      ?.map((contractor) => DuplicateContractorBooking(
                            contractorId:
                                contractor["contractorId"]?.toString() ?? '',
                            date: DateTime.parse(
                                contractor["date"]?.toString() ?? ''),
                            name: contractor["name"]?.toString() ?? '',
                          ))
                      .toList() ??
                  [],
            );
          }

          // Parse duplicateHoldDownArray if available
          if (value?.data["duplicateHoldDownArray"] != null) {
            holdDownBooking = DuplicateBookingResponse(
              message: value?.data["duplicateHoldDownArray"]["message"] ?? '',
              contractors: (value?.data["duplicateHoldDownArray"]["contractors"]
                          as List<dynamic>?)
                      ?.map((contractor) => DuplicateContractorBooking(
                            contractorId:
                                contractor["contractorId"]?.toString() ?? '',
                            date: DateTime.parse(
                                contractor["date"]?.toString() ?? ''),
                            name: contractor["name"]?.toString() ?? '',
                          ))
                      .toList() ??
                  [],
            );
          }

          // If any duplicate found, show dialog and return
          if (duplicateBooking != null || holdDownBooking != null) {
            showDuplicateBookingDialog(
              booking: duplicateBooking,
              holdDown: holdDownBooking,
            );
            return;
          }

          // If no duplicates, continue with success
          CustomWidgets.successSnackBar(content: value?.data['message']);

          await Future.delayed(const Duration(milliseconds: 700));
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (isFromCont) {
              final opportunityController = Get.put(OpportunityController());
              opportunityController.getPendingAppliedOpportunitiesApi();
              opportunityController.hitOpportunitiesScheduleApi();
              opportunityController.getSpecificPreBookContractorApi();
              Get.back();
            } else {
              hitAdminPreBookContractorsApi();
              Get.back();
            }
          });

          // Clear selections
          selectedContractors.clear();
          selectedDates.clear();
          externalRangeDates.clear();
          startDateController.clear();
          endDateController.clear();
          selectedStartDate.value = null;
          selectedEndDate.value = null;
        } else {
          CustomWidgets.errorSnackBar(content: value?.data["message"]);
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> loadMoreContractors() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitAdminPreBookContractorsApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    scrollController.addListener(() {
      if (preBookContractorsSearchEnable.value != true) {
        if (scrollController.position.pixels ==
            scrollController.position.maxScrollExtent) {
          loadMoreContractors();
        }
      }
    });

    super.onInit();
  }
}
