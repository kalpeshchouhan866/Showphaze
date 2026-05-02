class ContractorComplianceHelper {
  static bool isContractorCompliant(dynamic model) {
    if (model == null) return true;

    // Use try-catch or explicit type checks because model can be various classes
    try {
      bool isPersonalInfo = model.isPersonalInformationAdded ?? false;
      String? workMarketId = model.workBookId as String?;
      bool isSmsConsent = model.smsPermissionStatus ?? false;
      bool isSmsConsentThroughSms = model.smsConsentStatusBySms ?? false;
      bool isAgreementAccepted = model.isAgreementAccepted ?? false;
      bool isRoleInformationAdded = model.isRoleInformationAdded ?? false;

      // WorkMarket ID only applies to 1099 and V.C. contractor types
      final String? contractorType =
          (model.contractorType as String?)?.toLowerCase();
      final bool showWorkMarketId =
          contractorType == '1099' || contractorType == 'v.c.';
      final bool workMarketIdOk = !showWorkMarketId ||
          (workMarketId != null && workMarketId.isNotEmpty);

      return isPersonalInfo &&
          isSmsConsent &&
          isSmsConsentThroughSms &&
          workMarketIdOk &&
          isAgreementAccepted &&
          isRoleInformationAdded;
    } catch (e) {
      // Catch any error (including NoSuchMethodError for missing fields on dynamic objects)
      // and assume compliant to avoid crashing the app.
      return true;
    }
  }
}
