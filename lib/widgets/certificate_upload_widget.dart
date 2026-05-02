import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CertificateUploadWidget extends StatelessWidget {
  const CertificateUploadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: pinkColor.withOpacity(0.5),
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        color: pinkColor.withOpacity(0.05),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Upload Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pinkColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_upload_outlined,
              color: pinkColor,
              size: 32,
            ),
          ),
          SizedBox(height: 1.5.h),
          // Primary text
          const CustomText(
            text: "Click to Select Files",
            textColor: pinkColor,
            textSize: 14,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 0.5.h),
          // Secondary text
          const CustomText(
            text: "Select up to 3 files",
            textColor: whiteColor,
            textSize: 11,
            fontWeight: FontWeight.w400,
          ),
          SizedBox(height: 0.3.h),
          // Format info
          CustomText(
            text: "Supported formats: PDF, JPEG",
            textColor: whiteColor.withOpacity(0.6),
            textSize: 10,
            fontWeight: FontWeight.w400,
          ),
        ],
      ),
    );
  }
}
