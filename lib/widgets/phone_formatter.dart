import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.length > 12) {
      return oldValue;
    }

    final buffer = StringBuffer();
    var dashPositions = [2, 5];

    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if (dashPositions.contains(i) && i != text.length - 1) {
        buffer.write('-');
      }
    }

    final String newText = buffer.toString();
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }

  static String formattedPhoneNumber(String phone) {
    // Remove all non-digits
    phone = phone.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    var dashPositions = [2, 5];

    for (int i = 0; i < phone.length; i++) {
      buffer.write(phone[i]);
      if (dashPositions.contains(i) && i != phone.length - 1) {
        buffer.write('-');
      }
    }

    return buffer.toString();
  }
}
