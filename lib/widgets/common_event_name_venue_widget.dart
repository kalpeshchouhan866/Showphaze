import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class CommonEventNameVenueWidget extends StatelessWidget {
  final String eventName;
  final String eventVenue;
  const CommonEventNameVenueWidget(
      {super.key, required this.eventName, required this.eventVenue});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: "Event Name:",
                textColor: pinkColor,
                textSize: 11,
              ),
              CustomText(
                text: eventName,
                textColor: whiteColor,
                textSize: 12,
              ),
            ],
          ),
        ),
        // Expanded(
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       const CustomText(
        //         text: "Venue:",
        //         textColor: pinkColor,
        //         textSize: 11,
        //       ),
        //       CustomText(
        //         text: eventVenue,
        //         textColor: whiteColor,
        //         textSize: 12,
        //       ),
        //     ],
        //   ),
        // ),
      ],
    );
  }
}
