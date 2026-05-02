import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/search_user_model.dart';

class AdminApprovedEventCoordinatorController extends GetxController {
  // Observable to track loading state
  var isLoading = true.obs;
  // Observable list to hold assigned users
  var assignedBy = <SearchUserModel>[].obs;

  hitGetAssignedByApi() async {
    try {
      await DioClient().get(ApiUrls.getAllUsers).then((value) async {
        isLoading.value = false;
        if (value != null) {
          if (value.data is List) {
            // Ensure the response is a List
            assignedBy.value = (value.data as List)
                .map((json) => SearchUserModel.fromJson(json))
                .toList();
            // log("Assigned Users: ${assignedBy.value}");
          } else {
            // log("Unexpected response format: ${value.data}");
            // CustomWidgets.errorSnackBar(content: "Invalid response format");
          }
        }
      });
    } catch (e) {

    }
  }
}
