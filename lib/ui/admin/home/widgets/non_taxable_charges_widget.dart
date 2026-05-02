// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
// import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_storke_btn.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:sizer/sizer.dart';

// import '../controller/non_taxable_charge_controller.dart';
// import '../non_taxable_charge_detail_screen.dart';

// class NonTaxableChargesWidget extends StatefulWidget {
//   final String eventId;
//   final bool isClient;
//   const NonTaxableChargesWidget({
//     super.key,
//     required this.eventId,
//     this.isClient = false,
//   });

//   @override
//   State<NonTaxableChargesWidget> createState() =>
//       _NonTaxableChargesWidgetState();
// }

// class _NonTaxableChargesWidgetState extends State<NonTaxableChargesWidget> {
//   final NonTaxableChargeController nonTaxableChargeController =
//       Get.put(NonTaxableChargeController());

//   final ScrollController _nonTaxableScrollController = ScrollController();
//   final ScrollController _nonTaxableHorizontalScrollController =
//       ScrollController();

//   @override
//   void dispose() {
//     _nonTaxableScrollController.dispose();
//     _nonTaxableHorizontalScrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(height: 2.h),

//         // Header - Always visible
//         Obx(() {
//           final charges = nonTaxableChargeController.nonTaxableCharges.value;
//           // final isLoading =
//           //     adminApprovedEventController.isNonTaxableChargesLoading.value;

//           // Don't show table if loading or no charges
//           if (charges.isEmpty) {
//             return const SizedBox.shrink();
//           }

//           return Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               CustomText(
//                 text: "Non Taxable Charges",
//                 textColor: whiteColor,
//                 textSize: 15,
//               ),
//               if (!widget.isClient)
//                 InkWell(
//                   onTap: () {
//                     // Navigate to detail screen with draft open
//                     Get.to(
//                       () => const NonTaxableChargeDetailScreen(),
//                       arguments: {
//                         'eventId': widget.eventId,
//                         'charges': [], // Empty list for new category
//                         'showDraftOnOpen': true, // Flag to auto-open draft
//                       },
//                     )?.then((_) {
//                       // Refresh data when coming back
//                       if (nonTaxableChargeController.isDataModified.value) {
//                         nonTaxableChargeController.isDataModified.value = false;
//                         WidgetsBinding.instance.addPostFrameCallback((_) {
//                           nonTaxableChargeController.fetchNonTaxableCharges(
//                             eventId: widget.eventId,
//                           );
//                         });
//                       }
//                     });
//                   },
//                   child: Container(
//                     height: 4.h,
//                     width: 9.w,
//                     margin: const EdgeInsets.only(bottom: 5),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
//                         begin: FractionalOffset(0.0, 0.0),
//                         end: FractionalOffset(1.0, 0.0),
//                         stops: [0.0, 1.0],
//                         tileMode: TileMode.clamp,
//                       ),
//                       borderRadius: BorderRadius.circular(5),
//                       border: Border.all(color: whiteColor),
//                     ),
//                     child: const Center(
//                       child: Icon(
//                         Icons.add,
//                         color: whiteColor,
//                         size: 25,
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           );
//         }),

//         // Table - Only show if there are charges
//         Obx(() {
//           final charges = nonTaxableChargeController.nonTaxableCharges.value;
//           // final isLoading =
//           //     adminApprovedEventController.isNonTaxableChargesLoading.value;

//           // Don't show table if loading or no charges
//           if (charges.isEmpty) {
//             return const SizedBox.shrink();
//           }

//           return Column(
//             children: [
//               SizedBox(height: 1.5.h),

//               // Table Container
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: whiteColor.withOpacity(0.2)),
//                   borderRadius: BorderRadius.circular(8),
//                   color: Colors.black.withOpacity(0.3),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8),
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     controller: _nonTaxableHorizontalScrollController,
//                     child: SizedBox(
//                       width: 155.w,
//                       child: Column(
//                         children: [
//                           // Header Row
//                           _buildTableHeader(),

//                           // Data Rows
//                           _buildNonTaxableChargesData(),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),

//               // Custom Scrollbar
//               SizedBox(height: 0.8.h),
//               _buildCustomScrollbar(_nonTaxableHorizontalScrollController),

//               // Scroll instruction text
//               SizedBox(height: 0.5.h),
//               const Center(
//                 child: CustomText(
//                   text: "Scroll right to see more",
//                   textColor: whiteColor,
//                   textSize: 10,
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             ],
//           );
//         }),

//         SizedBox(height: 2.h),
//       ],
//     );
//   }

//   Widget _buildTableHeader() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
//       decoration: BoxDecoration(
//         color: whiteColor.withOpacity(0.05),
//         border: Border(
//           bottom: BorderSide(color: whiteColor.withOpacity(0.2)),
//         ),
//       ),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 15.w,
//             child: const CustomText(
//               text: "Sr No.",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           SizedBox(
//             width: 25.w,
//             child: const CustomText(
//               text: "Category",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           SizedBox(
//             width: 30.w,
//             child: const CustomText(
//               text: "Date",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           SizedBox(
//             width: 25.w,
//             child: const CustomText(
//               text: "Notes",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           SizedBox(
//             width: 25.w,
//             child: const CustomText(
//               text: "Amount",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           SizedBox(
//             width: 25.w,
//             child: const CustomText(
//               text: "Action",
//               textColor: whiteColor,
//               fontWeight: FontWeight.w500,
//               textSize: 11,
//               maxlines: 1,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNonTaxableChargesData() {
//     return Obx(() {
//       final charges = nonTaxableChargeController.nonTaxableCharges.value;

//       // if (adminApprovedEventController.isNonTaxableChargesLoading.value) {
//       //   return Padding(
//       //     padding: EdgeInsets.all(2.h),
//       //     child: const Center(
//       //       child: CircularProgressIndicator(
//       //         color: pinkColor,
//       //       ),
//       //     ),
//       //   );
//       // }

//       // Group charges by category
//       Map<String, List<dynamic>> groupedCharges = {};
//       for (var charge in charges) {
//         if (!groupedCharges.containsKey(charge.nonTaxableCategoryType)) {
//           groupedCharges[charge.nonTaxableCategoryType] = [];
//         }
//         groupedCharges[charge.nonTaxableCategoryType]!.add(charge);
//       }

//       // Convert to list for indexing
//       final groupedList = groupedCharges.entries.toList();

//       return Container(
//         constraints: BoxConstraints(
//           maxHeight: isTab() ? 30.h : 40.h,
//         ),
//         child: ListView.builder(
//           shrinkWrap: true,
//           controller: _nonTaxableScrollController,
//           itemCount: groupedList.length,
//           itemBuilder: (context, index) {
//             final entry = groupedList[index];
//             final category = entry.key;
//             final categoryCharges = entry.value;

//             // Calculate total amount for this category
//             double totalAmount = categoryCharges.fold(
//                 0, (sum, charge) => sum + charge.nonTaxableAmount);

//             // Combine dates and notes
//             String dates = categoryCharges
//                 .map(
//                     (c) => CustomWidgets.formattedStringDates(c.nonTaxableDate))
//                 .join('\n');

//             String notes = categoryCharges
//                 .map((c) =>
//                     c.nonTaxableNotes.isEmpty ? "N/A" : c.nonTaxableNotes)
//                 .join('\n');

//             return Container(
//               padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: whiteColor.withOpacity(0.1)),
//                 ),
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(
//                     width: 15.w,
//                     child: CustomText(
//                       text: "${index + 1}",
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 25.w,
//                     child: CustomText(
//                       text: category,
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 30.w,
//                     child: CustomText(
//                       text: dates,
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                       maxlines: 5,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 25.w,
//                     child: CustomText(
//                       text: notes,
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                       maxlines: 5,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 25.w,
//                     child: CustomText(
//                       text: "\$${totalAmount.toStringAsFixed(2)}",
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 25.w,
//                     child: InkWell(
//                       onTap: () {
//                         // Navigate to detail screen
//                         Get.to(
//                           () => const NonTaxableChargeDetailScreen(),
//                           arguments: {
//                             'eventId': widget.eventId,
//                             'charges': categoryCharges,
//                           },
//                         )?.then((_) {
//                           // Refresh data when coming back
//                           if (nonTaxableChargeController.isDataModified.value) {
//                             nonTaxableChargeController.isDataModified.value =
//                                 false;
//                             WidgetsBinding.instance.addPostFrameCallback((_) {
//                               nonTaxableChargeController.fetchNonTaxableCharges(
//                                 eventId: widget.eventId,
//                               );
//                             });
//                           }
//                         });
//                       },
//                       child: const CustomText(
//                         text: "View Details",
//                         textColor: greenColor,
//                         textSize: 11,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );
//     });
//   }

//   Widget _buildCustomScrollbar(ScrollController controller) {
//     return AnimatedBuilder(
//       animation: controller,
//       builder: (context, child) {
//         double scrollFraction = 0.0;
//         double thumbWidthFraction = 0.3;

//         bool isControllerReady = controller.hasClients &&
//             controller.positions.isNotEmpty &&
//             controller.position.hasContentDimensions;

//         if (isControllerReady) {
//           final maxExtent = controller.position.maxScrollExtent;
//           if (maxExtent > 0) {
//             scrollFraction = controller.offset / maxExtent;
//             thumbWidthFraction = controller.position.viewportDimension /
//                 (controller.position.viewportDimension + maxExtent);
//             thumbWidthFraction = thumbWidthFraction.clamp(0.1, 1.0);
//           }
//         }

//         return GestureDetector(
//           onHorizontalDragUpdate: (details) {
//             if (isControllerReady && controller.position.maxScrollExtent > 0) {
//               final double trackWidth = MediaQuery.of(context).size.width - 6.w;
//               final double thumbWidth = trackWidth * thumbWidthFraction;
//               final double availableTrack = trackWidth - thumbWidth;

//               if (availableTrack > 0) {
//                 final double delta = details.delta.dx /
//                     availableTrack *
//                     controller.position.maxScrollExtent;
//                 final double newOffset = (controller.offset + delta)
//                     .clamp(0.0, controller.position.maxScrollExtent);
//                 controller.jumpTo(newOffset);
//               }
//             }
//           },
//           child: Container(
//             height: 8,
//             margin: EdgeInsets.symmetric(horizontal: 3.w),
//             decoration: BoxDecoration(
//               color: Colors.black.withOpacity(0.3),
//               borderRadius: BorderRadius.circular(4),
//               border: Border.all(color: Colors.white.withOpacity(0.2)),
//             ),
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 final double trackWidth = constraints.maxWidth;
//                 final double thumbWidth =
//                     (trackWidth * thumbWidthFraction).clamp(24.0, trackWidth);
//                 final double availableTrack = trackWidth - thumbWidth;
//                 final double thumbPosition = availableTrack * scrollFraction;

//                 return Stack(
//                   children: [
//                     Positioned(
//                       left: thumbPosition.isNaN ? 0 : thumbPosition,
//                       top: 0,
//                       bottom: 0,
//                       child: Container(
//                         width: thumbWidth.isNaN ? 24.0 : thumbWidth,
//                         decoration: BoxDecoration(
//                           color: pinkColor,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/estimate_response_model.dart'; // Import the NonTaxableCharge model
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../controller/non_taxable_charge_controller.dart';
import '../non_taxable_charge_detail_screen.dart';

class NonTaxableChargesWidget extends StatefulWidget {
  final String eventId;
  final bool isClient;
  final List<NonTaxableCharge>? charges; // ADD THIS - for client view

  const NonTaxableChargesWidget({
    super.key,
    required this.eventId,
    this.isClient = false,
    this.charges, // ADD THIS
  });

  @override
  State<NonTaxableChargesWidget> createState() =>
      _NonTaxableChargesWidgetState();
}

class _NonTaxableChargesWidgetState extends State<NonTaxableChargesWidget> {
  final NonTaxableChargeController nonTaxableChargeController =
      Get.put(NonTaxableChargeController());

  final ScrollController _nonTaxableScrollController = ScrollController();
  final ScrollController _nonTaxableHorizontalScrollController =
      ScrollController();

  @override
  void initState() {
    super.initState();
    // Only fetch for admin (non-client)
    if (!widget.isClient) {
      nonTaxableChargeController.fetchNonTaxableCharges(
        eventId: widget.eventId,
      );
    }
  }

  @override
  void dispose() {
    _nonTaxableScrollController.dispose();
    _nonTaxableHorizontalScrollController.dispose();
    super.dispose();
  }

  // ADD THIS METHOD to get charges based on whether it's client or admin
  List<dynamic> _getCharges() {
    if (widget.isClient) {
      // For client, use the charges passed from parent
      return widget.charges ?? [];
    } else {
      // For admin, use the controller's charges
      return nonTaxableChargeController.nonTaxableCharges.value;
    }
  }

 @override
Widget build(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(height: 2.h),

      // Header - Always visible
      // MODIFY THIS - Remove Obx from admin header
      widget.isClient ? _buildClientHeader() : _buildAdminHeader(),

      // Table - Only show if there are charges
      widget.isClient ? _buildClientTable() : Obx(() => _buildAdminTable()),

      SizedBox(height: 2.h),
    ],
  );
}

  // ADD THIS METHOD for client header
  Widget _buildClientHeader() {
    final charges = widget.charges ?? [];

    if (charges.isEmpty) {
      return const SizedBox.shrink();
    }

    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: "Non Taxable Charges",
          textColor: whiteColor,
          textSize: 15,
        ),
      ],
    );
  }

  // RENAME existing header build to this
  Widget _buildAdminHeader() {
    // final charges = nonTaxableChargeController.nonTaxableCharges.value;

    // if (charges.isEmpty) {
    //   return const SizedBox.shrink();
    // }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const CustomText(
          text: "Non Taxable Charges",
          textColor: whiteColor,
          textSize: 15,
        ),
        InkWell(
          onTap: () {
            Get.to(
              () => const NonTaxableChargeDetailScreen(),
              arguments: {
                'eventId': widget.eventId,
                'charges': [],
                'showDraftOnOpen': true,
              },
            )?.then((_) {
              if (nonTaxableChargeController.isDataModified.value) {
                nonTaxableChargeController.isDataModified.value = false;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  nonTaxableChargeController.fetchNonTaxableCharges(
                    eventId: widget.eventId,
                  );
                });
              }
            });
          },
          child: Container(
            height: 4.h,
            width: 9.w,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                begin: FractionalOffset(0.0, 0.0),
                end: FractionalOffset(1.0, 0.0),
                stops: [0.0, 1.0],
                tileMode: TileMode.clamp,
              ),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: whiteColor),
            ),
            child: const Center(
              child: Icon(
                Icons.add,
                color: whiteColor,
                size: 25,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ADD THIS METHOD for client table
  Widget _buildClientTable() {
    final charges = widget.charges ?? [];

    if (charges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: 1.5.h),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(8),
            color: Colors.black.withOpacity(0.3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _nonTaxableHorizontalScrollController,
              child: SizedBox(
                width: 155.w,
                child: Column(
                  children: [
                    _buildTableHeader(),
                    _buildClientChargesData(),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 0.8.h),
        _buildCustomScrollbar(_nonTaxableHorizontalScrollController),
        SizedBox(height: 0.5.h),
        const Center(
          child: CustomText(
            text: "Scroll right to see more",
            textColor: whiteColor,
            textSize: 10,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  // RENAME existing table build to this
  Widget _buildAdminTable() {
    final charges = nonTaxableChargeController.nonTaxableCharges.value;

    if (charges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: 1.5.h),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(8),
            color: Colors.black.withOpacity(0.3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _nonTaxableHorizontalScrollController,
              child: SizedBox(
                width: 155.w,
                child: Column(
                  children: [
                    _buildTableHeader(),
                    _buildNonTaxableChargesData(),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 0.8.h),
        _buildCustomScrollbar(_nonTaxableHorizontalScrollController),
        SizedBox(height: 0.5.h),
        const Center(
          child: CustomText(
            text: "Scroll right to see more",
            textColor: whiteColor,
            textSize: 10,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: whiteColor.withOpacity(0.05),
        border: Border(
          bottom: BorderSide(color: whiteColor.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 15.w,
            child: const CustomText(
              text: "Sr No.",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 25.w,
            child: const CustomText(
              text: "Category",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 30.w,
            child: const CustomText(
              text: "Date",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 25.w,
            child: const CustomText(
              text: "Notes",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 25.w,
            child: const CustomText(
              text: "Amount",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // KEEP ACTION COLUMN FOR BOTH ADMIN AND CLIENT
          SizedBox(
            width: 25.w,
            child: const CustomText(
              text: "Action",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 11,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // ADD THIS METHOD for client charges data
  Widget _buildClientChargesData() {
    final charges = widget.charges ?? [];

    // Group charges by category
    Map<String, List<NonTaxableCharge>> groupedCharges = {};
    for (var charge in charges) {
      if (!groupedCharges.containsKey(charge.nonTaxableCategoryType)) {
        groupedCharges[charge.nonTaxableCategoryType] = [];
      }
      groupedCharges[charge.nonTaxableCategoryType]!.add(charge);
    }

    final groupedList = groupedCharges.entries.toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: isTab() ? 30.h : 40.h,
      ),
      child: ListView.builder(
        shrinkWrap: true,
        controller: _nonTaxableScrollController,
        itemCount: groupedList.length,
        itemBuilder: (context, index) {
          final entry = groupedList[index];
          final category = entry.key;
          final categoryCharges = entry.value;

          double totalAmount = categoryCharges.fold(
              0, (sum, charge) => sum + charge.nonTaxableAmount);

          String dates = categoryCharges
              .map((c) =>
                  CustomWidgets.formattedStringDates(c.nonTaxableDate ?? ''))
              .join('\n');

          String notes = categoryCharges
              .map((c) => (c.nonTaxableNotes?.isEmpty ?? true)
                  ? "N/A"
                  : c.nonTaxableNotes!)
              .join('\n');

          return Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: whiteColor.withOpacity(0.1)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 15.w,
                    child: CustomText(
                      text: "${index + 1}",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: category,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(
                    width: 30.w,
                    child: CustomText(
                      text: dates,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                      maxlines: 5,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: notes,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                      maxlines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: "\$${totalAmount.toStringAsFixed(2)}",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  // ADD VIEW DETAILS BUTTON FOR CLIENT
                  SizedBox(
                    width: 25.w,
                    child: InkWell(
                      onTap: () {
                        // Navigate to detail screen in read-only mode
                        Get.to(
                          () => const NonTaxableChargeDetailScreen(),
                          arguments: {
                            'eventId': widget.eventId,
                            'charges': categoryCharges,
                            'isClient': true, // ADD THIS FLAG
                          },
                        );
                      },
                      child: const CustomText(
                        text: "View Details",
                        textColor: greenColor,
                        textSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ));
        },
      ),
    );
  }

  Widget _buildNonTaxableChargesData() {
    // Existing admin implementation - keep as is
    return Obx(() {
      final charges = nonTaxableChargeController.nonTaxableCharges.value;

      Map<String, List<dynamic>> groupedCharges = {};
      for (var charge in charges) {
        if (!groupedCharges.containsKey(charge.nonTaxableCategoryType)) {
          groupedCharges[charge.nonTaxableCategoryType] = [];
        }
        groupedCharges[charge.nonTaxableCategoryType]!.add(charge);
      }

      final groupedList = groupedCharges.entries.toList();

      return Container(
        constraints: BoxConstraints(
          maxHeight: isTab() ? 30.h : 40.h,
        ),
        child: ListView.builder(
          shrinkWrap: true,
          controller: _nonTaxableScrollController,
          itemCount: groupedList.length,
          itemBuilder: (context, index) {
            final entry = groupedList[index];
            final category = entry.key;
            final categoryCharges = entry.value;

            double totalAmount = categoryCharges.fold(
                0, (sum, charge) => sum + charge.nonTaxableAmount);

            String dates = categoryCharges
                .map(
                    (c) => CustomWidgets.formattedStringDates(c.nonTaxableDate))
                .join('\n');

            String notes = categoryCharges
                .map((c) =>
                    c.nonTaxableNotes.isEmpty ? "N/A" : c.nonTaxableNotes)
                .join('\n');

            return Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: whiteColor.withOpacity(0.1)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 15.w,
                    child: CustomText(
                      text: "${index + 1}",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: category,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(
                    width: 30.w,
                    child: CustomText(
                      text: dates,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                      maxlines: 5,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: notes,
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                      maxlines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: CustomText(
                      text: "\$${totalAmount.toStringAsFixed(2)}",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(
                    width: 25.w,
                    child: InkWell(
                      onTap: () {
                        Get.to(
                          () => const NonTaxableChargeDetailScreen(),
                          arguments: {
                            'eventId': widget.eventId,
                            'charges': categoryCharges,
                          },
                        )?.then((_) {
                          if (nonTaxableChargeController.isDataModified.value) {
                            nonTaxableChargeController.isDataModified.value =
                                false;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              nonTaxableChargeController.fetchNonTaxableCharges(
                                eventId: widget.eventId,
                              );
                            });
                          }
                        });
                      },
                      child: const CustomText(
                        text: "View Details",
                        textColor: greenColor,
                        textSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildCustomScrollbar(ScrollController controller) {
    // Keep existing implementation
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double scrollFraction = 0.0;
        double thumbWidthFraction = 0.3;

        bool isControllerReady = controller.hasClients &&
            controller.positions.isNotEmpty &&
            controller.position.hasContentDimensions;

        if (isControllerReady) {
          final maxExtent = controller.position.maxScrollExtent;
          if (maxExtent > 0) {
            scrollFraction = controller.offset / maxExtent;
            thumbWidthFraction = controller.position.viewportDimension /
                (controller.position.viewportDimension + maxExtent);
            thumbWidthFraction = thumbWidthFraction.clamp(0.1, 1.0);
          }
        }

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (isControllerReady && controller.position.maxScrollExtent > 0) {
              final double trackWidth = MediaQuery.of(context).size.width - 6.w;
              final double thumbWidth = trackWidth * thumbWidthFraction;
              final double availableTrack = trackWidth - thumbWidth;

              if (availableTrack > 0) {
                final double delta = details.delta.dx /
                    availableTrack *
                    controller.position.maxScrollExtent;
                final double newOffset = (controller.offset + delta)
                    .clamp(0.0, controller.position.maxScrollExtent);
                controller.jumpTo(newOffset);
              }
            }
          },
          child: Container(
            height: 8,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double trackWidth = constraints.maxWidth;
                final double thumbWidth =
                    (trackWidth * thumbWidthFraction).clamp(24.0, trackWidth);
                final double availableTrack = trackWidth - thumbWidth;
                final double thumbPosition = availableTrack * scrollFraction;

                return Stack(
                  children: [
                    Positioned(
                      left: thumbPosition.isNaN ? 0 : thumbPosition,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: thumbWidth.isNaN ? 24.0 : thumbWidth,
                        decoration: BoxDecoration(
                          color: pinkColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
