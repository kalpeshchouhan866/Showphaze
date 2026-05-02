import 'dart:async';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class UnsavedChangesDialogContent extends StatefulWidget {
  final VoidCallback onDiscard;
  const UnsavedChangesDialogContent({super.key, required this.onDiscard});

  @override
  State<UnsavedChangesDialogContent> createState() =>
      _UnsavedChangesDialogContentState();
}

class _UnsavedChangesDialogContentState
    extends State<UnsavedChangesDialogContent> {
  int _secondsRemaining = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        if (mounted) {
          setState(() {
            _secondsRemaining--;
          });
        }
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: Colors.transparent,
      content: Container(
        width: double.infinity,
        decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1)),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomText(
              text: "Unsaved Changes",
              textColor: whiteColor,
              textSize: 16,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(
              height: 2.h,
            ),
            const CustomText(
              text:
                  "You have unsaved changes. Do you want to discard them and leave?",
              textColor: whiteColor,
              textSize: 14,
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: 3.h,
            ),
            Row(
              children: [
                Expanded(
                  child: CustomStrokeBtn(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    title: "Cancel",
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: CustomButton(
                    onTap: _secondsRemaining == 0 ? widget.onDiscard : null,
                    isEnabled: _secondsRemaining == 0,
                    title: _secondsRemaining > 0
                        ? "Discard (${_secondsRemaining}s)"
                        : "Discard",
                    color: pinkColor,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
