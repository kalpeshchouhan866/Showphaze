import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/ui/admin/message/controller/create_new_chat_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_widgets.dart';

Widget buildExpandableParticipantsSection(Function(void Function()) setState) {
  final NewChatController newChatController = Get.put(NewChatController());

  // Group participants by role

  Map<String, List<Participant>> participantsByRole = {};
  for (var participant in newChatController.addedParticipants) {
    if (participantsByRole.containsKey(participant.userRole)) {
      participantsByRole[participant.userRole]!.add(participant);
    } else {
      participantsByRole[participant.userRole!] = [participant];
    }
  }

  // Create expandable sections for each role
  return SizedBox(
    height: 25.h,
    width: 95.w,
    child: SingleChildScrollView(
      child: Column(
        children: participantsByRole.keys.map((role) {
          bool isExpanded = false; // State to handle expansion
          return StatefulBuilder(builder: (context, innerSetState) {
            return Column(
              children: [
                GestureDetector(
                  onTap: () {
                    innerSetState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(3.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor, width: 1),
                        color: blackColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            role,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 18),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isExpanded)
                  Column(
                    children: participantsByRole[role]!.map((participant) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 3, horizontal: 3),
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(0),
                            dense: true,
                            leading: CircleAvatar(
                              backgroundImage: (participant
                                      .profileImage!.isNotEmpty)
                                  ? NetworkImage(participant.profileImage!)
                                  : const AssetImage(
                                          "assets/images/ic_user_placeholder.png")
                                      as ImageProvider,
                              radius: 20,
                            ),
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Flexible(
                                  child: Text(
                                    participant.name!,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14),
                                    overflow: TextOverflow
                                        .ellipsis, // Add ellipsis for overflow
                                  ),
                                ),
                                const SizedBox(
                                    width: 8), // Add some space between texts
                                Flexible(
                                  child: Text(
                                    CustomWidgets.getDisplayEmail(
                                                participant.email)
                                            .isEmpty
                                        ? "N/A"
                                        : participant.email!,
                                    maxLines: 2,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14),
                                    overflow: TextOverflow
                                        .visible, // Add ellipsis for overflow
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                                onPressed: () {
                                  setState(() {
                                    newChatController
                                        .toggleParticipantSelection(
                                            participant.userId!);
                                  });
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: pinkColor,
                                )),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            );
          });
        }).toList(),
      ),
    ),
  );
}
