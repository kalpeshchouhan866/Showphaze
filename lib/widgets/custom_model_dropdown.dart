import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';

import '../network/model/positions_model.dart';
import 'colors.dart';

class CustomSearchableDropdown extends StatefulWidget {
  final List<Positions> items;
  final Function(List<Positions>) onChanged;
  final dynamic selectedPositionModel; // Can be Positions? or List<Positions>
  final bool? isDisableText;
  final bool isFromEditPosition;
  final bool showAddPosition;

  const CustomSearchableDropdown(
      {super.key,
      required this.items,
      required this.onChanged,
      this.selectedPositionModel,
      this.isDisableText,
      this.isFromEditPosition = false,
      this.showAddPosition = false});

  @override
  State<CustomSearchableDropdown> createState() =>
      _CustomSearchableDropdownState();
}

class _CustomSearchableDropdownState extends State<CustomSearchableDropdown> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode node = FocusNode();
  late List<Positions> _selectedPositions = [];
  List<Positions> filteredPositions = [];
  OnboardingController onboardingController = Get.put(OnboardingController());
  final buildYourEventController = Get.put(BuildYourEventController());

  @override
  void initState() {
    node.addListener(_handleFocusChange);

    super.initState();

    filteredPositions = List.from(widget.items)
      ..sort(
          (a, b) => (a.positionName ?? "").compareTo((b.positionName ?? "")));
    if (widget.selectedPositionModel != null) {
      if (widget.selectedPositionModel is List<Positions>) {
        _selectedPositions = widget.selectedPositionModel as List<Positions>;
      } else if (widget.selectedPositionModel is Positions) {
        _selectedPositions.add(widget.selectedPositionModel as Positions);
      } else {
        if (mounted) {
          _controller.text = widget.selectedPositionModel!.positionName ?? "";
          _addPosition(widget.selectedPositionModel!);
        }
      }
    }
  }

  void _handleFocusChange() {
    setState(() {});
  }

  void _removePosition(Positions position) {
    setState(() {
      _selectedPositions.remove(position);
      widget.onChanged(_selectedPositions);
    });
    onboardingController.selectedPositions.refresh();
    buildYourEventController.selectedPositions.refresh();
  }

  void _addPosition(Positions position) {
    if (!_selectedPositions.contains(position)) {
      setState(() {
        _selectedPositions.add(position);
        widget.onChanged(_selectedPositions);
        if (_controller.text.isNotEmpty) {
          filteredPositions = List.from(widget.items)
            ..sort((a, b) =>
                (a.positionName ?? "").compareTo((b.positionName ?? "")));
        }
        _controller.clear();
      });
      buildYourEventController.selectedPositions.refresh();
      onboardingController.selectedPositions.refresh();
    }
  }

  void _clearAll() {
    setState(() {
      _selectedPositions.clear();
      widget.onChanged(_selectedPositions);
      if (node.hasFocus) {
        node.unfocus();
      }
    });
    onboardingController.selectedPositions.clear();
    buildYourEventController.selectedPositions.clear();
  }

  @override
  void dispose() {
    node.removeListener(_handleFocusChange);
    node.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ..._selectedPositions.map((position) => Chip(
                              backgroundColor: pinkColor,
                              label: Text(
                                position.positionName ?? "",
                                style: const TextStyle(color: Colors.white),
                              ),
                              deleteIcon: const Icon(Icons.close,
                                  size: 18, color: Colors.white),
                              onDeleted: () => _removePosition(position),
                            )),
                        if (widget.isFromEditPosition == false)
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 50, maxWidth: 400),
                            child: TextField(
                              focusNode: node,
                              controller: _controller,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: "Type here to search position...",
                                hintStyle: TextStyle(color: Colors.grey),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  filteredPositions = widget.items
                                      .where((item) => (item.positionName ?? "")
                                          .toLowerCase()
                                          .contains(value.toLowerCase()))
                                      .toList()
                                    ..sort((a, b) => (a.positionName ?? "")
                                        .compareTo(b.positionName ?? ""));

                                  // Check if exact match is found
                                  bool hasExactMatch = widget.items.any(
                                      (item) =>
                                          (item.positionName ?? "")
                                              .toLowerCase() ==
                                          value.toLowerCase());

// If no exact match and user has access, show the "Add Position" option
                                  if (!hasExactMatch &&
                                      widget.showAddPosition) {
                                    filteredPositions.add(
                                      Positions(
                                        positionName: 'Add Position',
                                        isAddOption:
                                            true, // You'll need to handle this in your UI logic
                                      ),
                                    );
                                  }
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.isFromEditPosition == false)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _clearAll,
                    ),
                ],
              ),
              // if (_controller.text.isNotEmpty)
              if (node.hasFocus)
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: whiteColor)),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: filteredPositions.length,
                    itemBuilder: (context, index) {
                      final position = filteredPositions[index];
                      return ListTile(
                        title: Text(
                          position.positionName ?? "",
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          if (position.isAddOption ?? false) {
                            // Navigate to add position page or trigger dialog
                            Get.toNamed(Routes.adminPositions, arguments: {
                              "openAddDialogue": position.isAddOption
                            });
                          } else {
                            _addPosition(position);
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomSearchableDropdown2 extends StatefulWidget {
  final List<UserData> items;
  final Function(UserData) onChanged;
  final bool? isDisableText;
  final VoidCallback? onClear;

  const CustomSearchableDropdown2({
    super.key,
    required this.items,
    required this.onChanged,
    this.isDisableText,
    this.onClear,
  });

  @override
  State<CustomSearchableDropdown2> createState() =>
      _CustomSearchableDropdown2State();
}

class _CustomSearchableDropdown2State extends State<CustomSearchableDropdown2> {
  final TextEditingController _controller = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final BuildYourEventController buildYourEventController =
      Get.find<BuildYourEventController>();
  final FocusNode _focusNode = FocusNode();
  @override
  void initState() {
    super.initState();
    final userModel = Get.find<Storage>().restoreUserData();

    if (userModel!.userRole != "coordinator") {
      buildYourEventController.hitGetAllClientApi(loadAll: true);
    }

// Initialize search list with existing data
    if (buildYourEventController.getAllAdminClientList.isNotEmpty) {
      buildYourEventController.getAllAdminClientSearchList
          .assignAll(buildYourEventController.getAllAdminClientList);
    }

    _controller.addListener(() {
      buildYourEventController.filterClients(_controller.text);
    });
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _showOverlay();
      } else {
        _hideOverlay();
      }
    });
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _hideOverlay();
        },
        child: Stack(
          children: [
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0.0, 50.0),
                child: Material(
                  elevation: 4.0,
                  child: Obx(() {
                    return Container(
                      decoration: BoxDecoration(
                        color: blackColor,
                        border: Border.all(color: whiteColor),
                      ),
                      // height: 200,
                      constraints: const BoxConstraints(
                        maxHeight: 250,
                      ),
                      child: buildYourEventController
                              .isLoadingClientSearch.value
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CupertinoActivityIndicator(
                                      color: whiteColor,
                                      radius: 15,
                                    ),
                                    SizedBox(height: 10),
                                    CustomText(
                                      text: "Please wait...",
                                      textSize: 12,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : buildYourEventController
                                  .getAllAdminClientSearchList.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: CustomText(
                                    text: "No Result Found",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                )
                              : ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: buildYourEventController
                                      .getAllAdminClientSearchList.length,
                                  itemBuilder: (context, index) {
                                    final item = buildYourEventController
                                        .getAllAdminClientSearchList[index];
                                    // return Container(
                                    //   margin: const EdgeInsets.all(8),
                                    //   decoration: BoxDecoration(
                                    //       border:
                                    //           Border.all(color: whiteColor, width: 0.5),
                                    //       borderRadius: BorderRadius.circular(12)),
                                    //   child: ListTile(
                                    //     minTileHeight: 0,
                                    //     title: CustomText(
                                    //       text: "${item.firstName} ${item.lastName}",
                                    //       textSize: 11,
                                    //       textColor: whiteColor,
                                    //     ),
                                    //     onTap: () {
                                    //       widget.onChanged(item);
                                    //       _controller.text = item.fullName ?? "";
                                    //       _hideOverlay();
                                    //     },
                                    //   ),
                                    // );
                                    return InkWell(
                                      onTap: () {
                                        widget.onChanged(item);
                                        _controller.text =
                                            "${item.firstName ?? ""} ${item.lastName ?? ""}";
                                        _hideOverlay();
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.all(8),
                                        // margin: const EdgeInsets.only(bottom: 8),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: shadowColor, width: .5),
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                        child: ListTile(
                                          minTileHeight: 0,

                                          // title: CustomText(text: "${(secClient.firstName ?? "")} ${(secClient.lastName ?? "")}",textSize: 12,textColor: whiteColor,),
                                          // subtitle: Row(
                                          //   children: [
                                          //     CustomText(text: secClient.companyName ?? "",textSize: 9,textColor: shadowColor,),
                                          //   ],
                                          // ),
                                          // trailing: CustomText(text: secClient.mobile ?? "",textSize: 10,textColor: whiteColor,),
                                          title: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              if (item.companyName != null &&
                                                  item.companyName!.isNotEmpty)
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const CustomText(
                                                      text: "Company: ",
                                                      textSize: 10,
                                                      textColor: pinkColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text:
                                                            item.companyName ??
                                                                "",
                                                        textSize: 10,
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const CustomText(
                                                    text: "Name: ",
                                                    textSize: 10,
                                                    textColor: pinkColor,
                                                  ),
                                                  Expanded(
                                                    child: CustomText(
                                                      text:
                                                          "${(item.firstName ?? "")} ${(item.lastName) ?? ""}",
                                                      textSize: 10,
                                                      textColor: whiteColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              // Padding(
                                              //   padding: const EdgeInsets.symmetric(
                                              //       horizontal: 4.0),
                                              //   child: Image.asset(
                                              //     'assets/images/ic_star.png',
                                              //     width: 12,
                                              //   ),
                                              // ),
                                            ],
                                          ),
                                          subtitle: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            // crossAxisAlignment:
                                            //     WrapCrossAlignment.center,
                                            children: [
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const CustomText(
                                                    text: "Phone: ",
                                                    textSize: 10,
                                                    textColor: pinkColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  CustomText(
                                                    text: PhoneNumberFormatter
                                                        .formattedPhoneNumber(
                                                            item.mobile ?? ""),
                                                    textSize: 10,
                                                    textColor: whiteColor,
                                                  ),
                                                ],
                                              ),
                                              // const SizedBox(
                                              //     height: 10,
                                              //     child: VerticalDivider()),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const CustomText(
                                                    text: "Email: ",
                                                    textSize: 10,
                                                    textColor: pinkColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  Expanded(
                                                    child: CustomText(
                                                      text: (item.email ?? ""),
                                                      textSize: 10,
                                                      textColor: whiteColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          dense: true,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOverlay() {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    }
  }

  void _hideOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CustomTextField(
                controller: _controller,
                surfixIconColor: pinkColor,
                borderColor: pinkColor,
                focusNode: _focusNode,
                hintText: "Search for clients",
                isDisableText: widget.isDisableText ?? false,
                onTap: () {
                  _showOverlay();
                  return null;
                },
              ),
              Positioned.fill(
                right: 44,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      if (widget.onClear != null) {
                        _controller.clear();
                        widget.onClear!();
                      }
                    },
                    child: const Icon(
                      Icons.clear,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () {
                        _showOverlay();
                      },
                      child: const Icon(
                        Icons.keyboard_arrow_down_sharp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
