import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/groupChatEvent.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

Widget buildEventTile(GroupchateventModel event, int index, bool isSelected,
    bool isAlreadyCreated, VoidCallback onTap) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
    child: Container(
      decoration: BoxDecoration(
          color: isSelected ? Colors.green.withOpacity(0.5) : blackColor,
          border: Border.all(color: whiteColor),
          borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(
          event.eventName,
          style: TextStyle(
            color: event.doesChatRoomExist!
                ? const Color.fromARGB(255, 58, 58, 58)
                : Colors.white,
          ),
        ),
        subtitle: Text(
          "Event Start: ${event.eventStart}",
          style: TextStyle(
              color: event.doesChatRoomExist!
                  ? const Color.fromARGB(255, 58, 58, 58)
                  : Colors.white,
              fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          children: [
            if (event.doesChatRoomExist!)
            const CustomText(
              text: "Chat room already exists",
              textSize: 9,
              textColor: Color.fromARGB(255, 58, 58, 58),
            ),
            Text(
              "Event End: ${event.eventEnd}",
              style: TextStyle(
                  color: event.doesChatRoomExist!
                      ? const Color.fromARGB(255, 58, 58, 58)
                      : Colors.white,
                  fontSize: 12),
              textAlign: TextAlign.end,
            ),
          ],
        ),
        tileColor: Colors.black,
        dense: true,
        isThreeLine: true,
        onTap: event.doesChatRoomExist!
            ? null
            : onTap, // Disable tap if already created
      ),
    ),
  );
}
