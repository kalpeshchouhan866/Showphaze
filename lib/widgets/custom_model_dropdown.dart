import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../network/model/positions_model.dart';
import 'colors.dart';

class CustomSearchableDropdown extends StatefulWidget {
  final List<Positions> items;
  final Function(Positions) onChanged;
  final Positions? selectedPositionModel;
  final bool? isDisableText;

  CustomSearchableDropdown(
      {super.key,
        required this.items,
        required this.onChanged,
        this.selectedPositionModel,
        this.isDisableText});

  @override
  _CustomSearchableDropdownState createState() =>
      _CustomSearchableDropdownState();
}

class _CustomSearchableDropdownState extends State<CustomSearchableDropdown> {
  final TextEditingController _controller = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();
    onboardingController.filteredPositionsList.value = widget.items;
    if (widget.selectedPositionModel != null) {
      _controller.text = widget.selectedPositionModel?.positionName ?? "";
    }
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
              width: size.width - 70,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0.0, 50.0),
                child: Material(
                  elevation: 4.0,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: Obx(() {
                      return Container(
                        height: 500,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          children: onboardingController.filteredPositionsList
                              .map((item) => ListTile(
                            title: Text(item.positionName ?? ""),
                            onTap: () {
                              _controller.text =
                                  item.positionName ?? "";
                              widget.onChanged(item);
                              _hideOverlay();
                            },
                          ))
                              .toList(),
                        ),
                      );
                    }),
                  ),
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
      Overlay.of(context)!.insert(_overlayEntry!);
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
                prefixIcon: "assets/images/ic_search.png",
                surfixIconColor: pinkColor,
                borderColor: pinkColor,
                hintText: "Type here to search position...",
                isDisableText: widget.isDisableText ?? false,
                onChanged: (value) {
                  setState(() {
                    onboardingController.filteredPositionsList.value = widget
                        .items
                        .where((item) => (item.positionName ?? "")
                        .toLowerCase()
                        .contains((value ?? "").toLowerCase()))
                        .toList();
                    if (onboardingController.filteredPositionsList.isEmpty) {
                      _hideOverlay();
                    } else {
                      _showOverlay();
                    }
                  });
                },
                onTap: () {
                  _showOverlay();
                },
              ),
              const Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.keyboard_arrow_down_sharp,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          )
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
