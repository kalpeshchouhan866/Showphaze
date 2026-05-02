import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_model/event.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SubmitUserAdmin extends GetxController {
  var getAllActiveCoordinatorsList = <UserData>[].obs;

  ///AdminUser
  var getAllAdminUsersList = <UserData>[].obs;
  var getAllAdminUserSearchList = <UserData>[].obs;
  var getAllAdminUsersListSearchEnable = false.obs;
  var getAllAdminFreelanceECList = <UserData>[].obs;
  var getAllAdminFreelanceECSearchList = <UserData>[].obs;
  var getAllAdminFreelanceECListSearchEnable = false.obs;
  var getAllFreelanceECModel = UserData().obs;

  var freelanceECCurrentPage = 1.obs;

  ScrollController freelanceECScroll = ScrollController();

  ScrollController coordinatorsScroll = ScrollController();
  ScrollController adminsScroll = ScrollController();
  ScrollController clientScroll = ScrollController();
  ScrollController deleteScroll = ScrollController();

  var adminsCurrentPage = 1.obs;
  var clientsCurrentPage = 1.obs;
  var coordinatorCurrentPage = 1.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;

  RxBool isLoadingMore =
      false.obs; // For managing loading state during pagination

  var getAllAdminUsersModel = UserData().obs;

  hitGetActiveCoordinatorsApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    String url = ApiUrls.getActiveCoordinators;
    url = search != null && search.isNotEmpty ? "$url?search=$search" : url;

    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllActiveCoordinatorsList.clear();
          getAllActiveCoordinatorsList.addAll(response.data ?? []);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Freelance EC
  hitGetAllFreelanceECApi({String? search}) async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });

      String url = ApiUrls.getAllFreelanceEC;
      url = search != null
          ? "$url?search=$search"
          : "$url?page=${page.value}&limit=${limit.value}";

      getAllAdminFreelanceECSearchList.clear();
      await DioClient().get(url).then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = ListResponse<UserData>.fromJson(
            value.data,
            (json) => UserData.fromJson(json),
          );
          if (response.success ?? false) {
            if (search == null) {
              totalPages.value = response.meta!.totalPages!;
              freelanceECCurrentPage.value = response.meta!.currentPage!;
              if (page.value == 1) {
                getAllAdminFreelanceECList.clear();
              }
              getAllAdminFreelanceECList.addAll(response.data ?? []);
            } else {
              if (page.value == 1) {
                getAllAdminFreelanceECSearchList.clear();
              }
              getAllAdminFreelanceECSearchList.addAll(response.data ?? []);
            }
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      print(e);
    }
  }

  Future<bool> hitUpdateFreelanceECApi({
    required String userId,
    required String fullName,
    required String email,
    required String mobile,
    required String createdBy,
  }) async {
    try {
      CustomWidgets.showLoader();

      var map = {
        "fullName": fullName,
        "email": CustomWidgets.sanitizeEmail(email),
        "mobile": mobile.replaceAll("-", "").trim(),
        "createdBy": createdBy,
      };

      final response = await DioClient().put(
        "${ApiUrls.updateFreelanceEC}?Id=$userId",
        map,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        var apiResponse = SingleResponse<UserData>.fromJson(
          response.data,
          (json) => UserData.fromJson(response.data['data']),
        );

        if (apiResponse.success ?? false) {
          CustomWidgets.successSnackBar(
            content: apiResponse.message ?? "Freelance EC updated successfully",
          );

          // Update the list with the new data
          final index = getAllAdminFreelanceECList.indexWhere(
            (user) => user.sId == userId,
          );
          if (index != -1) {
            getAllAdminFreelanceECList[index] = apiResponse.data!;
            getAllAdminFreelanceECList.refresh();
          }

          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: apiResponse.message ?? "Failed to update",
          );
          return false;
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to update");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
      return false;
    }
  }

  Future<bool> hitDeleteFreelanceECApi(String userId) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().patch(
        "${ApiUrls.deleteFreelanceEC}?Id=$userId",
        {}, // Empty body for PATCH request
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        var apiResponse = response.data;

        if (apiResponse['success'] ?? false) {
          CustomWidgets.successSnackBar(
            content:
                apiResponse['message'] ?? "Freelance EC deleted successfully",
          );

          // Remove from list using deletedUser id
          String deletedUserId = apiResponse['deletedUser'];
          getAllAdminFreelanceECList
              .removeWhere((user) => user.sId == deletedUserId);
          getAllAdminFreelanceECList.refresh();

          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: apiResponse['message'] ?? "Failed to delete",
          );
          return false;
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to delete");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
      return false;
    }
  }

  Future<bool> hitAddFreelanceECApi({
    required String fullName,
    required String email,
    required String mobile,
    required String createdBy,
    required String deviceToken,
  }) async {
    try {
      CustomWidgets.showLoader();

      var map = {
        "eventId": [],
        "fullName": fullName,
        "email": CustomWidgets.sanitizeEmail(email),
        "mobile": mobile.replaceAll("-", "").trim(),
        "userRole": "FreelanceEC",
        "isDeleted": false,
        "isActive": true,
        "isApproved": false,
        "createdBy": createdBy,
        "isTwoFactorAuthentication": false,
        "otpUsed": false,
        "deviceToken": [deviceToken],
        "smsPermissionStatus": true,
        "smsConsentStatusBySms": false,
        "smsOptedOut": false,
      };

      final response = await DioClient().post(
        ApiUrls.addFreelanceEC,
        map,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        var apiResponse = response.data;

        if (apiResponse['success'] ?? false) {
          CustomWidgets.successSnackBar(
            content:
                apiResponse['message'] ?? "Freelance EC added successfully",
          );

          // Refresh the list
          page.value = 1;
          await hitGetAllFreelanceECApi();

          return true;
        } else {
          CustomWidgets.errorSnackBar(
            content: apiResponse['message'] ?? "Failed to add Freelance EC",
          );
          return false;
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to add Freelance EC");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
      return false;
    }
  }

  // hitGetFreelanceECUser({dynamic Id = ''}) async {
  //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //     CustomWidgets.showLoader();
  //   });
  //   await DioClient().get("${ApiUrls.getAllFreelanceEC}/$Id").then((value) {
  //     CustomWidgets.hideLoader();
  //     if (value != null) {
  //       var response = SingleResponse<UserData>.fromJson(
  //         value.data,
  //         (json) => UserData.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         getAllFreelanceECModel.value = response.data ?? UserData();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }

  Future<void> loadMoreFreelanceEC() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllFreelanceECApi();
      isLoadingMore.value = false;
    }
  }

  hitGetAllAdminApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = ApiUrls.getAllAdminUsers;
    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    // if (search.isEmpty) {
    //   url = ApiUrls.getAllAdminUsers;
    // } else {
    //   url = "${ApiUrls.getAllAdminUsers}?search=$search";
    // }
    getAllAdminUserSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = response.meta!.totalPages!;
          adminsCurrentPage.value = response.meta?.currentPage ?? 0;
          if (search == null) {
            if (page.value == 1) {
              getAllAdminUsersList.clear();
            }
            getAllAdminUsersList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllAdminUserSearchList.clear();
            }
            getAllAdminUserSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetAdminUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.getAdminUser}/$Id").then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllAdminUsersModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Clients
  var getAllAdminClientList = <UserData>[].obs;
  var getAllAdminClientSearchList = <UserData>[].obs;
  var getAllAdminClientListSearchEnable = false.obs;
  var getAllClientsModel = UserData().obs;
  var isSearchLoading = false.obs; // Loading state for search operations

  hitGetAllClientApi({String? search}) async {
    // Only show default loader when NOT searching
    if (search == null) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
    } else {
      // Set search loading state to true when searching
      isSearchLoading.value = true;
    }

    String url = ApiUrls.getAllClientsV4;
    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    // if (search.isEmpty) {
    //   url = ApiUrls.getAllClients;
    // } else {
    //   url = "${ApiUrls.getAllClients}?search=$search";
    // }
    getAllAdminClientSearchList.clear();
    await DioClient().get(url).then((value) {
      // Hide loader based on whether it was a search or not
      if (search == null) {
        CustomWidgets.hideLoader();
      } else {
        isSearchLoading.value = false;
      }

      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          if (search == null) {
            totalPages.value = response.meta!.totalPages!;

            clientsCurrentPage.value = response.meta!.currentPage!;
            if (page.value == 1) {
              getAllAdminClientList.clear();
            }
            getAllAdminClientList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllAdminClientSearchList.clear();
            }
            getAllAdminClientSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetClientsUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.getClient}/$Id").then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllClientsModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Coordinators
  var getAllAdminCoordinatorsList = <UserData>[].obs;
  var getAllAdminCoordinatorsSearchList = <UserData>[].obs;
  var getAllAdminCoordinatorsListSearchEnable = false.obs;
  var getAllCoordinatorsModel = UserData().obs;

  var getAllEventList = <Event>[].obs;
  var eventId = "".obs;
  var eventIds = "".obs;

  hitGetAllCoordinatorsApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = ApiUrls.getAllCoordinators;
    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    // if (search.isEmpty) {
    //   url = ApiUrls.getAllCoordinators;
    // } else {
    //   url = "${ApiUrls.getAllCoordinators}?search=$search";
    // }
    getAllAdminCoordinatorsSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          if (search == null) {
            totalPages.value = response.meta!.totalPages!;
            coordinatorCurrentPage.value = response.meta!.currentPage!;
            if (page.value == 1) {
              getAllAdminCoordinatorsList.clear();
            }
            getAllAdminCoordinatorsList.addAll(response.data ?? []);
            eventIds.value = response.data?.first.createdBy ?? "";
          } else {
            if (page.value == 1) {
              getAllAdminCoordinatorsSearchList.clear();
            }
            getAllAdminCoordinatorsSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Deleted User
  var getAllAdminDeletedList = <UserData>[].obs;
  var getAllAdminDeletedSearchList = <UserData>[].obs;
  var getAllAdminDeletedUsersListSearchEnable = false.obs;

  hitGetAllDeletedUserApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = ApiUrls.getAllDeletedUsers;
    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    getAllAdminDeletedSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          // adminsCurrentPage.value = response.meta!.currentPage!;
          if (search == null) {
            totalPages.value = response.meta!.totalPages!;

            if (page.value == 1) {
              getAllAdminDeletedList.clear();
            }
            getAllAdminDeletedList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllAdminDeletedSearchList.clear();
            }
            getAllAdminDeletedSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitRecoverUserApi(String userId) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
        "${ApiUrls.recoverDeleteUser}?userId=$userId", {}).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
          String recoveredUserId = value.data['recoveredUser'];
          getAllAdminDeletedList
              .removeWhere((user) => user.sId == recoveredUserId);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<bool?> hitCheckDeletionEligibilityApi(String userId) async {
    CustomWidgets.showLoader();
    bool isEligible = false;
    await DioClient()
        .patch("${ApiUrls.checkDeletionEligibility}?userId=$userId", {}).then(
            (value) async {
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );

        if (response.success ?? false) {
          isEligible = value.data['isEligible'];
        } else {
          // CustomWidgets.errorSnackBar(content: response.message.toString());
          return null;
        }
      } else {
        // //CustomWidgets.errorSnackBar(content: "Something went wrong");
        return null;
      }
    });
    return isEligible;
  }

  Future<void> hitPermanentDeleteApi(String userId, String password) async {
    CustomWidgets.showLoader();
    await DioClient().patch("${ApiUrls.permanentDeleteUser}?userId=$userId",
        {"confirmationPassword": password}).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
          String deletedUserId = value.data['deletedUserId'];
          getAllAdminDeletedList
              .removeWhere((user) => user.sId == deletedUserId);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: value!.statusMessage!);
      }
    });
  }

  hitGetAllCoordinatorsApi1({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    String url = ApiUrls.getAllCoordinators;
    // url = search != null
    //     ? "$url?search=$search&page=${page.value}&limit=${limit.value}"
    //     : "$url?page=${page.value}&limit=${limit.value}";

    // if (search.isEmpty) {
    //   url = ApiUrls.getAllCoordinators;
    // } else {
    //   url = "${ApiUrls.getAllCoordinators}?search=$search";
    // }
    getAllAdminCoordinatorsSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          // totalPages.value = response.meta!.totalPages!;

          if (search == null) {
            if (page.value == 1) {
              getAllAdminCoordinatorsList.clear();
            }
            getAllAdminCoordinatorsList.addAll(response.data ?? []);
            eventIds.value = response.data?.first.createdBy ?? "";
          } else {
            if (page.value == 1) {
              getAllAdminCoordinatorsSearchList.clear();
            }
            getAllAdminCoordinatorsSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetCoordinatorsUser({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.getCoordinator}/$Id").then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllCoordinatorsModel.value = response.data ?? UserData();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> loadMoreAdmins() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllAdminApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreClients() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllClientApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreDeletedUser() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllDeletedUserApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreContractors() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllCoordinatorsApi();
      isLoadingMore.value = false;
    }
  }

  Future hitGetEventApi({hideLoader = false}) async {
    await DioClient()
        .get(
            "${ApiUrls.getAssignedEventsOfCoordinator}/${"66a286345c8cb0b66fa64156"}")
        .then((value) {
      if (value != null) {
        var response = ListResponse<Event>.fromJson(
          value.data,
          (json) => Event.fromJson(json),
        );
        if (response.success ?? false) {
          eventId.value = response.data?.first.id ?? "";
          getAllEventList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  @override
  void onClose() {
    coordinatorsScroll.dispose();
    adminsScroll.dispose();
    clientScroll.dispose();
    deleteScroll.dispose();
    freelanceECScroll.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    coordinatorsScroll.addListener(() {
      if (getAllAdminCoordinatorsListSearchEnable.value != true) {
        if (coordinatorsScroll.position.pixels ==
            coordinatorsScroll.position.maxScrollExtent) {
          loadMoreContractors();
        }
      }
    });
    adminsScroll.addListener(() {
      if (getAllAdminUsersListSearchEnable.value != true) {
        if (adminsScroll.position.pixels ==
            adminsScroll.position.maxScrollExtent) {
          loadMoreAdmins();
        }
      }
    });
    clientScroll.addListener(() {
      if (getAllAdminClientListSearchEnable.value != true) {
        if (clientScroll.position.pixels ==
            clientScroll.position.maxScrollExtent) {
          loadMoreClients();
        }
      }
    });
    deleteScroll.addListener(() {
      if (getAllAdminDeletedUsersListSearchEnable.value != true) {
        if (deleteScroll.position.pixels ==
            deleteScroll.position.maxScrollExtent) {
          loadMoreDeletedUser();
        }
      }
    });
    freelanceECScroll.addListener(() {
      if (getAllAdminFreelanceECListSearchEnable.value != true) {
        if (freelanceECScroll.position.pixels ==
            freelanceECScroll.position.maxScrollExtent) {
          loadMoreFreelanceEC();
        }
      }
    });
    super.onInit();
  }
}
