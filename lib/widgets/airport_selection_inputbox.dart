import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

class PreferredAirportsInput extends StatefulWidget {
  final RxList<Airport> selectedAirports;
  final String heading;
  final bool showTooltip;
  const PreferredAirportsInput({
    super.key,
    required this.selectedAirports,
    required this.heading,
    this.showTooltip = false, // Default to false
  });

  @override
  State<PreferredAirportsInput> createState() => _PreferredAirportsInputState();
}

class _PreferredAirportsInputState extends State<PreferredAirportsInput>
    with WidgetsBindingObserver {
  final OnboardingController searchController = Get.put(OnboardingController());

  final List<TextEditingController> _searchControllers = [];
  final List<TextEditingController> _radiusControllers = [];
  final List<FocusNode> _searchFocusNodes = [];
  final List<LayerLink> _layerLinks = [];
  final List<GlobalKey> _searchFieldKeys =
      []; // Add GlobalKeys for each search field
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // widget.selectedAirports.clear();
    _ensureMinimumRows();
    _initializeControllers();
  }

  void _initializeControllers() {
    for (var airport in widget.selectedAirports) {
      _addControllers(airport);
    }
  }

  void _addControllers(Airport airport) {
    final focusNode = FocusNode();
    focusNode.addListener(() async {
      if (focusNode.hasFocus) {
        final index = _searchFocusNodes.indexOf(focusNode);
        _showOverlay(index);
        final query = _searchControllers[index].text;
        if (query.isEmpty) {
          await searchController.searchAirports(query, index);
        }
      } else {
        _hideOverlay();
      }
    });

    _searchControllers.add(TextEditingController(
      text: airport.airportName ?? '',
    ));
    _radiusControllers.add(TextEditingController(
      text: airport.radius.toString(),
    ));
    _searchFocusNodes.add(focusNode);
    _layerLinks.add(LayerLink());
    _searchFieldKeys.add(GlobalKey()); // Add a GlobalKey for each search field
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (var c in _searchControllers) {
      c.dispose();
    }
    for (var c in _radiusControllers) {
      c.dispose();
    }
    for (var f in _searchFocusNodes) {
      f.dispose();
    }
    _hideOverlay();

    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _showOverlay(int index) {
    _hideOverlay();
    searchController.currentSearchIndex.value = index;

    // Get the searchable field's render box using GlobalKey
    final searchFieldRenderBox = _searchFieldKeys[index]
        .currentContext
        ?.findRenderObject() as RenderBox?;
    if (searchFieldRenderBox == null) return;

    final searchFieldSize = searchFieldRenderBox.size;
    final mediaQuery = MediaQuery.of(context);
    final keyboardHeight = mediaQuery.viewInsets.bottom;
    final screenHeight = mediaQuery.size.height;

    final offset = searchFieldRenderBox.localToGlobal(Offset.zero);
    final textFieldBottom = offset.dy + searchFieldSize.height;
    final spaceBelow = screenHeight - keyboardHeight - textFieldBottom - 16;
    final spaceAbove = offset.dy - mediaQuery.padding.top - 16;

    double maxHeight;
    const desiredHeight = 200.0;

    if (spaceBelow > desiredHeight || keyboardHeight == 0) {
      maxHeight = spaceBelow.clamp(0, desiredHeight);
    } else {
      maxHeight = spaceAbove.clamp(0, desiredHeight);
    }

    _overlayEntry = OverlayEntry(
      builder: (context) => CompositedTransformFollower(
        link: _layerLinks[index],
        showWhenUnlinked: false,
        offset: Offset(0, searchFieldSize.height + 1),
        child: Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxHeight,
                maxWidth: searchFieldSize.width,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Obx(() => _buildOverlayContent()),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildOverlayContent() {
    if (searchController.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (searchController.searchResults.isEmpty) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'No options',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
          ),
          Divider(height: 1, color: Colors.white24),
        ],
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: searchController.searchResults.length,
      itemBuilder: (context, index) => ListTile(
        minVerticalPadding: 0,
        title: Text(
          '${searchController.searchResults[index].airportName} '
          '(${searchController.searchResults[index].airportCode})',
          style: const TextStyle(color: Colors.white),
        ),
        onTap: () => _selectAirport(searchController.searchResults[index]),
      ),
    );
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _selectAirport(Airport airport) {
    final index = searchController.currentSearchIndex.value;
    if (index == -1) return;

    _searchControllers[index].text =
        '${airport.airportName} (${airport.airportCode})';
    widget.selectedAirports[index] = airport.copyWith(
      radius: int.tryParse(_radiusControllers[index].text) ?? 50,
    );
    _hideOverlay();
  }

  void _addNewRow() {
    widget.selectedAirports.add(Airport(radius: 50));
    _addControllers(widget.selectedAirports.last);
    setState(() {});
  }

  void _ensureMinimumRows() {
    if (widget.selectedAirports.isEmpty) {
      widget.selectedAirports.add(Airport(radius: 50));
    }
  }

  void _removeRow(int index) {
    if (widget.selectedAirports.length <= 1) {
      Get.snackbar(
        'Cannot remove',
        'At least one airport must be specified',
        colorText: Colors.white,
        backgroundColor: Colors.red,
      );
      return;
    }

    widget.selectedAirports.removeAt(index);
    _searchControllers.removeAt(index);
    _radiusControllers.removeAt(index);
    _searchFocusNodes.removeAt(index);
    _layerLinks.removeAt(index);
    _searchFieldKeys.removeAt(index); // Remove the corresponding GlobalKey
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ...widget.selectedAirports
            .asMap()
            .entries
            .map((entry) => _buildAirportRow(entry.key, entry.value)),
      ],
    );
  }

  Widget _buildAirportRow(int index, Airport airport) {
    final isLastRow = index == widget.selectedAirports.length - 1;
    final screenWidth = MediaQuery.of(context).size.width;

    final horizontalPadding = screenWidth < 600 ? 10.0 : 16.0;
    final verticalSpacing = screenWidth < 600 ? 10.0 : 12.0;
    final iconSize = screenWidth < 600 ? 24.0 : 28.0;
    final textFieldHeight = screenWidth < 600 ? 58.0 : 55.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: verticalSpacing,
        horizontal: horizontalPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: CompositedTransformTarget(
              link: _layerLinks[index],
              child: Container(
                key: _searchFieldKeys[index], // Attach the GlobalKey here
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.grey.withOpacity(0.2),
                  //     blurRadius: 4,
                  //     offset: const Offset(0, 2),
                  //   ),
                  // ],
                ),
                child: CustomTextField(
                  iscrossbtn: true,
                  heading: index == 0 ? widget.heading : null,
                  suffixHeadingWidget: widget.showTooltip
                      ? GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                insetPadding:
                                    const EdgeInsets.symmetric(horizontal: 60),
                                backgroundColor: blackColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: const BorderSide(color: pinkColor),
                                ),
                                // title: const Text("Additional Markets"),
                                content: const CustomText(
                                  textColor: whiteColor,
                                  textSize: 12,
                                  text:
                                      "If you can work in any other markets as a local, please add additional airports.",
                                ),
                                actions: [
                                  Row(
                                    children: [
                                      const Spacer(),
                                      Expanded(
                                        child: CustomButton(
                                          // width: 15.w,
                                          onTap: () => Navigator.pop(context),
                                          title: "OK",
                                          color: pinkColor,
                                        ),
                                      ),
                                      const Spacer(),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.info_outline,
                            size: 20,
                            color: Colors.grey,
                          ),
                        )
                      : null,
                  controller: _searchControllers[index],
                  focusNode: _searchFocusNodes[index],
                  maxLines: 1,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  textAlign: TextAlign.start,
                  hintText: 'Search airport',
                  onChanged: (query) {
                    if (query != null && query.isNotEmpty) {
                      _showOverlay(index);
                      searchController
                          .searchAirports(query, index)
                          .then((value) {
                        searchController.isLoading(false);
                        _overlayEntry?.markNeedsBuild();
                      });
                    } else {
                      searchController.clearSearch();
                      _hideOverlay();
                    }
                    return query;
                  },
                ),
              ),
            ),
          ),
          SizedBox(width: horizontalPadding),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.grey.withOpacity(0.2),
                //     blurRadius: 4,
                //     offset: const Offset(0, 2),
                //   ),
                // ],
              ),
              child: CustomTextField(
                heading: index == 0 ? 'Radius' : null,
                // height: textFieldHeight,
                controller: _radiusControllers[index],
                textInputType: TextInputType.text,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                textAlign: TextAlign.start,
                maxLines: 1,
                hintText: 'Radius (km)',
                suffixText: 'km',
                isAddedSurfix: true,
                onChanged: (value) {
                  final currentAirport = widget.selectedAirports[index];
                  widget.selectedAirports[index] = currentAirport.copyWith(
                    radius: int.tryParse(value!) ?? 50,
                  );
                  return null;
                },
              ),
            ),
          ),
          SizedBox(width: horizontalPadding),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: index == 0 ? 22 : 0),
              GestureDetector(
                onTap: isLastRow ? _addNewRow : () => _removeRow(index),
                child: Container(
                  // padding: EdgeInsets.all(8),
                  height: 6.h,
                  width: 6.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isLastRow ? pinkColor : whiteColor,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isLastRow ? Icons.add : Icons.delete_outline,
                    size: iconSize,
                    color: isLastRow ? Colors.white : pinkColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
