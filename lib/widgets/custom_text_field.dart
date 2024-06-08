import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sizer/sizer.dart';

import 'colors.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField(
      {Key? key,
      required this.controller,
      this.hintText,
      this.fillColor,
      this.textCapitalization,
      this.maxLines,
      this.enabled = true,
      this.validator,
      this.textInputType,
      this.suffixIcon,
      this.prefixIcon,
      this.onTapSurfix,
      this.onChanged,
      this.onTap,
      this.focusNode,
      this.textAlign,
      this.textInputAction,
      this.onSumbit,
      this.inputFormatters,
      this.heading,
      this.maxLength,
      this.password,
      this.suffixPadding,
      this.underLine = false,
      this.surfixIconColor = Colors.white,
      this.isAddedSurfix = false,
      this.isDark = false,
      this.isDisableText = false,
      this.isMultiline = false,
      this.showOptional = false,
      this.contentPadding,
      this.height,
      this.borderRadius,
      this.expands,
      this.borderColor = Colors.white})
      : super(key: key);

  final double? height;
  final TextEditingController controller;
  final String? hintText;
  final Color? fillColor;
  final int? maxLines;
  final bool enabled;
  final String? Function(String?)? validator;
  final TextInputType? textInputType;
  final TextCapitalization? textCapitalization;
  final String? Function(String?)? onChanged;
  final FocusNode? focusNode;
  final TextAlign? textAlign;
  final String? suffixIcon;
  final String? prefixIcon;
  final Function()? onTapSurfix;
  final TextInputAction? textInputAction;
  final String? Function(String?)? onSumbit;
  final List<TextInputFormatter>? inputFormatters;
  final bool? password;
  final String? Function()? onTap;
  final String? heading;

  final int? maxLength;
  final EdgeInsetsGeometry? suffixPadding;
  final EdgeInsetsGeometry? contentPadding;

  final bool underLine;
  final bool isAddedSurfix;
  final bool isDark;
  final bool isDisableText;
  final bool isMultiline;
  final bool? expands;
  final bool showOptional;

  final Color surfixIconColor;
  final Color borderColor;

  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  heading ?? "",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                    fontSize: isTab() ? 10.sp : 12.sp,
                  ),
                ),
              ),
              Visibility(
                visible: showOptional,
                child: Text(
                  " (Optional)",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                    fontSize: isTab() ? 10.sp : 8.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        SizedBox(
          height: isTab()
              ? 8.h
              : height ?? (maxLines != null ? null : (underLine ? 4.5.h : 6.h)),
          child: TextFormField(
            controller: controller,
            obscureText: password ?? false,
            validator: validator,
            minLines: isMultiline ? 1 : maxLines,
            maxLines: isMultiline ? 4 : maxLines,
            onChanged: onChanged,
            focusNode: focusNode,
            expands: expands ?? false,
            autocorrect: false,
            enableSuggestions: false,
            textAlign: textAlign ?? TextAlign.start,
            textAlignVertical: TextAlignVertical.center,
            textCapitalization: textCapitalization ?? TextCapitalization.none,
            keyboardType: textInputType ?? TextInputType.text,
            textInputAction: textInputAction ?? TextInputAction.done,
            enabled: enabled,
            inputFormatters: inputFormatters,
            onFieldSubmitted: onSumbit,
            cursorColor: whiteColor,
            style: TextStyle(
              color: isDisableText ? whiteColor.withAlpha(90) : whiteColor,
              fontWeight: FontWeight.w500,
              fontSize: isTab() ? 8.sp : 12.sp,
            ),
            maxLength: maxLength,
            onTap: onTap,
            decoration: InputDecoration(
                counterText: "",
                contentPadding: contentPadding ??
                    (maxLines == 1
                        ? EdgeInsets.symmetric(
                            horizontal: underLine ? 0 : isTab() ? 20:12,
                            vertical: isTab() ? 20 : 0)
                        : isAddedSurfix
                            ?(isTab() ? EdgeInsets.symmetric(horizontal: 20): const EdgeInsets.fromLTRB(12, 0, 30, 0))
                            : EdgeInsets.symmetric(
                                horizontal: isTab() ? 20: 12,
                                vertical: maxLines != null
                                    ? isTab()
                                        ? 30
                                        : 10
                                    : isTab()
                                        ? 20
                                        : 0)),
                border: underLine
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : whiteColor)))
                    : OutlineInputBorder(
                        borderRadius: BorderRadius.circular(borderRadius ?? 5),
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : whiteColor))),
                enabledBorder: underLine
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : whiteColor)))
                    : OutlineInputBorder(
                        borderRadius: BorderRadius.circular(borderRadius ?? 5),
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : borderColor))),
                focusedBorder: underLine
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : whiteColor)))
                    : OutlineInputBorder(
                        borderRadius: BorderRadius.circular(borderRadius ?? 5),
                        borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor),
                        )),
                disabledBorder: underLine
                    ? UnderlineInputBorder(
                        borderSide: BorderSide(
                            color: fillColor ??
                                (isDark ? whiteColor : whiteColor)))
                    : OutlineInputBorder(
                        borderRadius: BorderRadius.circular(borderRadius ?? 5),
                        borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor),
                        )),
                hintText: hintText ?? "",
                hintStyle: TextStyle(
                  color: whiteColor.withAlpha(90),
                  fontWeight: FontWeight.w400,
                  fontSize: isTab() ? 8.sp : 12.sp,
                ),
                errorStyle: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                  fontSize: isTab() ? 8.sp : 10.sp,
                ),
                errorMaxLines: 3,
                fillColor: fillColor ?? Colors.transparent,
                filled: true,
                suffixIcon: suffixIcon != null
                    ? InkWell(
                        onTap: onTapSurfix,
                        child: Container(
                          height: 30,
                          width: 30,
                          padding: isTab()
                              ? EdgeInsets.all(5)
                              : (suffixPadding ?? EdgeInsets.all(12)),
                          child: Image(
                            image: AssetImage(suffixIcon ?? ""),
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
                prefixIcon: prefixIcon != null
                    ? Container(
                        height: 30,
                        width: 30,
                        padding: isTab()
                            ? EdgeInsets.all(5)
                            : const EdgeInsets.all(13),
                        child: Image(
                          image: AssetImage(prefixIcon ?? ""),
                          color: surfixIconColor,
                        ),
                      )
                    : null),
          ),
        ),
      ],
    );
  }
}
