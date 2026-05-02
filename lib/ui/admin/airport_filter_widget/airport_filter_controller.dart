import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AirportFilterController extends GetxController {
  var getAllairportsSearchList = <Airport>[].obs;
  var preferredSelectedAirport = <Airport>[].obs;
  var otherSelectedAirport = <Airport>[].obs;
  var airportRadius = 50.obs;
  var isSameAirport = false.obs;

  hitGetAllAirportsApi() async {
    // CustomWidgets.showLoader();
    try {
      
    
    await DioClient().get(ApiUrls.getAirports).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<Airport>.fromJson(
          value.data,
          (json) => Airport.fromJson(json),
        );
        if (response.success ?? false) {
          getAllairportsSearchList.clear();
          getAllairportsSearchList.addAll(response.data ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
    } catch (e) {
     debugPrint("Error fetching airports: $e"); 
    }
  }
}
