import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_text_field.dart';

import '../network/model/positions_model.dart';
import 'colors.dart';

class CustomSearchableDropdown extends StatefulWidget {
  final List<Positions> items;
  final Function(Positions) onChanged;
  final Positions? selectedPositionModel;
  final bool? isDisableText;

  const CustomSearchableDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.selectedPositionModel,
    this.isDisableText,
  });

  @override
  State<CustomSearchableDropdown> createState() =>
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
    double maxHeight = 400;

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
                    double containerHeight =
                        onboardingController.filteredPositionsList.length *
                            50.0;
                    if (containerHeight > maxHeight)
                      containerHeight = maxHeight;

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

                    /*return Container(
                      height: containerHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: const AssetImage("assets/images/ic_loginbg.png"),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withOpacity(0.7),
                            BlendMode.darken,
                          ),
                        ),
                      ),
                      child: ListView(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        children: onboardingController.filteredPositionsList
                            .map((item) => Padding(padding: const EdgeInsets.all(4),
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(10),
                              border:
                              Border.all(color: pinkColor)),
                          padding: const EdgeInsets.symmetric(
                              vertical: 5),
                          child: InkWell(
                            onTap: () {
                              _controller.text = item.positionName ?? "";
                              widget.onChanged(item);
                              _hideOverlay();
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 4.0,bottom: 4.0),
                              child: Row(
                                children: [
                                  Expanded(child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.positionName ?? "",
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.positionDescription ?? "",
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.white,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.positionBrief ?? "",
                                        style: const TextStyle(
                                          fontSize: 9,
                                          color: Colors.white,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  )),
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),))
                            .toList(),
                      ),
                    );*/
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
