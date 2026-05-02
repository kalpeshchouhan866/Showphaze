import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminAirportController extends GetxController {
  List<Airport> allAirports = [];
  var getAllairportsSearchList = <Airport>[].obs;

  final RxList<Airport> airports = <Airport>[].obs;

  hitAddAirport(Map<String, dynamic> data) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    try {
      String url = ApiUrls.addAirport;
      Map<String, dynamic> map = {
        "airportName": data['airportName'],
        "cityName": data['city'],
        "stateName": data['state'],
        "airportCode": data['airportCode'],
        "location": data['location'],
        "airportCoordinates": {
          "lat": double.parse(data['latitude']),
          "long": double.parse(data['longitude'])
        },
        "city": data['city'],
        "state": data['state'],
        "airportLocation": {
          "coordinates": {
            "longitude": double.parse(data['latitude']),
            "latitude": double.parse(data['longitude'])
          },
          "location": data['location']
        }
      };
      // log(map);
      await DioClient().post(url, map).then((value) async {
        if (value != null && value.statusCode == 200) {
          Get.back();
          final response = SingleResponse<Airport>.fromJson(
              value.data, (json) => Airport.fromJson(json));
          addAirport(response.data!.toJson());

          CustomWidgets.successSnackBar(content: response.message ?? "");
          // await hitGetAllAirportsApi();
        } else {
          // log('Failed to add airports: ${value?.statusCode}');
          Get.back();
          // CustomWidgets.errorSnackBar(content: value?.data['message'] ?? "");
        }
      });
    } catch (e) {
      Get.back();
      // log('Error adding airports: $e');
      CustomWidgets.errorSnackBar(content: 'Error adding airport data');
    }
  }

  void addAirport(Map<String, dynamic> data) {
    airports.add(Airport(
      id: data["_id"],
      airportName: data['airportName'],
      airportCode: data['airportCode'],
      city: data['city'],
      state: data['state'],
      airportLocation: AirportLocation(
          location: data['airportLocation']['location'],
          coordinates: Coordinates(
            latitude: data['airportLocation']['coordinates']['latitude']
                    ?.toString() ??
                '0.0',
            longitude: data['airportLocation']['coordinates']['longitude']
                    ?.toString() ??
                '0.0',
          )),
      isDeleted: false,
      status: true,
    ));
  }

  ScrollController airportScroll = ScrollController();

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;

  hitGetAllAirportsApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = ApiUrls.getAirports;
    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    airports.clear();
    await DioClient().get(url).then((value) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.hideLoader();
      });

      if (value != null) {
        var response = ListResponse<Airport>.fromJson(
          value.data,
          (json) => Airport.fromJson(json),
        );
        if (response.success ?? false) {
          value.data['totalPages'] = totalPages.value;
          if (search == null) {
            if (page.value == 1) {
              airports.clear();
            }
            airports.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllairportsSearchList.clear();
            }
            getAllairportsSearchList.addAll(response.data ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> loadMoreAirports() async {
    if (!isLoadingMore.value && page.value <= totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllAirportsApi();
      isLoadingMore.value = false;
    }
  }

  // Update Airport API Call
  Future<void> hitUpdateAirport(String id, Map<String, dynamic> data) async {
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    CustomWidgets.showLoader();
    // });
    try {
      String url = '${ApiUrls.updateAirport}?id=$id';
      Map<String, dynamic> map = {
        "airportName": data['airportName'],
        "cityName": data['city'],
        "stateName": data['state'],
        "airportCode": data['airportCode'],
        "location": data['location'],
        "airportCoordinates": {
          "lat": double.parse(data['latitude']),
          "long": double.parse(data['longitude'])
        },
        "city": data['city'],
        "state": data['state'],
        "airportLocation": {
          "coordinates": {
            "longitude": double.parse(data['longitude']),
            "latitude": double.parse(data['latitude'])
          },
          "location": data['location']
        }
      };

      await DioClient().put(url, map).then((value) async {
        if (value != null && value.statusCode == 200) {
          Get.back();
          final response = SingleResponse<Airport>.fromJson(
            value.data,
            (json) => Airport.fromJson(json),
          );
          updateAirport(id, response.data!.toJson());
          CustomWidgets.successSnackBar(content: response.message ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: 'Failed to update airport');
        }
      });
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: 'Error updating airport: $e');
    }
  }

// Delete Airport API Call
  Future<void> hitDeleteAirport(String id) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomWidgets.showLoader();
    });
    try {
      String url = '${ApiUrls.deleteAirport}?id=$id';
      await DioClient().put(url, {}).then((value) async {
        if (value != null && value.statusCode == 200) {
          Get.back();
          deleteAirport(id);
          CustomWidgets.successSnackBar(content: value.data['message'] ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: 'Failed to delete airport');
        }
      });
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: 'Error deleting airport: $e');
    }
  }

// Toggle Airport Status API Call
  Future<void> hitToggleAirportStatus(String id) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomWidgets.showLoader();
    });
    try {
      String url = '${ApiUrls.updateAirportStatus}?id=$id';
      await DioClient().put(url, null).then((value) async {
        if (value != null && value.statusCode == 200) {
          Get.back();
          toggleAirportStatus(id);
          CustomWidgets.successSnackBar(content: value.data['message'] ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: 'Failed to toggle status');
        }
      });
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: 'Error toggling status: $e');
    }
  }

  void updateAirport(String id, Map<String, dynamic> data) {
    final index = airports.indexWhere((a) => a.id == id);
    if (index != -1) {
      airports[index] = Airport(
        id: id,
        airportName: data['airportName'] ?? airports[index].airportName,
        airportCode: data['airportCode'] ?? airports[index].airportCode,
        city: data['city'] ?? airports[index].city,
        state: data['state'] ?? airports[index].state,
        airportLocation: AirportLocation(
          location: data['airportLocation']['location'] ??
              airports[index].airportLocation?.location,
          coordinates: Coordinates(
            latitude: data['airportLocation']['coordinates']['latitude']
                    ?.toString() ??
                airports[index].airportLocation?.coordinates?.latitude,
            longitude: data['airportLocation']['coordinates']['longitude']
                    ?.toString() ??
                airports[index].airportLocation?.coordinates?.longitude,
          ),
        ),
        isDeleted: data['isDeleted'] ?? airports[index].isDeleted,
        status: data['status'] ?? airports[index].status,
      );
      airports.refresh(); // Notify listeners if using GetX
    }
  }

  void deleteAirport(String id) {
    airports.removeWhere((a) => a.id == id);
  }

  void toggleAirportStatus(String id) {
    final index = airports.indexWhere((a) => a.id == id);
    if (index != -1) {
      airports[index].status = !airports[index].status!;
      airports.refresh();
    }
  }

  void loadAirports() async {
    CustomWidgets.showLoader();
    try {
      final response =
          await DioClient().get(ApiUrls.getAllAirports).then((value) {
        CustomWidgets.hideLoader();

        if (value != null && value.statusCode == 200) {
          final airportModal = AirportModal.fromJson(value.data);
          allAirports = (airportModal.data ?? []).map((airport) {
            return Airport(
              id: airport.id,
              airportName: airport.airportName,
              city: airport.city,
              state: airport.state,
              airportCode: airport.airportCode,
              airportLocation: airport.airportLocation,
              isDeleted: airport.isDeleted,
              status: airport.status,
              createdAt: airport.createdAt,
              updatedAt: airport.updatedAt,
            );
          }).toList();
        } else {
          // Handle API error
          Get.back();

          // log('Failed to load airports: ${value?.statusCode}');
          CustomWidgets.errorSnackBar(content: 'Failed to load airports');
        }
      });
    } catch (e) {
      // Handle exceptions
      Get.back();
      // log('Error loading airports: $e');
      CustomWidgets.errorSnackBar(content: 'Error loading airport data');
    } finally {
      // You might want to update loading state here
      // isLoading.value = false;
    }
  }

  var getAllAirportsListSearchEnable = false.obs;

  @override
  void onInit() {
    airportScroll.addListener(() {
      if (getAllAirportsListSearchEnable.value != true) {
        if (airportScroll.position.pixels ==
            airportScroll.position.maxScrollExtent) {
          loadMoreAirports();
        }
      }
    });
    super.onInit();
  }
}
