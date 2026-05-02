import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/admin_model/one_on_one_notes.dart';
import 'package:showphaze/network/model/admin_model/position_notes_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/note_notification_position_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class NotesController extends GetxController {
  // Define your controller properties and methods here
  var isLoading = false.obs;
  var showResolved = false.obs;
  var visibleToClient = false.obs;
  var emailSentToAssigne = true.obs;
  Rx<UserModel> userModel = UserModel().obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxInt unreadNotesCount = 0.obs;
  RxInt newAssigneeNotesCount = 0.obs;
  ScrollController notesScrollController = ScrollController();
// List to hold notes
  final RxList<Notes> notesList = <Notes>[].obs;
  final RxList<NotesPosition> notesPosition = <NotesPosition>[].obs;
  final RxList<Sender> assignedUsersOfEvent = <Sender>[].obs;
  var oneToOneRoomMessages = <NotesMessages>[].obs;

  // Add new property to store position notes
  // final RxList<PositionNote> positionNotesList = <PositionNote>[].obs;

  TextEditingController contentController = TextEditingController();
  getUnreadNotesCount() {
    return unreadNotesCount.value =
        notesList.fold(0, (sum, note) => sum + (note.unreadMsgCount ?? 0));
  }

  getNewAssigneeNotesCount() {
    return newAssigneeNotesCount.value = notesList.fold(
        0, (sum, note) => sum + (note.newAssigneeNoteCount ?? 0));
  }
  // getNewAssigneeNotesCount() {
  //   return notesList
  //       .where((note) => (note.newAssigneeNoteCount ?? 0) > 0)
  //       .length;
  // }

  updateNewAssigneeNotesCount(String eventId, int count) {
    var note = notesList.firstWhere((note) => note.eventId == eventId,
        orElse: () => Notes(eventId: eventId));
    if (note.newAssigneeNoteCount != null) {
      note.newAssigneeNoteCount = count;
    } else {
      note.newAssigneeNoteCount = 0;
    }
    update();
  }

  // Method to get unread notes count based on eventId
  RxInt getUnreadNotesCountByEventId(String eventId) {
    return notesList
        .where((note) => note.eventId == eventId)
        .fold(0, (sum, note) => sum + (note.unreadMsgCount ?? 0))
        .obs;
  }

  // Method  to get assignee notes count based on eventId
  RxInt getAssigneeNotesCountByEventId(String eventId) {
    return notesList
        .where((note) => note.eventId == eventId)
        .fold(0, (sum, note) => sum + (note.newAssigneeNoteCount ?? 0))
        .obs;
  }

  void updateUnreadNotesCount() {
    unreadNotesCount.value = notesList.fold(
      0,
      (sum, note) => sum + (note.unreadMsgCount ?? 0),
    );

    update(); // If you're using GetX
  }

  void updateNewAssigneetNotesCount() {
    newAssigneeNotesCount.value = notesList.fold(
      0,
      (sum, note) => sum + (note.newAssigneeNoteCount ?? 0),
    );

    update(); // If you're using GetX
  }

  Future<void> hitGetAllNotesApi({bool? isLimitUse = true}) async {
    String url = '';

    try {
      // Validate pagination values
      if (isLimitUse == true) {
        final currentPage = page.value;
        final currentLimit = limit.value;

        if (currentPage == null || currentLimit == null) {
          throw Exception("Page or limit is not set properly.");
        }

        url =
            "${ApiUrls.getNotesNotifications}?page=$currentPage&limit=$currentLimit";
      } else {
        url = ApiUrls.getNotesNotifications;
      }

      // Optional loader
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          // CustomWidgets.showLoader(); // Uncomment if needed
        }
      });

      final value = await DioClient().get(url);

      CustomWidgets.hideLoader();

      if (value == null || value.data == null) {
        CustomWidgets.errorSnackBar(content: "No response from server.");
        return;
      }

      // Logging response for debugging
      debugPrint("API Response: ${value.data}");

      final response = ListResponse<Notes>.fromJson(
        value.data,
        (json) => Notes.fromJson(json),
      );

      if (response.success ?? false) {
        totalPages.value = response.meta?.totalPages ?? 0;
        if (page.value == 1) {
          notesList.clear();
        }
        notesList.addAll(response.data ?? []);
      } else {
        notesList.addAll(response.data ?? []);
      }

      unreadNotesCount.value =
          notesList.fold(0, (sum, note) => sum + (note.unreadMsgCount ?? 0));
      newAssigneeNotesCount.value = notesList.fold(
        0,
        (sum, note) => sum + (note.newAssigneeNoteCount ?? 0),
      );

      update();
    } catch (error) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (Get.isOverlaysOpen)
          Get.back(); // Avoid error if back() called without dialog
      });

      CustomWidgets.hideLoader();
      // CustomWidgets.errorSnackBar(content: error.toString());

      debugPrint("Error in hitGetAllNotesApi: $error");
    }
  }

  Future<List<NotesPosition>> getNotesPositions(
      {bool isLimitUse = true}) async {
    String url = '';
    if (isLimitUse == true) {
      final currentPage = page.value;
      final currentLimit = limit.value;

      if (currentPage == null || currentLimit == null) {
        throw Exception("Page or limit is not set properly.");
      }

      url =
          "${ApiUrls.getNotesPositions}?page=$currentPage&limit=$currentLimit";
    } else {
      url = ApiUrls.getNotesPositions;
    }

    try {
      final response = await DioClient().get(url);

      if (response != null && response.statusCode == 200) {
        final notesPositionsResponse =
            NotesPositionsResponse.fromJson(response.data);
        notesPosition.value = notesPositionsResponse.positions;
        return notesPositionsResponse.positions;
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to fetch positions");
        return [];
      }
    } catch (e) {
      debugPrint("Error in getNotesPositions: $e");
      CustomWidgets.errorSnackBar(content: e.toString());
      return [];
    }
  }

  hitGetAllNotesCountApi({bool? isLimitUse = true}) async {
    String url = '';
    if (isLimitUse!) {
      url =
          "${ApiUrls.getNotesUnreadCount}?page=${page.value}&limit=${limit.value}";
    } else {
      url = ApiUrls.getNotesUnreadCount;
    }

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (WidgetsBinding.instance.framesEnabled) {
        // CustomWidgets.showLoader();
      }
    });

    await DioClient().get(url).then((value) {
      // WidgetsBinding.instance.addPostFrameCallback((_) {
      // Get.back();
      // CustomWidgets.hideLoader();
      // });

      if (value != null) {
        var response = ListResponse<Notes>.fromJson(
          value.data,
          (json) => Notes.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = response.meta?.totalPages ?? 0;
          if (page.value == 1) {
            notesList.clear();
          }
          notesList.addAll(response.data ?? []);
        } else {
          notesList.addAll(response.data ?? []);
        }
        unreadNotesCount.value =
            notesList.fold(0, (sum, note) => sum + (note.unreadMsgCount ?? 0));
        newAssigneeNotesCount.value = notesList.fold(
          0,
          (sum, note) => sum + (note.newAssigneeNoteCount ?? 0),
        );

        update();
      } else {
        CustomWidgets.errorSnackBar(
            content: value?.data['message'] ?? "Something went wrong");
      }
    }).catchError((error) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        Get.back();
      });
      CustomWidgets.errorSnackBar(content: error.toString());
    });
  }

// Method to get assigned users of an event
// this method will be used to fetch the users assigned to a specific event
  hitGetAssignedUsersOfEventApi({required eventId}) async {
    String url = "${ApiUrls.getAssignedUsersOfEvent}?eventId=${eventId ?? ""}";

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (WidgetsBinding.instance.framesEnabled) {
        // CustomWidgets.showLoader();
      }
    });

    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();

      assignedUsersOfEvent.clear();
      if (value != null) {
        var response = ListResponse<Sender>.fromJson(
          value.data,
          (json) => Sender.fromJson(json),
        );
        if (response.success ?? false) {
          assignedUsersOfEvent.addAll(response.data ?? []);
        } else {
          assignedUsersOfEvent.addAll(response.data ?? []);
        }
        update();
      } else {
        CustomWidgets.errorSnackBar(
            content: value?.data['message'] ?? "Something went wrong");
      }
    }).catchError((error) {
      // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      //   Get.back();
      // });
      print("Error fetching assigned users: $error");
      // CustomWidgets.errorSnackBar(content: error.toString());
    });
  }

  getOneOnOneRooms({required eventId, bool? isResolved = false}) async {
    String url = '';
    if (isResolved == true) {
      url = "${ApiUrls.getOneOnOneRooms}?eventId=${eventId ?? ""}";
    } else {
      url =
          "${ApiUrls.getOneOnOneRooms}?eventId=${eventId ?? ""}&isResolved=$isResolved";
    }

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (WidgetsBinding.instance.framesEnabled) {
        // CustomWidgets.showLoader();
      }
    });

    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();

      oneToOneRoomMessages.clear();
      if (value != null) {
        var response = ListResponse<NotesMessages>.fromJson(
          value.data,
          (json) => NotesMessages.fromJson(json),
        );
        if (response.success ?? false) {
          oneToOneRoomMessages.addAll(
            (response.data ?? []).where((message) => message.content != null),
          );
        } else {
          oneToOneRoomMessages.addAll(
            (response.data ?? []).where((message) => message.content != null),
          );
        }
        oneToOneRoomMessages.refresh();
        update();
      } else {
        CustomWidgets.errorSnackBar(
            content: value?.data['message'] ?? "Something went wrong");
      }
    }).catchError((error) {
      // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      //   Get.back();
      // });
      CustomWidgets.errorSnackBar(content: error.toString());
    });
  }

  Future<void> loadMoreNotes() async {
    if (!isLoading.value && page.value < totalPages.value) {
      isLoading.value = true;
      page.value += 1;
      await hitGetAllNotesApi();
      if (userModel.value.userRole == "contractor") {
        await getNotesPositions();
      }

      isLoading.value = false;
    }
  }

  final RxList<Sender> selectedSenders = <Sender>[].obs;
  final RxList<Sender> searchResults = <Sender>[].obs;
  final RxInt currentSearchIndex = (-1).obs;

  // Mock search function (replace with actual API call or data source)
  Future<void> searchSenders(String query, int index) async {
    isLoading.value = true;
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock search results
    // final mockResults = [
    //   Sender(
    //       id: "1",
    //       fullName: "John Doe",
    //       profileImage: "john.jpg",
    //       userRole: UserRole.ADMIN),
    //   Sender(
    //       id: "2",
    //       fullName: "Jane Smith",
    //       profileImage: "jane.jpg",
    //       userRole: UserRole.CLIENT),
    //   Sender(
    //       id: "3",
    //       fullName: "Bob Johnson",
    //       profileImage: "bob.jpg",
    //       userRole: UserRole.COORDINATOR),
    //   Sender(
    //       id: "4",
    //       fullName: "Alice Brown",
    //       profileImage: "alice.jpg",
    //       userRole: UserRole.SUPER_ADMIN),
    // ];

    // Filter results based on query
    searchResults.value = assignedUsersOfEvent
        .where((sender) =>
            sender.fullName!.toLowerCase().contains(query.toLowerCase()))
        .toList();

    isLoading.value = false;
  }

  void clearSearch() {
    searchResults.clear();
  }

  // Future<void> hitGetPositionNotesApi({bool showLoader = true}) async {
  //   String url = ApiUrls.getNotesPositions;

  //   try {
  //     // Optional loader
  //     positionNotesList.clear();

  //     if (showLoader) {
  //       WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //         if (WidgetsBinding.instance.framesEnabled) {
  //           CustomWidgets.showLoader();
  //         }
  //       });
  //     }

  //     final value = await DioClient().get(url);

  //     if (showLoader) {
  //       CustomWidgets.hideLoader();
  //     }

  //     if (value == null || value.data == null) {
  //       CustomWidgets.errorSnackBar(content: "No response from server.");
  //       return;
  //     }

  //     // Logging response for debugging
  //     debugPrint("Position Notes API Response: ${value.data}");

  //     final response = PositionNotesResponse.fromJson(value.data);

  //     if (response.success ?? false) {
  //       positionNotesList.addAll(response.positions ?? []);
  //     } else {
  //       CustomWidgets.errorSnackBar(content: "Failed to fetch position notes");
  //     }

  //     update();
  //   } catch (error) {
  //     if (showLoader) {
  //       CustomWidgets.hideLoader();
  //     }
  //     debugPrint("Error in hitGetPositionNotesApi: $error");
  //     CustomWidgets.errorSnackBar(content: "Error fetching position notes");
  //   }
  // }

  // Method to get total unread position messages count
  int getTotalUnreadPositionMessages() {
    return notesPosition.fold(
        0, (sum, note) => sum + (note.unreadMsgCount ?? 0));
  }

  // Method to get total unread assigned position messages count
  int getTotalUnreadAssignedPositionMessages() {
    return notesPosition.fold(
        0, (sum, note) => sum + (note.unreadAssignMsgCount ?? 0));
  }

  void updateVisibility(String userRole) {
    if (userRole == "client") {
      visibleToClient.value = true;
    } else {
      visibleToClient.value = false;
    }
  }

  @override
  void onInit() {
    page.value = 1;
    limit.value = 10;
    notesScrollController.addListener(() {
      if (notesScrollController.position.pixels ==
          notesScrollController.position.maxScrollExtent) {
        userModel.value = Get.find<Storage>().restoreUserData();
        loadMoreNotes();
      }
    });
    super.onInit();
  }
}
