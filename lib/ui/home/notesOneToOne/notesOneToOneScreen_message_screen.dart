import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_search_input.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class NotesOneToOneScreen extends StatefulWidget {
  const NotesOneToOneScreen({super.key});

  @override
  State<NotesOneToOneScreen> createState() => _NotesOneToOneScreenState();
}

class _NotesOneToOneScreenState extends State<NotesOneToOneScreen> {
  bool visibleToClient = false;
  String eventId = "eventId"; // Replace with actual event ID if needed
  String roomId = "roomId"; // Replace with actual event ID if needed
  String timeZone = "timeZone"; // Replace with actual event Timezone if needed
  // NotesController();
  late NotesMessageController notesMessageController;
  late NotesController notesController;
  UserModel _userModel = UserModel();

  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<Sender> _filteredUsers = [];
  String _currentMentionQuery = '';
  int _mentionStartPosition = -1;

  @override
  void initState() {
    eventId = Get.arguments['eventId'] ??
        ""; // Get eventId from arguments or use a default
    roomId = Get.arguments['roomId'];
    timeZone = Get.arguments['timeZone'];
    _userModel = Get.find<Storage>().restoreUserData();

    notesController = Get.arguments['controller'];
    notesMessageController = Get.arguments['notesMessageController'];
    notesController.oneToOneRoomMessages.clear();
    notesController.getOneOnOneRooms(eventId: eventId, isResolved: false);
    notesController.hitGetAssignedUsersOfEventApi(eventId: eventId);

    // Setup socket for real-time updates
    final userId = Get.find<Storage>().restoreUserData().id ?? "";
    // notesMessageController.setup(userId);
    notesMessageController.joinNotesRoom([roomId], eventId);
    if (roomId.isNotEmpty) {
      notesMessageController.updateChatStatus(roomId: roomId);
    }
    // notesMessageController.triggerNoteNotifications();

    notesController.oneToOneRoomMessages.listen((messages) {
      _scrollToBottom();
    });
    notesController.updateVisibility(_userModel.userRole ?? "");
    notesController.emailSentToAssigne(true);
    notesController.contentController.addListener(_onTextChanged);
    super.initState();
  }

  @override
  void dispose() {
    // Add these lines
    _removeOverlay();
    notesController.contentController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final text = notesController.contentController.text;
    final selection = notesController.contentController.selection;


    if (selection.baseOffset == -1) return;

    // Find the last @ before cursor
    int atPosition = -1;
    for (int i = selection.baseOffset - 1; i >= 0; i--) {
      if (text[i] == '@') {
        atPosition = i;
        break;
      } else if (text[i] == ' ' || text[i] == '\n') {
        break;
      }
    }

    if (atPosition != -1) {
      // Extract the query after @
      final query = text.substring(atPosition + 1, selection.baseOffset);

      // Only show mentions if query doesn't contain space or newline
      if (!query.contains(' ') && !query.contains('\n')) {
        _mentionStartPosition = atPosition;
        _currentMentionQuery = query;
        _filterUsers(query);
        _showMentionOverlay();
        return;
      }
    }

    // Hide overlay if no valid mention found
    _hideMentionOverlay();
  }

  void _filterUsers(String query) {

    setState(() {
      List<Sender> availableUsers = notesController.assignedUsersOfEvent;

      // Filter out Client users if "visible to client" is off
      if (!notesController.visibleToClient.value) {
        availableUsers = availableUsers
            .where((user) => user.userRole != UserRole.CLIENT)
            .toList();
      }

      if (query.isEmpty) {
        // Show all available users when no query
        _filteredUsers = availableUsers.toList();
      } else {
        // Filter based on query and show all matching results
        _filteredUsers = availableUsers
            .where((user) =>
                user.fullName?.toLowerCase().contains(query.toLowerCase()) ??
                false)
            .toList();
      }
    });

    _filteredUsers.forEach(
        (user) => print("User: ${user.fullName} - Role: ${user.userRole}"));
  }

  void _showMentionOverlay() {

    if (_overlayEntry != null) {
      _removeOverlay();
    }

    if (_filteredUsers.isEmpty) {
      return;
    }

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 32,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, -200), // Position above the text field
          child: Material(
            elevation: 8,
            color: blackColor,
            borderRadius: BorderRadius.circular(8),
            child: Obx(() => Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: pinkColor, width: 1),
                  ),
                  child: notesController.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(color: pinkColor),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.grey[300],
                                backgroundImage: user.profileImage != null
                                    ? CachedNetworkImageProvider(
                                        user.profileImage!)
                                    : null,
                                child: user.profileImage == null
                                    ? Text(
                                        user.fullName?.isNotEmpty == true
                                            ? user.fullName![0].toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                              title: Text(
                                user.fullName ?? 'Unknown',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                _getUserRoleDisplay(user.userRole),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              onTap: () => _selectMentionAsChip(user),
                            );
                          },
                        ),
                )),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideMentionOverlay() {
    _removeOverlay();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _selectMention(Sender user) {
    final controller = notesController.contentController;
    final text = controller.text;
    final selection = controller.selection;

    // Replace the @query with @username
    final beforeMention = text.substring(0, _mentionStartPosition);
    final afterMention = text.substring(selection.baseOffset);
    final mentionText = '@${user.fullName} ';

    final newText = beforeMention + mentionText + afterMention;
    final newCursorPosition = beforeMention.length + mentionText.length;

    controller.text = newText;
    controller.selection = TextSelection.collapsed(offset: newCursorPosition);

    // Add user to selected senders if not already added
    if (!notesController.selectedSenders.any((s) => s.id == user.id)) {
      notesController.selectedSenders.add(user);
    }

    _hideMentionOverlay();
  }

  String _getUserRoleDisplay(UserRole? userRole) {
    switch (userRole) {
      case UserRole.ADMIN:
        return 'Admin';
      case UserRole.CLIENT:
        return 'Client';
      case UserRole.SUPER_ADMIN:
        return 'Super Admin';
      case UserRole.COORDINATOR:
        return 'Coordinator';
      case UserRole.CONTRACTOR:
        return 'Contractor';
      default:
        return 'N/A';
    }
  }

  void _scrollToBottom() {
    if (notesMessageController.notesMessageController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        notesMessageController.notesMessageController.animateTo(
          notesMessageController
              .notesMessageController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  Widget _buildSelectedUsersChips() {
    return Obx(() {
      if (notesController.selectedSenders.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: pinkColor.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ASSIGNED TO:',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: notesController.selectedSenders.map((user) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: pinkColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundColor: Colors.white,
                        backgroundImage: user.profileImage != null
                            ? CachedNetworkImageProvider(user.profileImage!)
                            : null,
                        child: user.profileImage == null
                            ? Text(
                                user.fullName?.isNotEmpty == true
                                    ? user.fullName![0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        user.fullName ?? 'Unknown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          notesController.selectedSenders.remove(user);
                        },
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CustomText(
                  text: 'Send Email',
                  textColor: whiteColor,
                  fontWeight: FontWeight.w600,
                  textSize: 10,
                ),
                Obx(
                  () => Transform.scale(
                    scale: 1.5,
                    child: Checkbox(
                      value: notesController.emailSentToAssigne.value,
                      onChanged: (value) {
                        notesController.emailSentToAssigne.value =
                            value ?? false;
                      },
                      activeColor: pinkColor,
                      side: const BorderSide(
                        color: pinkColor,
                      ),
                      checkColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // final List<Map<String, String>> comments = [
  //   {'user': 'Shabaz Malik', 'role': 'superAdmin', 'comment': 'hi'},
  //   {'user': 'Shabaz Malik', 'role': 'superAdmin', 'comment': 'hello'},
  //   {'user': 'Shabaz Malik', 'role': 'superAdmin', 'comment': 'Helli'},
  //   {'user': 'Shabaz Malik', 'role': 'superAdmin', 'comment': 'test'},
  // ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF000000), // Black
              Color(0xFF370F5A), // Dark purple (rgb(55, 15, 90))
            ],
            transform: GradientRotation(
                140.6 * 3.14159 / 180), // Convert degrees to radians
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF000000),
              offset: Offset(0, 0),
              blurRadius: 60,
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Color(0xFF000000),
              offset: Offset(0, 0),
              blurRadius: 200,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ALL COMMENTS',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      const Text(
                        'SHOW RESOLVED',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => Switch(
                          value: notesController.showResolved.value,
                          onChanged: (value) {
                            notesController.showResolved.value = value;
                            if (value) {
                              notesController
                                  .getOneOnOneRooms(
                                      eventId: eventId, isResolved: value)
                                  .then((value) {
                                notesMessageController
                                    .joinNotesRoom([roomId], eventId ?? "");
                              });
                            } else {
                              notesController.getOneOnOneRooms(
                                  eventId: eventId, isResolved: value);
                            }
                          },
                          activeColor: pinkColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  final roleEnum = userRoleValues.map[_userModel.userRole];
                  final isClient = roleEnum == UserRole.CLIENT; // enum check

                  final filteredMessages = isClient
                      ? notesController.oneToOneRoomMessages
                          .where((m) =>
                              m.isVisibleToClient ?? false) // handles null
                          .toList()
                      : notesController.oneToOneRoomMessages;
                  return ListView.builder(
                    itemCount: filteredMessages.length,
                    controller: notesMessageController.notesMessageController,
                    itemBuilder: (context, index) {
                      final comments = filteredMessages[index];

                      // Define role and sender access condition
                      final roleEnum = userRoleValues.map[_userModel.userRole];

                      final canResolve = roleEnum == UserRole.SUPER_ADMIN ||
                          ([
                                UserRole.CONTRACTOR,
                                UserRole.CLIENT,
                                UserRole.COORDINATOR,
                                // UserRole.ADMIN,
                              ].contains(roleEnum) &&
                              _userModel.id == comments.sender?.id);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: IntrinsicWidth(
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.white,
                                    backgroundImage: comments
                                                .sender?.profileImage !=
                                            null
                                        ? CachedNetworkImageProvider(
                                            comments.sender?.profileImage ?? "")
                                        : null,
                                    child: comments.sender?.profileImage == null
                                        ? const Icon(Icons.person,
                                            color: Colors.grey)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    comments.sender?.fullName ??
                                                        "",
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          comments.sender
                                                                      ?.userRole ==
                                                                  UserRole.ADMIN
                                                              ? 'Admin'
                                                              : comments.sender
                                                                          ?.userRole ==
                                                                      UserRole
                                                                          .CLIENT
                                                                  ? 'Client'
                                                                  : comments.sender
                                                                              ?.userRole ==
                                                                          UserRole
                                                                              .SUPER_ADMIN
                                                                      ? 'Super Admin'
                                                                      : comments.sender?.userRole ==
                                                                              UserRole.COORDINATOR
                                                                          ? 'Coordinator'
                                                                          : comments.sender?.userRole == UserRole.CONTRACTOR
                                                                              ? 'Contractor'
                                                                              : "N/A",
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Text(
                                                          "[${CustomWidgets.utcDateAndTimeToLocal(comments.notePostedAt ?? "", "hh:mm a, dd/MM/yy")}]",
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 0.5.h),
                                        Text(
                                          comments.content ?? "",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        if (comments.assignees?.isNotEmpty ??
                                            false)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: greenColor,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: CustomText(
                                              text:
                                                  "Assigned to ${comments.assignees?[0].fullName ?? ""}",
                                              textSize: 9,
                                              textColor: blackColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        else
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                        SizedBox(height: 0.5.h),
                                        Wrap(
                                          spacing: 2.w,
                                          alignment: WrapAlignment.end,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.end,
                                          children: [
                                            if (comments.isVisibleToClient ==
                                                true)
                                              Icon(
                                                Icons.visibility_outlined,
                                                color: Colors.white70,
                                                size: 4.w,
                                              )
                                            else
                                              Icon(
                                                Icons.visibility_off_outlined,
                                                color: Colors.white70,
                                                size: 4.w,
                                              ),
                                            if (comments.emailSentToAssignee ==
                                                true)
                                              Icon(
                                                Icons.email_outlined,
                                                color: Colors.white70,
                                                size: 4.w,
                                              ),
                                            if (comments.isResolved == true)
                                              Icon(
                                                Icons.check_circle,
                                                color: pinkColor,
                                                size: 4.w,
                                              )
                                            else if (canResolve)
                                              InkWell(
                                                onTap: () async {
                                                  final token =
                                                      Get.find<Storage>()
                                                          .getValue(ConstantKeys
                                                              .userToken);
                                                  await notesMessageController
                                                      .markNoteResolve(
                                                    notesId: [
                                                      comments.id ?? ""
                                                    ],
                                                    userToken: token,
                                                    roomId:
                                                        comments.chatId ?? "",
                                                    eventId: eventId ?? "",
                                                  );
                                                  await notesController
                                                      .getOneOnOneRooms(
                                                    eventId: eventId,
                                                    isResolved: notesController
                                                        .showResolved.value,
                                                  );
                                                },
                                                child: Icon(
                                                  Icons.check_circle_outline,
                                                  color: Colors.white70,
                                                  size: 4.w,
                                                ),
                                              )
                                            else
                                              Icon(
                                                Icons.check_circle_outline,
                                                color: Colors.grey,
                                                size: 4.w,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(
                                color: pinkColor,
                                thickness: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              const Text(
                'ADD A COMMENT',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              _buildSelectedUsersChips(), // Add the chips here
              CompositedTransformTarget(
                link: _layerLink,
                child: CustomTextField(
                  controller: notesController.contentController,
                  hintText: 'Type here... (use @ to mention users)',
                  isMultiline: true,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: (_userModel.userRole != "client")
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  if (_userModel.userRole != "client")
                    Row(
                      children: [
                        const Text(
                          'VISIBLE TO CLIENT',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Obx(
                          () => Switch(
                            value: notesController.visibleToClient
                                .value, // Use the controller's value
                            onChanged: (value) {
                              notesController.visibleToClient.value = value;
                            },
                            activeColor: pinkColor,
                            inactiveThumbColor: Colors.grey,
                            inactiveTrackColor: Colors.grey.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  Row(
                    children: [
                      // IconButton(
                      //   onPressed: () {
                      //     _showAssignUserDialog();
                      //   },
                      //   icon: const Icon(Icons.person_add,
                      //       color: Colors.white, size: 24),
                      // ),
                      IconButton(
                        onPressed: () async {
                          String content =
                              notesController.contentController.text.trim();
                          final allSelectedUsers = <Sender>{};
                          allSelectedUsers
                              .addAll(notesController.selectedSenders);

                          final assignees = allSelectedUsers
                              .map((s) => {"userId": s.id ?? ""})
                              .toList();
                          final token = Get.find<Storage>()
                              .getValue(ConstantKeys.userToken);

                          notesMessageController.sendMessage(
                            userToken: token ?? "",
                            chatId: roomId,
                            eventId: eventId,
                            content: content, // Send cleaned content
                            assignees: assignees,
                            isVisibleToClient:
                                notesController.visibleToClient.value,
                            emailSentToAssignee:
                                notesController.emailSentToAssigne.value,
                          );

                          notesController.contentController.clear();
                          notesController.selectedSenders.clear();
                        },
                        icon:
                            const Icon(Icons.send, color: pinkColor, size: 24),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectMentionAsChip(Sender user) {
    // Add user to selected senders if not already added
    if (!notesController.selectedSenders.any((s) => s.id == user.id)) {
      notesController.selectedSenders.add(user);
    }

    // Remove the @ query from text field
    final controller = notesController.contentController;
    final text = controller.text;
    final beforeMention = text.substring(0, _mentionStartPosition);
    final afterMention = text.substring(controller.selection.baseOffset);

    final newText = beforeMention + afterMention;
    final newCursorPosition = beforeMention.length;

    controller.text = newText;
    controller.selection = TextSelection.collapsed(offset: newCursorPosition);

    _hideMentionOverlay();
  }

  // Method to show dialog for assigning users
  void _showAssignUserDialog() {
    TextEditingController userSearchController = TextEditingController();
    bool emailNotification = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: blackColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomSearchInput<Sender>(
                selectedItems: notesController.selectedSenders,
                heading: "Select Senders",
                hintText: "Search sender by name",
                showTooltip: false,
                onSearch: notesController.searchSenders,
                onSelect: (sender, index, textController) {
                  if (!notesController.selectedSenders.contains(sender)) {
                    notesController.selectedSenders.add(sender);
                  }
                  textController.text = sender.fullName ?? '';
                  notesController.selectedSenders.refresh();
                },
                itemBuilder: (sender, onSelectCallback) => ListTile(
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: sender.profileImage != null
                        ? NetworkImage(sender.profileImage!)
                        : null,
                    child: sender.profileImage == null
                        ? Text(
                            sender.fullName?.isNotEmpty == true
                                ? sender.fullName![0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    sender.fullName ?? 'Unknown',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    sender.userRole != null
                        ? sender.userRole
                            .toString()
                            .split('.')
                            .last
                            .toLowerCase()
                        : 'unknown',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  onTap: () {
                    onSelectCallback(sender);
                  },
                ),
                searchResults: notesController.searchResults,
                isLoading: notesController.isLoading,
                currentSearchIndex: notesController.currentSearchIndex,
                defaultItemFactory: () => Sender(),
              ),
              const SizedBox(height: 20),
              // Obx(() => Column(
              //       children: notesController.selectedSenders
              //           .asMap()
              //           .entries
              //           .map((entry) => ListTile(
              //                 title: Text(
              //                   entry.value.fullName != null &&
              //                           entry.value.fullName!.isNotEmpty
              //                       ? '${entry.value.fullName} (${entry.value.userRole.toString().split('.').last})'
              //                       : 'No sender selected',
              //                 ),
              //               ))
              //           .toList(),
              //     )),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Obx(
                    () => Transform.scale(
                      scale: 1.5,
                      child: Checkbox(
                        value: notesController.emailSentToAssigne.value,
                        onChanged: (value) {
                          setState(() {
                            notesController.emailSentToAssigne.value =
                                value ?? false;
                          });
                        },
                        activeColor: pinkColor,
                        side: const BorderSide(
                          color: pinkColor,
                        ),
                        checkColor: Colors.white,
                      ),
                    ),
                  ),
                  const CustomText(
                    text: 'Email',
                    textColor: whiteColor,
                    fontWeight: FontWeight.w600,
                    textSize: 10,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Display a sample user (replace with actual search results)
            ],
          ),
        );
      },
    );
  }
}
