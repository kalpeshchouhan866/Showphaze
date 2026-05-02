import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/groupChatEvent.dart';
import 'package:showphaze/network/model/admin_model/groupChatRoom.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/message/controller/create_new_chat_controller.dart';
import 'package:showphaze/ui/admin/message/controller/message_controller.dart';
import 'package:showphaze/ui/admin/message/widgets/event_tile.dart';
import 'package:showphaze/ui/admin/message/widgets/expandable_particiapant_section.dart';
import 'package:showphaze/ui/admin/message/widgets/participant_tile.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

void showCustomDialog(BuildContext context) {
  final NewChatController newChatController = Get.put(NewChatController());
  final MessageController messageController = Get.put(MessageController());
  List<Participant> filteredParticipants = [];
  List<GroupchateventModel> filteredEvents = [];
  List<GroupchateventModel> preloadedEvents = [];
  String eventId = '';
  FocusNode searchFocusNode = FocusNode();
  FocusNode evetnFocuNode = FocusNode();
  String currentView = 'initial'; // Start with the initial view
  bool showDropdown = false;
  bool showEventDropDown = false;
  bool isSearchingEvent = false;
  bool isSearching = false;
  bool isSetName = false;
  TextEditingController memberSearchController = TextEditingController();
  TextEditingController eventSearchController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  Timer? debounceTimer;
  Timer? eventDebounceTimer;
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) {
      final UserModel user = Get.find<Storage>().restoreUserData();
      return StatefulBuilder(
        builder: (context, setState) {
          Widget buildEventList(List<GroupchateventModel> events) {
            return Container(
              height: 25.h,
              width: 95.w,
              decoration: BoxDecoration(
                color: blackColor.withOpacity(0.6),
                border: Border.all(color: pinkColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.builder(
                itemCount: events.length,
                itemBuilder: (context, index) {
                  GroupchateventModel event = events[index];
                  bool isSelectedEvent =
                      newChatController.isEventSelected(event.eventId);
                  bool isAlreadyCreated =
                      messageController.isGroupAlreadyCreated(event.eventId);

                  return buildEventTile(
                    event,
                    index,
                    isSelectedEvent,
                    isAlreadyCreated,
                    () {
                      setState(() {
                        isSetName = true;
                        showEventDropDown = false;
                        newChatController.selectEvent(event);
                        eventSearchController.text = event.eventName;
                        eventId = event.eventId;
                        isSetName = false;
                      });
                    },
                  );
                },
              ),
            );
          }

          List<GroupchateventModel> eventsToShow =
              newChatController.preloadedEvent.isNotEmpty &&
                      filteredEvents.isEmpty &&
                      isSearchingEvent != true &&
                      eventSearchController.text.isEmpty
                  ? newChatController.preloadedEvent
                  : filteredEvents;

          eventSearchController.addListener(() {
            if (!isSetName) {
              if (eventDebounceTimer?.isActive ?? false) {
                eventDebounceTimer!.cancel();
              }
              eventDebounceTimer = Timer(const Duration(milliseconds: 300), () {
                String eventSearchTerm = eventSearchController.text.trim();

                setState(() {
                  filteredEvents = [];
                  showEventDropDown = false;
                  isSearchingEvent = eventSearchTerm.isNotEmpty;
                });

                if (eventSearchTerm.isNotEmpty) {
                  newChatController
                      .fetchEvents(search: eventSearchTerm)
                      .then((_) {
                    setState(() {
                      filteredEvents = newChatController.events
                          .where((event) => event.eventName
                              .toLowerCase()
                              .contains(eventSearchTerm.toLowerCase()))
                          .toList();
                      showEventDropDown = filteredEvents.isNotEmpty;
                      isSearchingEvent = false;
                    });
                  });
                } else {
                  setState(() {
                    filteredEvents = [];
                    showEventDropDown = false;
                    isSearchingEvent = false;
                  });
                }
              });
            }
          });

          memberSearchController.addListener(() {
            if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();
            debounceTimer = Timer(const Duration(milliseconds: 300), () {
              String searchTerm = memberSearchController.text.trim();

              setState(() {
                filteredParticipants = [];
                showDropdown = false;
                isSearching = searchTerm.isNotEmpty;
              });

              if (searchTerm.isNotEmpty) {
                newChatController.fetchParticipants(searchTerm).then((_) {
                  setState(() {
                    filteredParticipants = newChatController.participants
                        .where((participant) => participant.name!
                            .toLowerCase()
                            .contains(searchTerm.toLowerCase()))
                        .toList();
                    showDropdown = filteredParticipants.isNotEmpty;
                    isSearching = false;
                  });
                });
              } else {
                setState(() {
                  filteredParticipants = [];
                  showDropdown = false;
                  isSearching = false;
                });
              }
            });
          });

          searchFocusNode.addListener(() {
            if (!searchFocusNode.hasFocus) {
              setState(() {
                showDropdown = false;
              });
            }
          });

          evetnFocuNode.addListener(() {
            if (!evetnFocuNode.hasFocus) {
              setState(() {
                showEventDropDown = false;
              });
            }
          });

          Widget content;
          if (currentView == 'initial') {
            content = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Create New Group",
                  style: TextStyle(fontSize: 22, color: Colors.white),
                ),
                const SizedBox(height: 16),
                if (user.userRole != "coordinator")
                  CustomButton(
                    onTap: () {
                      setState(() {
                        currentView = 'customGroup';
                      });
                    },
                    color: Colors.grey,
                    title: "Create Custom Group",
                  ),
                if (user.userRole != "coordinator") const SizedBox(height: 16),
                if (user.userRole != "coordinator")
                  const Text(
                    "OR",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                if (user.userRole != "coordinator") const SizedBox(height: 16),
                CustomButton(
                  onTap: () {
                    // Implement Create Event Group functionality
                    setState(() {
                      currentView = 'eventGroup';
                    });
                  },
                  color: Colors.grey,
                  title: "Create Event Group",
                ),
              ],
            );
          } else if (currentView == 'customGroup') {
            content = Column(
              children: [
                const Text(
                  "Create Custom Group",
                  style: TextStyle(fontSize: 22, color: Colors.white),
                ),
                const SizedBox(height: 16),
                if (user.userRole != "coordinator")
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: CustomButton(
                      onTap: () {
                        setState(() {
                          currentView = 'initial';
                          newChatController.addedParticipants.clear();
                          newChatController.selectedParticipantIds.clear();
                        });
                      },
                      color: Colors.grey,
                      title: "Change Group Type",
                    ),
                  ),
                const SizedBox(height: 16),
                CustomTextField(
                  underLine: false,
                  hintText: "Enter group name",
                  controller: nameController,
                  borderColor: pinkColor,
                  prefixIcon: "assets/images/ic_adminuser.png",
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  underLine: false,
                  hintText: "Add New Members",
                  controller: memberSearchController,
                  borderColor: pinkColor,
                  prefixIcon: "assets/images/ic_search.png",
                  focusNode: searchFocusNode,
                ),
                const SizedBox(height: 16),
                if (showDropdown && filteredParticipants.isNotEmpty)
                  Container(
                    height: 25.h,
                    width: 95.w,
                    decoration: BoxDecoration(
                      color: blackColor.withOpacity(0.6),
                      border: Border.all(color: pinkColor, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView.builder(
                      itemCount: filteredParticipants.length,
                      itemBuilder: (context, index) {
                        Participant participant = filteredParticipants[index];
                        bool isSelected = newChatController
                            .isParticipantSelected(participant.userId!);

                        return buildParticipantTile(
                          filteredParticipants[index],
                          index,
                          isSelected,
                          () {
                            setState(() {
                              newChatController.toggleParticipantSelection(
                                  participant.userId!);
                            });
                          },
                        );
                      },
                    ),
                  ),
                if (isSearching)
                  Container(
                    height: 5.h,
                    width: 95.h,
                    decoration: BoxDecoration(
                        color: blackColor.withOpacity(0.6),
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: pinkColor,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                // Dynamic expandable sections based on roles
                buildExpandableParticipantsSection(setState),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        isElevation: 2.0,
                        onTap: () {
                          Navigator.of(context).pop(); // Close dialog
                        },
                        color: blackColor,
                        title: "Close",
                      ),
                    ),
                    const SizedBox(
                        width:
                            8), // Add some space between the buttons if needed
                    Expanded(
                      child: CustomButton(
                        onTap: () async {
                          if (nameController.text.isEmpty) {
                            CustomWidgets.errorSnackBar(
                                content: "Please Enter Group Name");
                          } else if (filteredParticipants.isEmpty) {
                            CustomWidgets.errorSnackBar(
                                content: "Please Add Atleast One Member");
                          } else {
                            String groupName = nameController.text.trim();
                            List<Participant> selectedParticipants =
                                newChatController.addedParticipants;

                            // Prepare the JSON data
                            Map<String, dynamic> eventData = {
                              "groupName": groupName,
                              "chatStatus": "active",
                              "participants":
                                  selectedParticipants.map((participant) {
                                return {
                                  "userId": participant.userId,
                                  "name": participant.name,
                                  "email": participant.email,
                                  "userRole": participant.userRole,
                                };
                              }).toList(),
                            };
                            // log(eventData);
                            newChatController.createGroupChat(eventData);
                            Get.back();
                          } // Close dialog
                        },
                        color: pinkColor,
                        title: "Create And Close",
                      ),
                    ),
                  ],
                )
              ],
            );
            //EVENT GROUP
          } else {
            content = Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const Text(
                      "Create Event Group",
                      style: TextStyle(fontSize: 22, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    if (user.userRole != "coordinator")
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 50),
                        child: CustomButton(
                          onTap: () {
                            setState(() {
                              currentView = 'initial';
                              newChatController.addedParticipants.clear();
                              newChatController.selectedParticipantIds.clear();
                            });

                            // Implement change group type functionality
                          },
                          color: Colors.grey,
                          title: "Change Group Type",
                        ),
                      ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      maxLines: 1,
                      underLine: false,
                      hintText: "Select events or select a pre-loaded events",
                      controller: eventSearchController,
                      onTap: () {
                        if (newChatController.preloadedEvent.isEmpty) {
                          setState(() {
                            isSearchingEvent = true;
                          });
                          newChatController.fetchPreloadedEvents().then((_) {
                            setState(() {
                              preloadedEvents = newChatController.events;
                              showEventDropDown = preloadedEvents.isNotEmpty;
                              isSearchingEvent = false;
                            });
                          });
                          // newChatController.fetchPreloadedEvents();
                        }
                        return null;
                      },
                      focusNode: evetnFocuNode,
                      borderColor: pinkColor,
                      prefixIcon: "assets/images/ic_adminuser.png",
                    ),
                    const SizedBox(height: 16),
                    if (eventsToShow.isNotEmpty && evetnFocuNode.hasFocus)
                      buildEventList(eventsToShow),
                    if (isSearchingEvent)
                      Container(
                        height: 8.h,
                        width: 95.h,
                        decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: pinkColor,
                          ),
                        ),
                      ),
                    CustomTextField(
                      underLine: false,
                      hintText: "Add New Members",
                      controller: memberSearchController,
                      borderColor: pinkColor,
                      prefixIcon: "assets/images/ic_search.png",
                      focusNode: searchFocusNode,
                    ),
                    const SizedBox(height: 16),
                    if (showDropdown && filteredParticipants.isNotEmpty)
                      Container(
                        height: 25.h,
                        width: 95.w,
                        decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListView.builder(
                          itemCount: filteredParticipants.length,
                          itemBuilder: (context, index) {
                            Participant participant =
                                filteredParticipants[index];
                            bool isSelected = newChatController
                                .isParticipantSelected(participant.userId!);

                            return buildParticipantTile(
                              filteredParticipants[index],
                              index,
                              isSelected,
                              () {
                                setState(() {
                                  newChatController.toggleParticipantSelection(
                                      participant.userId!);
                                });
                              },
                            );
                          },
                        ),
                      ),
                    if (isSearching)
                      Container(
                        height: 8.h,
                        width: 95.h,
                        decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: pinkColor,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    // Dynamic expandable sections based on roles
                    buildExpandableParticipantsSection(setState),
                    const SizedBox(height: 16),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomStrokeBtn(
                        isElevation: 2.0,
                        onTap: () {
                          Get.back();
                        },
                        title: "Close",
                      ),
                    ),
                    const SizedBox(
                        width:
                            8), // Add some space between the buttons if needed
                    Expanded(
                      child: CustomButton(
                        onTap: () async {
                          if (eventSearchController.text.isEmpty) {
                            CustomWidgets.errorSnackBar(
                                content: "Please Select An Event");
                          } else {
                            String groupName = nameController.text.trim();
                            List<Participant> selectedParticipants =
                                newChatController.addedParticipants;

                            // Prepare the JSON data
                            Map<String, dynamic> eventData = {
                              "eventId": eventId,
                              "eventName": eventSearchController.text,
                              "chatStatus": "active",
                              "participants":
                                  selectedParticipants.map((participant) {
                                return {
                                  "userId": participant.userId,
                                  "name": participant.name,
                                  "email": participant.email,
                                  "userRole": participant.userRole,
                                };
                              }).toList(),
                            };

                            newChatController.createGroupChat(eventData);

                            Get.back();
                          }
                        },
                        color: pinkColor,
                        title: "Create And Close",
                      ),
                    ),
                  ],
                )
              ],
            );
          }

          return AlertDialog(
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            content: SingleChildScrollView(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: pinkColor, width: 2.0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  width: double.infinity,
                  // height: MediaQuery.of(context).size.height * 0.75,
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        content,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
