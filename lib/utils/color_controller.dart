import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';

Color? clientRateHighlight(bool isClientDefaultRate, bool isClientRateChanged) {
  if (isClientDefaultRate == true) {
    return blueColor;
  }

  if (isClientRateChanged == true) {
    return pinkColor;
  }

  return null;
}

Color? contractorRateHighlight(
    bool isContractorDefaultRate, bool isContractorRateChanged) {
  if (isContractorDefaultRate == true) {
    return blueColor;
  }

  if (isContractorRateChanged == true) {
    return pinkColor;
  }

  return null;
}
