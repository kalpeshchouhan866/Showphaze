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

class PercentageInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Remove any existing percentage signs
    String newText = newValue.text.replaceAll('%', '').trim();

    // If the new text is empty, return a value with just the %
    if (newText.isEmpty) {
      return const TextEditingValue(
          text: '%', selection: TextSelection.collapsed(offset: 1));
    }

    // If the input is not a valid number, return the old value
    final num? value = num.tryParse(newText);
    if (value == null) {
      return oldValue;
    }

    // Format the new value based on whether it's an integer or a decimal
    String formattedValue =
        value is int ? value.toString() : value.toStringAsFixed(1);

    // Return the new value with the percentage sign
    formattedValue += '%';

    // Return the new value with the cursor positioned at the end
    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}
