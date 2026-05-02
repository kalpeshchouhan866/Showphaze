import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class CustomDropdownButton extends StatelessWidget {
  final List<String> items;
  final String? selectedValue;
  final String? heading;
  final String? suggestion;
  final ValueChanged<String?> onChanged;
  final bool showIcon;
  final bool hasBorder;
  final Color borderColor;
  final double borderWidth;
  final Color dropdownBgColor;
  final EdgeInsetsGeometry? customPadding;
  final double? customHeight;
  final double? customWidth;
  final double? fontSize;
  final bool setCenter;
  final Color textColor;
  // final double? dropdownMaxHeight;

  const CustomDropdownButton({
    super.key,
    required this.items,
    this.selectedValue,
    required this.onChanged,
    this.heading,
    this.suggestion,
    this.setCenter = false,
    this.showIcon = true, // Default: Show icon
    this.hasBorder = true, // Default: Show border
    this.borderColor = whiteColor,
    this.borderWidth = 0.8,
    this.dropdownBgColor = blackColor, // Default: White
    this.customPadding, // Default: null (fallback to existing padding)
    this.customHeight, // Default: null (fallback to existing height)
    this.customWidth, // Default: null (fallback to existing width)
    this.fontSize,
    this.textColor = whiteColor, // Default: null (fallback to adaptive size)
    // this.dropdownMaxHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Text(
            heading ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              alignment:
                  setCenter ? Alignment.center : null, // Ensure this exists
              height: customHeight ?? 6.h, // Use custom height if provided
              width: customWidth ??
                  (MediaQuery.of(context).orientation == Orientation.portrait
                      ? MediaQuery.of(context).size.width
                      : MediaQuery.of(context).size.width * 0.8),
              padding: customPadding ??
                  const EdgeInsets.symmetric(
                      horizontal: 15), // Use default or provided padding
              decoration: BoxDecoration(
                border: hasBorder
                    ? Border.all(color: borderColor, width: borderWidth)
                    : null, // Show border based on `hasBorder`
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<String>(
                  dropdownStyleData: DropdownStyleData(
                    // maxHeight: dropdownMaxHeight,
                    // itemHeight: kMinInteractiveDimension, // Add this
                    decoration: BoxDecoration(
                      color: blackColor,
                      border: Border.all(color: whiteColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  iconStyleData: IconStyleData(
                    icon: showIcon
                        ? const Icon(Icons.keyboard_arrow_down,
                            color: Colors.transparent)
                        : const SizedBox.shrink(),
                    iconEnabledColor: Colors.transparent,
                  ),

                  isExpanded: true,
                  isDense: true,

                  // dropdownColor: dropdownBgColor, // Customizable dropdown color
                  // borderRadius: BorderRadius.circular(10),
                  hint: Text(
                    ((selectedValue ?? '') == '')
                        ? (suggestion ?? '')
                        : (selectedValue ?? ''),
                    strutStyle:
                        const StrutStyle(forceStrutHeight: true, height: 1.0),
                    style: TextStyle(
                      height: 1.0,
                      fontSize: fontSize?.sp ??
                          (isTab()
                              ? 8.sp
                              : 12.sp), // Use custom or default font size
                      fontWeight: FontWeight.w500,
                      textBaseline: TextBaseline.alphabetic,

                      color: ((selectedValue ?? '') == '')
                          ? lightWhiteColor
                          : whiteColor,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  items: items.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: textColor,
                          fontSize: fontSize?.sp ??
                              (isTab()
                                  ? 8.sp
                                  : 11.sp), // Use custom or default font size
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onChanged,
                ),
              ),
            ),
            if (showIcon)
              const Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(
                      Icons.keyboard_arrow_down_sharp,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
          ],
        ),
      ],
    );
  }
}

class MappedDropdownButton extends StatelessWidget {
  final Map<String, String>
      valueDisplayMap; // key = value, value = display text
  final String? selectedKey;
  final String? labelText;
  final String? placeholderText;
  final ValueChanged<String?> onValueChanged;
  final bool displayArrow;
  final bool enableBorder;
  final Color outlineColor;
  final double outlineWidth;
  final Color menuBackgroundColor;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double? textSize;
  final bool centerText;

  const MappedDropdownButton({
    super.key,
    required this.valueDisplayMap,
    this.selectedKey,
    required this.onValueChanged,
    this.labelText,
    this.placeholderText,
    this.centerText = false,
    this.displayArrow = true,
    this.enableBorder = true,
    this.outlineColor = whiteColor,
    this.outlineWidth = 0.8,
    this.menuBackgroundColor = Colors.white,
    this.padding,
    this.height,
    this.width,
    this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (labelText ?? "").isNotEmpty,
          child: Text(
            labelText ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (labelText ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              alignment: centerText ? Alignment.center : null,
              height: height ?? 6.h,
              width: width ??
                  (MediaQuery.of(context).orientation == Orientation.portrait
                      ? MediaQuery.of(context).size.width
                      : MediaQuery.of(context).size.width * 0.8),
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: enableBorder
                    ? Border.all(color: outlineColor, width: outlineWidth)
                    : null,
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  // value: selectedKey,
                  itemHeight: kMinInteractiveDimension,
                  icon: displayArrow
                      ? const Icon(Icons.keyboard_arrow_down,
                          color: Colors.transparent)
                      : const SizedBox.shrink(),
                  iconEnabledColor: Colors.transparent,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: menuBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  hint: Text(
                    (selectedKey ?? "").isEmpty
                        ? (placeholderText ?? '')
                        : (valueDisplayMap[selectedKey] ?? ''),
                    strutStyle:
                        const StrutStyle(forceStrutHeight: true, height: 1.0),
                    style: TextStyle(
                      height: 1.0,
                      fontSize: textSize?.sp ?? (isTab() ? 8.sp : 12.sp),
                      fontWeight: FontWeight.w500,
                      textBaseline: TextBaseline.alphabetic,
                      color: (selectedKey ?? "").isEmpty
                          ? lightWhiteColor
                          : whiteColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  items: valueDisplayMap.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: textSize?.sp ?? (isTab() ? 8.sp : 11.sp),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onValueChanged,
                ),
              ),
            ),
            if (displayArrow)
              const Positioned.fill(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 10),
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
    );
  }
}

class CustomDropdownButton2 extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final ValueChanged<Map<String, String?>>
      onChanged; // Modified to pass contractor id and name
  final String sessionId;
  final String positionId;
  final bool? showContractorInitials;
  final bool? isMenuOption;
  final GestureTapDownCallback? onMenuClick;

  const CustomDropdownButton2(
      {super.key,
      required this.selectedValue,
      required this.sessionId,
      this.showContractorInitials,
      required this.positionId,
      required this.onChanged,
      required this.heading,
      this.isMenuOption,
      this.onMenuClick});

  @override
  _CustomDropdownButton2State createState() => _CustomDropdownButton2State();
}

class _CustomDropdownButton2State extends State<CustomDropdownButton2> {
  List<String> contractorNames = [];
  String searchQuery = "";
  var contractorsSearchList = <Contractor>[].obs;
  bool isDropdownOpen = false;
  bool isLoading = false;
  bool hasFetchedContractors = false;

  @override
  void initState() {
    super.initState();
    // Pre-fetch data when the widget initializes
    _fetchContractorsOnInit();
  }

  // Handle updates to widget parameters
  @override
  void didUpdateWidget(CustomDropdownButton2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionId != widget.sessionId ||
        oldWidget.positionId != widget.positionId) {
      // Reset flags and clear old data when parameters change
      setState(() {
        hasFetchedContractors = false;
        contractorsSearchList.clear();
        contractorNames.clear();
      });
      _fetchContractorsOnInit(); // Re-fetch with new parameters
    }
  }

  // Helper method to initiate fetching
  void _fetchContractorsOnInit() {
    if (!hasFetchedContractors) {
      _fetchContractors(
        sessionId: widget.sessionId,
        positionId: widget.positionId,
      );
    }
  }

  Future<void> _fetchContractors(
      {required String sessionId, required String positionId}) async {
    if (hasFetchedContractors) {
      return; // Prevent fetching contractors again if already fetched
    }
    setState(() {
      isLoading = true;
    });

    await hitSearchContractor(sessionId: sessionId, positionId: positionId);

    if (!mounted) return; // Check again after the async call

    setState(() {
      contractorNames = contractorsSearchList
          .map((c) => '${c.firstName} ${c.lastName}')
          .toList();
      isLoading = false;
      hasFetchedContractors = true; // Set to true after fetching contractors
    });
  }

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (widget.heading ?? "").isNotEmpty,
          child: Text(
            widget.heading ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? 5 : 0),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isDropdownOpen = !isDropdownOpen;
                    // if (isDropdownOpen) {
                    //   _fetchContractors(
                    //       sessionId: widget.sessionId,
                    //       positionId: widget
                    //           .positionId); // Fetch contractors when dropdown opens
                    // }
                  });
                },
                child: Container(
                  height: 6.h,
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 0.8),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.selectedValue ?? "Select Contractor",
                        style: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: ((widget.selectedValue ?? '') == '')
                                ? lightWhiteColor
                                : whiteColor),
                      ),
                      const Icon(Icons.keyboard_arrow_down,
                          color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.isMenuOption == true)
              SizedBox(
                width: 1.w,
              ),
            if (widget.isMenuOption == true)
              InkWell(
                onTapDown: widget.onMenuClick,
                child: const Icon(
                  Icons.more_vert_rounded,
                  color: whiteColor,
                  size: 26,
                ),
              )
          ],
        ),
        if (isDropdownOpen) ...[
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator()) // Show loader when fetching
              : contractorNames.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "No Options found",
                        style: TextStyle(color: whiteColor, fontSize: 14.sp),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                          color: blackColor,
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(8)),
                      constraints: const BoxConstraints(
                          minWidth: double.infinity, maxHeight: 250),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: contractorNames.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final contractor = contractorsSearchList[
                              index]; // Store the selected contractor
                          return ListTile(
                            dense: true,
                            title: CustomText(
                              text: widget.showContractorInitials ?? false
                                  ? "${contractor.firstName ?? ""} ${contractor.lastName?.substring(0, 1) ?? ""}"
                                  : "${contractor.firstName ?? ""} ${contractor.lastName ?? ""}",
                              textSize: 10,
                              textColor: whiteColor,
                            ),
                            onTap: () {
                              // When contractor is selected, pass both the id and the name
                              widget.onChanged({
                                'id': contractor.id,
                                'name':
                                    '${contractor.firstName} ${contractor.lastName}',
                              });
                              setState(() {
                                isDropdownOpen = false;
                              });
                            },
                          );
                        },
                      ),
                    ),
        ],
      ],
    );
  }

  Future<void> hitSearchContractor(
      {required String sessionId, required String positionId}) async {
    String url =
        "${ApiUrls.getAppliedContractors}sessionId=$sessionId&positionId=$positionId";

    await DioClient().get(url).then((value) async {
      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          contractorsSearchList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}

class CustomInlineDropdown extends StatefulWidget {
  final List<String> items;
  final String selectedValue;
  final ValueChanged<String> onChanged;
  final double? customHeight;
  final double? customWidth;
  final double? fontSize;
  final Color textColor;
  final Color dropdownColor;
  final bool showBorder;

  const CustomInlineDropdown({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.customHeight,
    this.customWidth,
    this.fontSize,
    this.textColor = Colors.white,
    this.dropdownColor = Colors.white,
    this.showBorder = false,
  });

  @override
  State<CustomInlineDropdown> createState() => _CustomInlineDropdownState();
}

class _CustomInlineDropdownState extends State<CustomInlineDropdown> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  // final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // _focusNode.addListener(() {
    if (_overlayEntry != null) {
      _removeDropdown();
    }
    // });
  }

  void _showDropdown(BuildContext context) {
    if (_overlayEntry != null) {
      _removeDropdown();
      return;
    }
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 2),
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: 160, // 4 items × 40 height
                  minWidth: size.width),
              child: Container(
                padding: EdgeInsets.zero,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: widget.items.map((item) {
                    return SizedBox(
                      height: size.height,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: Size(size.width, 0.5),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          widget.onChanged(item);
                          _removeDropdown();
                        },
                        child: CustomText(
                          text: item,
                          textAlign: TextAlign.center,
                          textSize: widget.fontSize ?? 10,
                          textColor: blackColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeDropdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: () => _showDropdown(context),
        child: Container(
          height: widget.customHeight ?? 6.h,
          width: widget.customWidth,
          decoration: BoxDecoration(
            border:
                widget.showBorder ? Border.all(color: widget.textColor) : null,
            borderRadius: BorderRadius.circular(5),
          ),
          alignment: Alignment.center,
          child: CustomText(
            textAlign: TextAlign.center,
            text: widget.selectedValue,
            textColor: widget.textColor,
            textSize: widget.fontSize ?? 10,
          ),
        ),
      ),
    );
  }
}

class CustomDropdownButtonFormField<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T) itemValue;
  final String Function(T) itemText;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? heading;
  final String? suggestion;
  final bool showIcon;
  final bool hasBorder;
  final Color borderColor;
  final double borderWidth;
  final Color dropdownBgColor;
  final EdgeInsetsGeometry? customPadding;
  final double? customHeight;
  final double? customWidth;
  final double? fontSize;
  final bool setCenter;
  final bool isSearchable;
  final String? searchHint;

  const CustomDropdownButtonFormField({
    super.key,
    required this.items,
    required this.itemValue,
    required this.itemText,
    this.value,
    required this.onChanged,
    this.heading,
    this.suggestion,
    this.showIcon = true,
    this.hasBorder = true,
    this.borderColor = Colors.white,
    this.borderWidth = 0.8,
    this.dropdownBgColor = Colors.white,
    this.customPadding,
    this.customHeight,
    this.customWidth,
    this.fontSize,
    this.setCenter = false,
    this.isSearchable = false,
    this.searchHint,
  });

  @override
  State<CustomDropdownButtonFormField<T>> createState() =>
      _CustomDropdownButtonFormFieldState<T>();
}

class _CustomDropdownButtonFormFieldState<T>
    extends State<CustomDropdownButtonFormField<T>> {
  final TextEditingController _searchController = TextEditingController();
  List<T> filteredItems = [];
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  bool _isDropdownOpen = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    _searchController.addListener(_onSearchChanged);
    _focusNode.addListener(_onFocusChanged);

    // Initialize with current value if exists
    if (widget.value != null) {
      final selectedItem = widget.items.firstWhere(
        (item) => widget.itemValue(item) == widget.value,
        orElse: () => widget.items.first,
      );
      _searchController.text = widget.itemText(selectedItem);
    }
  }

  @override
  void didUpdateWidget(covariant CustomDropdownButtonFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value != null) {
        final selectedItem = widget.items.firstWhere(
          (item) => widget.itemValue(item) == widget.value,
          orElse: () => widget.items.first,
        );
        _searchController.text = widget.itemText(selectedItem);
      } else {
        _searchController.clear();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && !_isDropdownOpen) {
      _showOverlay();
      setState(() {
        _isDropdownOpen = true;
      });
    } else if (!_focusNode.hasFocus && _isDropdownOpen) {
      _removeOverlay();
      setState(() {
        _isDropdownOpen = false;
      });
    }
  }

  void _onSearchChanged() {
    setState(() {
      filteredItems = widget.items.where((item) {
        final itemText = widget.itemText(item).toLowerCase();
        return itemText.contains(_searchController.text.toLowerCase());
      }).toList();
    });

    if (_isDropdownOpen) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _removeOverlay();
      _focusNode.unfocus();
    } else {
      _showOverlay();
      FocusScope.of(context).requestFocus(_focusNode);
    }
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
    });
  }

  void _showOverlay() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 5),
          child: Material(
            elevation: 4,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: widget.dropdownBgColor,
                borderRadius: BorderRadius.circular(5),
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  return ListTile(
                    title: Text(
                      widget.itemText(item),
                      style: TextStyle(
                        fontSize: widget.fontSize?.sp ?? 11.sp,
                        color: Colors.black,
                      ),
                    ),
                    onTap: () {
                      widget.onChanged(widget.itemValue(item));
                      _searchController.text = widget.itemText(item);
                      _removeOverlay();
                      _focusNode.unfocus();
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.heading != null && widget.heading!.isNotEmpty)
            Text(
              widget.heading!,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w300,
                fontSize: 12.sp,
              ),
            ),
          SizedBox(
              height: (widget.heading != null && widget.heading!.isNotEmpty)
                  ? 0.3.h
                  : 0),
          SizedBox(
            height: widget.customHeight ?? 6.h,
            width: widget.customWidth ??
                (MediaQuery.of(context).orientation == Orientation.portrait
                    ? double.infinity
                    : MediaQuery.of(context).size.width * 0.8),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: widget.hasBorder
                        ? Border.all(
                            color: widget.borderColor,
                            width: widget.borderWidth,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(5),
                    color: widget.dropdownBgColor,
                  ),
                  padding: widget.customPadding ??
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: widget.isSearchable
                      ? TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          decoration: InputDecoration(
                            // isDense: true,
                            hintText: _searchController.text.isEmpty
                                ? (widget.suggestion ?? widget.searchHint)
                                : null,
                            hintStyle: TextStyle(
                              color: dimGray,
                              fontSize: widget.fontSize?.sp ?? 12.sp,
                            ),
                            border: InputBorder.none,
                            suffixIcon: widget.showIcon
                                ? IconButton(
                                    icon: Icon(
                                      _isDropdownOpen
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: Colors.white,
                                    ),
                                    onPressed: _toggleDropdown,
                                  )
                                : null,
                          ),
                          style: TextStyle(
                            fontSize: widget.fontSize?.sp ?? 12.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            height: 1.0,
                          ),
                          onChanged: (value) {
                            setState(() {
                              filteredItems = widget.items.where((item) {
                                final itemText =
                                    widget.itemText(item).toLowerCase();
                                return itemText.contains(value.toLowerCase());
                              }).toList();
                            });
                          },
                          onTap: () {
                            if (!_isDropdownOpen) {
                              _toggleDropdown();
                            }
                          },
                        )
                      : GestureDetector(
                          onTap: _toggleDropdown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.value != null
                                      ? widget.itemText(widget.items.firstWhere(
                                          (item) =>
                                              widget.itemValue(item) ==
                                              widget.value))
                                      : widget.suggestion ?? '',
                                  style: TextStyle(
                                    fontSize: widget.fontSize?.sp ?? 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: widget.value != null
                                        ? Colors.white
                                        : Colors.grey,
                                    height: 1.0,
                                  ),
                                  textAlign: widget.setCenter
                                      ? TextAlign.center
                                      : TextAlign.left,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (widget.showIcon)
                                Icon(
                                  _isDropdownOpen
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: Colors.white,
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
