import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class OverNightIcon extends StatelessWidget {
  const OverNightIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTapDown: (TapDownDetails details) {
        final overlay =
            Overlay.of(context).context.findRenderObject() as RenderBox;

        showMenu(
            color: Colors.transparent,
            position: RelativeRect.fromRect(
              details.globalPosition & const Size(20, 20),
              Offset.zero & overlay.size,
            ),
            context: context,
            items: [
              PopupMenuItem(
                child: Container(
                  // width: 250,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: pinkColor, width: 1),
                  ),
                  child: const Text(
                    "Over Night",
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ]);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
            color: whiteColor, borderRadius: BorderRadius.circular(7)),
        child: const CustomText(
          text: "O",
          // fontWeight: FontWeight.w500,
          textSize: 8,
        ),
      ),
    );
  }
}
