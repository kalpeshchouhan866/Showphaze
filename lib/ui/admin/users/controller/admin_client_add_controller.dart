import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/contact_info_model.dart';

class AdminClientAddController extends GetxController {
  var companiesList = <BusinessProfile>[].obs;
  var selectedCompany = BusinessProfile().obs;
  var providedCompany = BusinessProfile().obs;
  var usersList = <ContactInformationId>[].obs;
  var estimateProfiles = <Map<String, String>>[].obs;
  var depositInvoiceProfiles = <Map<String, String>>[].obs;
  var invoiceProfiles = <Map<String, String>>[].obs;
  var newClientEstimateProfiles = <Map<String, String>>[].obs;
  var newClientDepositInvoiceProfiles = <Map<String, String>>[].obs;
  var newClientInvoiceProfiles = <Map<String, String>>[].obs;
  var companyController = TextEditingController().obs;
  var companyAddressController = TextEditingController().obs;
  var coiAddressController = TextEditingController().obs;

  Future<void> getCompanies({String? search}) async {
    try {
      if (search == null || search.isEmpty) {
        search = "";
      }
      final response =
          await DioClient().get("${ApiUrls.getCompanies}?search=$search");
      final data = ListResponse<BusinessProfile>.fromJson(
        response?.data,
        (json) => BusinessProfile.fromJson(json),
      );
      if (data.success ?? false) {
        companiesList.value = data.data ?? [];
      }
    } catch (e) {
      debugPrint("Error in getCompanies ${e.toString()}");
    }
  }

  Future<void> getCompanyUsers(String businessProfileId) async {
    try {
      final response = await DioClient().get(
          "${ApiUrls.getCompanyUsers}?businessProfileId=$businessProfileId");
      final data = ListResponse<ContactInformationId>.fromJson(
        response?.data,
        (json) => ContactInformationId.fromJson(json),
      );
      if (data.success ?? false) {
        usersList.value = data.data ?? [];
      }
    } catch (e) {
      debugPrint("Error in getCompanies ${e.toString()}");
    }
  }
}
