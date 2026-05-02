import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import 'colors.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.fillColor,
    this.fontSize = 11,
    this.textCapitalization,
    this.maxLines,
    this.enabled = true,
    this.validator,
    this.textInputType,
    this.suffixIcon,
    this.suffixIconColor,
    this.prefixIcon,
    this.onEditingComplete,
    this.onTapSurfix,
    this.onChanged,
    this.onTap,
    this.focusNode,
    this.textAlign,
    this.textInputAction,
    this.onSumbit,
    this.inputFormatters,
    this.onTapDown,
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
    this.iscrossbtn = false,
    this.expands,
    this.readOnly = false,
    this.borderColor = Colors.white,
    this.textColor = Colors.white,
    this.prefixText = "",
    this.suffixText,
    this.initialValue,
    this.childWidget,
    this.suffixIcons, // Added for displaying chips or other widgets
    this.suffixHeadingWidget, // Add this line
    this.onClick,
    this.prefixTextColor,
    this.textAlignVertical,
    this.headingTrailing,
  });

  final double? height;
  final double? fontSize;
  final TextEditingController controller;
  final String? hintText;
  final Color? fillColor;
  final int? maxLines;
  final bool iscrossbtn;
  final Widget? childWidget; // Added to accept a child widget
  final bool enabled;
  final String? Function(String?)? validator;
  final TextInputType? textInputType;
  final TextCapitalization? textCapitalization;
  final String? Function(String?)? onChanged;
  final FocusNode? focusNode;
  final TextAlign? textAlign;
  final String? suffixIcon;
  final Color? suffixIconColor;
  final String? suffixText;
  final String? prefixIcon;
  final Widget? suffixIcons;
  final Function()? onTapSurfix;
  final TextInputAction? textInputAction;
  final String? Function(String?)? onSumbit;
  final Function()? onEditingComplete;
  final List<TextInputFormatter>? inputFormatters;
  final bool? password;
  final String? Function()? onTap;
  final String? heading;
  final bool readOnly;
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
  final Color textColor;
  final double? borderRadius;
  final String? initialValue;
  final String prefixText; // Added prefix text property
  final Widget? suffixHeadingWidget; // Add this line
  final VoidCallback? onClick;
  final Color? prefixTextColor;
  final TextAlignVertical? textAlignVertical;
  final Widget? headingTrailing;

  final Function(TapDownDetails)? onTapDown;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                heading ?? "",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                  fontSize: isTab() ? 10.sp : 12.sp,
                ),
              ),
              if (headingTrailing != null) headingTrailing!,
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
              const Expanded(child: SizedBox()),
              if (suffixHeadingWidget != null) suffixHeadingWidget!,
            ],
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        // if (childWidget != null)
        //   childWidget!, // Display the child widget (chips)

        SizedBox(
          height: isTab()
              ? 8.h
              : height ?? (maxLines != null ? null : (underLine ? 4.5.h : 6.h)),
          child: TextFormField(
            onEditingComplete: onEditingComplete,
            initialValue: initialValue,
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
            readOnly: readOnly,
            textAlign: textAlign ?? TextAlign.start,
            textAlignVertical:
                underLine ? TextAlignVertical.top : TextAlignVertical.center,
            textCapitalization: textCapitalization ?? TextCapitalization.none,
            keyboardType: textInputType ?? TextInputType.text,
            textInputAction: textInputAction ?? TextInputAction.done,
            enabled: enabled,
            inputFormatters: inputFormatters,
            onFieldSubmitted: onSumbit,
            cursorColor: whiteColor,
            style: TextStyle(
              color: isDisableText ? whiteColor.withAlpha(90) : textColor,
              fontWeight: FontWeight.w500,
              fontSize: isTab() ? 8.sp : fontSize?.sp,
            ),
            maxLength: maxLength,
            onTap: onClick ?? onTap,
            decoration: InputDecoration(
              counterText: "",
              contentPadding: contentPadding ??
                  (maxLines == 1
                      ? EdgeInsets.symmetric(
                          horizontal: underLine ? 0 : (isTab() ? 20 : 12),
                          vertical: underLine
                              ? 8.0
                              : (isTab() ? 20 : 0)) // Added vertical padding
                      : isAddedSurfix
                          ? (isTab()
                              ? const EdgeInsets.symmetric(horizontal: 20)
                              : const EdgeInsets.fromLTRB(12, 0, 30, 0))
                          : EdgeInsets.symmetric(
                              horizontal: isTab() ? 20 : 12,
                              vertical: maxLines != null
                                  ? (isTab() ? 30 : 10)
                                  : (isTab() ? 20 : 0))),
              border: underLine
                  ? UnderlineInputBorder(
                      borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor)))
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(borderRadius ?? 5),
                      borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor))),
              enabledBorder: underLine
                  ? UnderlineInputBorder(
                      borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor)))
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(borderRadius ?? 5),
                      borderSide: BorderSide(
                          color: fillColor ??
                              (isDark ? whiteColor : borderColor))),
              focusedBorder: underLine
                  ? UnderlineInputBorder(
                      borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor)))
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(borderRadius ?? 5),
                      borderSide: BorderSide(
                        color: fillColor ?? (isDark ? whiteColor : borderColor),
                      )),
              disabledBorder: underLine
                  ? UnderlineInputBorder(
                      borderSide: BorderSide(
                          color:
                              fillColor ?? (isDark ? whiteColor : whiteColor)))
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(borderRadius ?? 5),
                      borderSide: BorderSide(
                        color: fillColor ?? (isDark ? whiteColor : borderColor),
                      )),
              hintText: hintText ?? "",
              hintStyle: TextStyle(
                color: fillColor ?? whiteColor.withAlpha(90),
                fontWeight: FontWeight.w400,
                fontSize: isTab() ? 8.sp : 12.sp,
              ),
              prefixText: prefixText, // Adding the dollar sign prefix
              prefixStyle: TextStyle(
                color: prefixTextColor ??
                    (fillColor ??
                        whiteColor.withAlpha(
                            90)), // Falls back to original color if not specified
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
              suffixText: suffixText,
              suffixIcon:
                  (suffixIcons != null || suffixIcon != null || iscrossbtn)
                      ? ValueListenableBuilder<TextEditingValue>(
                          valueListenable: controller,
                          builder: (context, value, child) {
                            final suffixChildren = <Widget>[];

                            // 1. Add cross button FIRST if needed
                            if (iscrossbtn && value.text.isNotEmpty) {
                              suffixChildren.add(
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      color: surfixIconColor,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      controller.clear();
                                      onChanged?.call('');
                                    },
                                  ),
                                ),
                              );
                            }

                            // 2. Add existing suffix icon image
                            if (suffixIcon != null) {
                              suffixChildren.add(
                                Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: InkWell(
                                    onTapDown: onTapDown,
                                    onTap: onTapSurfix,
                                    child: Container(
                                      height: 24,
                                      width: 24,
                                      alignment: Alignment.center,
                                      child: Image.asset(
                                        suffixIcon!,
                                        color: suffixIconColor ?? Colors.white,
                                        width: 20,
                                        height: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }

                            // 3. Add custom suffixIcons if provided
                            if (suffixIcons != null) {
                              suffixChildren.add(suffixIcons!);
                            }

                            return suffixChildren.isNotEmpty
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: suffixChildren,
                                  )
                                : const SizedBox.shrink();
                          },
                        )
                      : null,
              prefixIcon: prefixIcon != null
                  ? Container(
                      height: 30,
                      width: 30,
                      padding: isTab()
                          ? const EdgeInsets.symmetric(horizontal: 6)
                          : const EdgeInsets.all(13),
                      child: Image(
                        image: AssetImage(prefixIcon ?? ""),
                        color: surfixIconColor,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
