import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

Widget buildParticipantTile(
    Participant participant, int index, bool isSelected, VoidCallback onTap) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
    child: Container(
      decoration: BoxDecoration(
          color: isSelected ? greenColor.withOpacity(0.4) : Colors.black,
          border: Border.all(color: pinkColor),
          borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: (participant.profileImage != null &&
                  participant.profileImage!.isNotEmpty)
              ? NetworkImage(participant.profileImage!)
              : const AssetImage("assets/images/ic_user_placeholder.png")
                  as ImageProvider,
          radius: isTab() ? 30 : 20,
        ),
        title: CustomText(
          text: participant.name!,
          textSize: 12,
          textColor: whiteColor,
        ),
        subtitle: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Expanded(
            //   child: CustomText(
            //    text: "Email: ${participant.email}",
            //     textColor: whiteColor,
            //     textSize: 9,
            //     overflow: TextOverflow.ellipsis,
            //   ),
            // ),
            Expanded(
              child: CustomText(
                text:
                    "Email: ${CustomWidgets.getDisplayEmail(participant.email).isEmpty ? "N/A" : participant.email!}",
                textColor: whiteColor,
                textSize: 9,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              child: CustomText(
                text: "Role: ${participant.userRole}",
                textSize: 9,
                textColor: whiteColor,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        tileColor: Colors.black,
        onTap: onTap,
      ),
    ),
  );
}
