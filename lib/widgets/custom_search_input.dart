import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text_field.dart';

class CustomSearchInput<T> extends StatefulWidget {
  final RxList<T> selectedItems;
  final String heading;
  final bool showTooltip;
  final String hintText;
  final Function(String, int) onSearch;
  final Function(T, int, TextEditingController) onSelect;
  final Widget Function(T, Function(T) onSelectCallback)
      itemBuilder; // Modified to pass the select callback
  final RxList<T> searchResults;
  final RxBool isLoading;
  final RxInt currentSearchIndex;
  final T Function() defaultItemFactory;

  const CustomSearchInput({
    super.key,
    required this.selectedItems,
    required this.heading,
    this.showTooltip = false,
    required this.hintText,
    required this.onSearch,
    required this.onSelect,
    required this.itemBuilder,
    required this.searchResults,
    required this.isLoading,
    required this.currentSearchIndex,
    required this.defaultItemFactory,
  });

  @override
  State<CustomSearchInput<T>> createState() => _CustomSearchInputState<T>();
}

class _CustomSearchInputState<T> extends State<CustomSearchInput<T>>
    with WidgetsBindingObserver {
  final List<TextEditingController> _searchControllers = [];
  final List<FocusNode> _searchFocusNodes = [];
  final List<LayerLink> _layerLinks = [];
  final List<GlobalKey> _searchFieldKeys = [];
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ensureMinimumRows();
    _initializeControllers();
  }

  void _initializeControllers() {
    for (var _ in widget.selectedItems) {
      _addControllers();
    }
  }

  void _addControllers() {
    final focusNode = FocusNode();
    focusNode.addListener(() async {
      if (focusNode.hasFocus) {
        final index = _searchFocusNodes.indexOf(focusNode);
        _showOverlay(index);
        final query = _searchControllers[index].text;
        if (query.isEmpty) {
          await widget.onSearch(query, index);
        }
      } else {
        _hideOverlay();
      }
    });

    _searchControllers.add(TextEditingController());
    _searchFocusNodes.add(focusNode);
    _layerLinks.add(LayerLink());
    _searchFieldKeys.add(GlobalKey());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (var c in _searchControllers) {
      c.dispose();
    }
    for (var f in _searchFocusNodes) {
      f.dispose();
    }
    // widget.selectedItems.clear();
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
    widget.currentSearchIndex.value = index;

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
    if (widget.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.searchResults.isEmpty) {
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
      itemCount: widget.searchResults.length,
      itemBuilder: (context, index) {
        final item = widget.searchResults[index];
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: pinkColor, // Pink color similar to the image
            borderRadius: BorderRadius.circular(8),
          ),
          child: widget.itemBuilder(item, _selectItem),
        );
      },
    );
  }

  void _selectItem(T item) {
    final index = widget.currentSearchIndex.value;
    if (index == -1) return;

    widget.selectedItems[index] = item;
    widget.onSelect(item, index, _searchControllers[index]);
    _hideOverlay();
  }

  void _addNewRow() {
    widget.selectedItems.add(widget.defaultItemFactory());
    _addControllers();
    setState(() {});
  }

  void _ensureMinimumRows() {
    if (widget.selectedItems.isEmpty) {
      widget.selectedItems.add(widget.defaultItemFactory());
    }
  }

  void _removeRow(int index) {
    if (widget.selectedItems.length <= 1) {
      Get.snackbar(
        'Cannot remove',
        'At least one item must be specified',
        colorText: Colors.white,
        backgroundColor: Colors.red,
      );
      return;
    }

    widget.selectedItems.removeAt(index);
    _searchControllers.removeAt(index);
    _searchFocusNodes.removeAt(index);
    _layerLinks.removeAt(index);
    _searchFieldKeys.removeAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ...widget.selectedItems
            .asMap()
            .entries
            .map((entry) => _buildRow(entry.key)),
      ],
    );
  }

  Widget _buildRow(int index) {
    final isLastRow = index == widget.selectedItems.length - 1;
    final screenWidth = MediaQuery.of(context).size.width;

    final horizontalPadding = screenWidth < 600 ? 10.0 : 16.0;
    final verticalSpacing = screenWidth < 600 ? 10.0 : 12.0;
    final iconSize = screenWidth < 600 ? 24.0 : 28.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: verticalSpacing,
        horizontal: horizontalPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: CompositedTransformTarget(
              link: _layerLinks[index],
              child: Container(
                key: _searchFieldKeys[index],
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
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
                                backgroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: const BorderSide(color: Colors.pink),
                                ),
                                content: const Text(
                                  "Add additional items as needed.",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                actions: [
                                  Row(
                                    children: [
                                      const Spacer(),
                                      Expanded(
                                        child: CustomButton(
                                          onTap: () => Navigator.pop(context),
                                          title: "OK",
                                          color: Colors.pink,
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
                  hintText: widget.hintText,
                  onChanged: (query) {
                    if (query != null && query.isNotEmpty) {
                      _showOverlay(index);
                      widget.onSearch(query, index).then((value) {
                        widget.isLoading(false);
                        _overlayEntry?.markNeedsBuild();
                      });
                    } else {
                      widget.searchResults.clear();
                      _hideOverlay();
                    }
                    return query;
                  },
                ),
              ),
            ),
          ),
          SizedBox(width: horizontalPadding),
          // Column(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   crossAxisAlignment: CrossAxisAlignment.center,
          //   children: [
          //     SizedBox(height: index == 0 ? 22 : 0),
          //     GestureDetector(
          //       onTap: isLastRow ? _addNewRow : () => _removeRow(index),
          //       child: Container(
          //         height: 6.h,
          //         width: 6.h,
          //         alignment: Alignment.center,
          //         decoration: BoxDecoration(
          //           color: isLastRow ? Colors.pink : Colors.white,
          //           borderRadius: BorderRadius.circular(8),
          //           boxShadow: [
          //             BoxShadow(
          //               color: Colors.grey.withOpacity(0.2),
          //               blurRadius: 4,
          //               offset: const Offset(0, 2),
          //             ),
          //           ],
          //         ),
          //         child: Icon(
          //           isLastRow ? Icons.add : Icons.delete_outline,
          //           size: iconSize,
          //           color: isLastRow ? Colors.white : Colors.pink,
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}
