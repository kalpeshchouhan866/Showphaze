import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/positions_model.dart';

import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';

class PreferredGearCustomTextfield extends StatefulWidget {
  // final List<Positions> items;
  final String positionName;
  final Positions? selectedPositionModel;
  final Function(List<String>)? onChanged;
  // final dynamic selectedPositionModel; // Can be Positions? or List<Positions>
  final bool? isDisableText;
  final bool isFromEditPosition;
  final bool showAddPosition;

  const PreferredGearCustomTextfield(
      {super.key,
      // required this.items,
      this.onChanged,
      // this.selectedPositionModel,
      this.selectedPositionModel,
      this.isDisableText,
      this.isFromEditPosition = false,
      this.showAddPosition = false,
      required this.positionName});

  @override
  State<PreferredGearCustomTextfield> createState() =>
      _PreferredGearCustomTextfieldState();
}

class _PreferredGearCustomTextfieldState
    extends State<PreferredGearCustomTextfield> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode node = FocusNode();

  List<Positions> filteredPositions = [];
  OnboardingController onboardingController = Get.put(OnboardingController());
  final buildYourEventController = Get.put(BuildYourEventController());

  @override
  void initState() {
    node.addListener(_handleFocusChange);
    _controller.addListener(() => addGear(_controller.text));
    super.initState();
  }

  void _handleFocusChange() {
    setState(() {});
  }

  void addGear(String position) {
    if (position.isNotEmpty) {}
  }

  void _removePosition(String gear) {
    final position = widget.positionName;
    onboardingController.whatPreferMap[position]?.remove(gear);
    onboardingController.whatPreferMap.refresh();
    setState(() {});
  }

  void _addPreferred(String gear) {
    final trimmed = gear.trim();
    if (trimmed.isEmpty) return;

    final position = widget.positionName;
    final currentList = onboardingController.whatPreferMap[position] ?? [];

    if (!currentList.contains(trimmed)) {
      currentList.add(trimmed);
      onboardingController.whatPreferMap[position] = currentList;
      _controller.clear();
      setState(() {});
    }
  }

  void _clearAll() {
    setState(() {
      onboardingController.whatPreferMap[widget.positionName]?.clear();
      // widget.onChanged(onboardingController.whatPreferController);
      if (node.hasFocus) {
        node.unfocus();
      }
    });

    onboardingController.whatPreferMap[widget.positionName]?.clear();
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
                        ...onboardingController
                                .whatPreferMap[widget.positionName]
                                ?.map((gear) => Chip(
                                      backgroundColor: pinkColor,
                                      label: Text(
                                        gear,
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                      deleteIcon: const Icon(Icons.close,
                                          size: 18, color: Colors.white),
                                      onDeleted: () => _removePosition(gear),
                                    )) ??
                            [],
                        if (widget.isFromEditPosition == false)
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 50, maxWidth: 400),
                            child: TextField(
                              focusNode: node,
                              controller: _controller,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText:
                                    "Type your preferred gear with , separated",
                                hintStyle:
                                    TextStyle(color: Colors.grey, fontSize: 12),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              onChanged: (value) {
                                if (value.contains(',')) {
                                  final parts = value.split(',');
                                  for (var i = 0; i < parts.length - 1; i++) {
                                    final trimmed = parts[i].trim();
                                    if (trimmed.isNotEmpty) {
                                      _addPreferred(trimmed);
                                    }
                                  }
                                  _controller.text =
                                      parts.last; // Keep remaining text
                                  _controller.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset: _controller.text.length),
                                  );
                                }
                              },
                              onSubmitted: (value) {
                                final trimmed = value.trim();
                                if (trimmed.isNotEmpty) {
                                  _addPreferred(trimmed);
                                  _controller.clear();
                                }
                              },
                              textInputAction: TextInputAction.done,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onboardingController
                          .whatPreferMap[widget.positionName]?.isNotEmpty ??
                      false)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _clearAll,
                    ),
                ],
              ),
              // if (_controller.text.isNotEmpty)
              if (widget.selectedPositionModel?.equipmentRequired?.isNotEmpty ??
                  false)
                if (node.hasFocus)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: whiteColor)),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: widget
                          .selectedPositionModel?.equipmentRequired?.length,
                      itemBuilder: (context, index) {
                        final position = widget
                            .selectedPositionModel?.equipmentRequired?[index];
                        return ListTile(
                          title: Text(
                            position ?? "",
                            style: const TextStyle(color: Colors.white),
                          ),
                          onTap: () {
                            // if (position.isAddOption ?? false) {
                            //   // Navigate to add position page or trigger dialog
                            //   Get.toNamed(Routes.adminPositions, arguments: {
                            //     "openAddDialogue": position.isAddOption
                            //   });
                            //   log("Add Position");
                            // } else {
                            //   _addPosition(position);
                            // }
                            _addPreferred(position ?? "");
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
