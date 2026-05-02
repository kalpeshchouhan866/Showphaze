import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CommonNotesWidget extends StatelessWidget {
  final double? size;
  CommonNotesWidget({super.key, this.size});
  final notesController = Get.find<NotesController>();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed(Routes.notesScreen),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Image(
            image: const AssetImage("assets/images/ic_notes.png"),
            height: size ?? 3.5.h,
          ),
          // @ sign at top for assigned events
          Obx(
            () => notesController.newAssigneeNotesCount.value > 0
                ? const Positioned(
                    left: -5,
                    bottom: -8,
                    child: CircleAvatar(
                      backgroundColor: pinkColor,
                      radius: 10, // bigger to match font size
                      child: Text(
                        "@",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          height: 1, // better vertical alignment
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // Unread count at bottom
          Obx(
            () => notesController.unreadNotesCount.value > 0
                ? Positioned(
                    right: -5,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: pinkColor,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        notesController.unreadNotesCount.value < 100
                            ? notesController.unreadNotesCount.value.toString()
                            : "99+",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
