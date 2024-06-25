import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'colors.dart';

class CustomSearchableEventDropdown extends StatefulWidget {
  final List<EventsEstimate> items;
  final Function(EventsEstimate) onChanged;
  final EventsEstimate? selectedPositionModel;
  final bool? isDisableText;

  const CustomSearchableEventDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.selectedPositionModel,
    this.isDisableText,
  });

  @override
  State<CustomSearchableEventDropdown> createState() =>
      _CustomSearchableEventDropdownState();
}

class _CustomSearchableEventDropdownState extends State<CustomSearchableEventDropdown> {
  final TextEditingController _controller = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  SubmittedEventsController submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    super.initState();
    submittedEventsController.filteredAllEventsOfClient.value = widget.items;
    if (widget.selectedPositionModel != null) {
      _controller.text = widget.selectedPositionModel?.eventName ?? "";
    }
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _hideOverlay();
        },
        child: Stack(
          children: [
            Positioned(
              width: MediaQuery.of(context).size.width - 70,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0.0, 50.0),
                child: Material(
                  elevation: 4.0,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: Obx(() {
                      return ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 500,
                        ),
                        child: ListView(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          children: submittedEventsController.filteredAllEventsOfClient
                              .map((item) => ListTile(
                            title: Text(
                                "${item.eventName ?? ''}${item.venue != null ? ' (${item.venue})' : ''}"),
                            onTap: () {
                              _controller.text =
                              "${item.eventName ?? ''}${item.venue != null ? ' (${item.venue})' : ''}";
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
                hintText: "Type here to search event...",
                isDisableText: widget.isDisableText ?? false,
                onChanged: (value) {
                  setState(() {
                    submittedEventsController.filteredAllEventsOfClient.value = widget
                        .items
                        .where((item) => (item.eventName ?? "")
                        .toLowerCase()
                        .contains((value ?? "").toLowerCase()))
                        .toList();
                    if (submittedEventsController.filteredAllEventsOfClient.isEmpty) {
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
