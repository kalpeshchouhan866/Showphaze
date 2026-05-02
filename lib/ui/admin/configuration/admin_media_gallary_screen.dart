import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/helper/media_viewer_helper.dart';
import 'package:showphaze/helper/thumbnail_preloader.dart';
import 'package:showphaze/network/model/position_media_model.dart';
import 'package:showphaze/ui/admin/controllers/admin_approved_event_resource_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/media_card_widget.dart';
import 'package:sizer/sizer.dart';

class AdminMediaGallaryScreen extends StatefulWidget {
  const AdminMediaGallaryScreen({super.key});

  @override
  State<AdminMediaGallaryScreen> createState() =>
      _AdminMediaGallaryScreenState();
}

class _AdminMediaGallaryScreenState extends State<AdminMediaGallaryScreen> {
  final AdminEventResourceController resourceController =
      Get.put(AdminEventResourceController());
  final ScrollController _scrollController = ScrollController();

  // Filter controllers
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;
  String _lastSearchValue = '';

  // Get event options for dropdown
  List<String> get eventOptions {
    return [
      'All Events',
      ...resourceController.eventsList
          .map((e) => e.eventName ?? '')
          .where((name) => name.isNotEmpty)
    ];
  }

  final List<String> sortOptions = [
    'Newest First',
    'Oldest First',
    'Name A-Z',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    searchController.addListener(_onSearchChanged);
    Future.delayed(Duration.zero, () {
      resourceController.hitGetAllMediaApi(sortField: 'aToz');
    });

    // Restore filter values from controller
    _restoreFilters();
  }

  void _restoreFilters() {
    // Restore event filter
    resourceController.selectedEventFilter.value =
        resourceController.selectedEventFilter.value;

    // Restore sort by
    resourceController.selectedSortByFilter.value =
        resourceController.selectedSortByFilter.value;

    // Restore search text
    searchController.text = resourceController.searchTextFilter.value;
    _lastSearchValue = resourceController.searchTextFilter.value;

    // Restore from date
    if (resourceController.fromDateFilter.value != null) {
      fromDateController.text = CustomWidgets.formattedStringDateYy(
        resourceController.fromDateFilter.value!.toIso8601String(),
      );
    }

    // Restore to date
    if (resourceController.toDateFilter.value != null) {
      toDateController.text = CustomWidgets.formattedStringDateYy(
        resourceController.toDateFilter.value!.toIso8601String(),
      );
    }
  }

  // Calculate active filter count
  int get filterCount {
    int count = 0;
    if (resourceController.selectedEventFilter.value != 'All Events') count++;
    if (resourceController.fromDateFilter.value != null) count++;
    if (resourceController.toDateFilter.value != null) count++;
    if (resourceController.searchTextFilter.value.isNotEmpty) count++;
    if (resourceController.selectedSortByFilter.value != 'Name A-Z') count++;
    return count;
  }

  @override
  void dispose() {
    resourceController.clearAllFilters();
    _scrollController.removeListener(_onScroll);
    searchController.removeListener(_onSearchChanged);
    _scrollController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreWithFilters();
    }
  }

  void _onSearchChanged() {
    final currentValue = searchController.text;

    if (currentValue == _lastSearchValue) return;

    _lastSearchValue = currentValue;
    resourceController.searchTextFilter.value = currentValue;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _applyFilters();
    });
  }

  String _getSortFieldValue() {
    switch (resourceController.selectedSortByFilter.value) {
      case 'Newest First':
        return 'newFirst';
      case 'Oldest First':
        return 'oldFirst';
      case 'Name A-Z':
        return 'aToz';
      default:
        return 'aToz';
    }
  }

  // ADD: Method to preload thumbnails after data loads
  void _preloadThumbnails() {
    // Extract video URLs from the media list
    final videoUrls = resourceController.allMediaList
        .where((m) =>
            m.fileName?.toLowerCase().endsWith('.mp4') == true ||
            m.fileName?.toLowerCase().endsWith('.mov') == true)
        .map((m) => m.url ?? '')
        .where((url) => url.isNotEmpty)
        .toList();

    if (videoUrls.isNotEmpty) {
      // Preload thumbnails in background (non-blocking)
      ThumbnailPreloader.preloadBatch(videoUrls, batchSize: 5);
    }
  }

  void _applyFilters() {
    // Get event ID if not "All Events"
    String? eventId;
    if (resourceController.selectedEventFilter.value != 'All Events') {
      final selectedEvent = resourceController.eventsList.firstWhere(
        (e) => e.eventName == resourceController.selectedEventFilter.value,
        orElse: () => EventModel(),
      );
      eventId = selectedEvent.sId;
    }

    // Format dates
    String? fromDate;
    String? toDate;

    if (resourceController.fromDateFilter.value != null) {
      fromDate =
          "${resourceController.fromDateFilter.value!.year}-${resourceController.fromDateFilter.value!.month.toString().padLeft(2, '0')}-${resourceController.fromDateFilter.value!.day.toString().padLeft(2, '0')}";

      // fromDate = CustomWidgets.formattedStringDateYy(
      //   resourceController.fromDateFilter.value!.toIso8601String(),
      // );
    }
    if (resourceController.toDateFilter.value != null) {
      toDate =
          "${resourceController.toDateFilter.value!.year}-${resourceController.toDateFilter.value!.month.toString().padLeft(2, '0')}-${resourceController.toDateFilter.value!.day.toString().padLeft(2, '0')}";

      // toDate = CustomWidgets.formattedStringDateYy(
      //   resourceController.toDateFilter.value!.toIso8601String(),
      // );
    }

    resourceController
        .hitGetAllMediaApi(
      search: resourceController.searchTextFilter.value.isNotEmpty
          ? resourceController.searchTextFilter.value
          : null,
      fromDate: fromDate,
      toDate: toDate,
      sortField: _getSortFieldValue(),
      eventId: eventId,
    )
        .then((_) {
      // ADD: Preload thumbnails after data is loaded
      _preloadThumbnails();
    });
  }

  void _loadMoreWithFilters() {
    // Get event ID if not "All Events"
    String? eventId;
    if (resourceController.selectedEventFilter.value != 'All Events') {
      final selectedEvent = resourceController.eventsList.firstWhere(
        (e) => e.eventName == resourceController.selectedEventFilter.value,
        orElse: () => EventModel(),
      );
      eventId = selectedEvent.sId;
    }

    // Format dates
    String? fromDate;
    String? toDate;
    if (resourceController.fromDateFilter.value != null) {
      fromDate = CustomWidgets.formattedStringDateYy(
        resourceController.fromDateFilter.value!.toIso8601String(),
      );
    }
    if (resourceController.toDateFilter.value != null) {
      toDate = CustomWidgets.formattedStringDateYy(
        resourceController.toDateFilter.value!.toIso8601String(),
      );
    }

    resourceController
        .hitGetAllMediaApi(
      loadMore: true,
      search: resourceController.searchTextFilter.value.isNotEmpty
          ? resourceController.searchTextFilter.value
          : null,
      fromDate: fromDate,
      toDate: toDate,
      sortField: _getSortFieldValue(),
      eventId: eventId,
    )
        .then((_) {
      // ADD: Preload thumbnails for newly loaded data
      _preloadThumbnails();
    });
  }

  // void _showUploadDialog() {
  //   UploadMediaDialog.show(
  //     context,
  //     onUpload: (files, caption, date, time) async {
  //       Get.back();
  //       await resourceController.uploadMedia(
  //         eventId: widget.eventId,
  //         files: files,
  //         caption: caption,
  //         date: date,
  //         time: time,
  //       );
  //       MediaCardWidget.clearThumbnailCache();
  //       // ADD: Preload thumbnails after upload
  //       _preloadThumbnails();
  //     },
  //   );
  // }

  Future<void> _selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: resourceController.fromDateFilter.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        resourceController.fromDateFilter.value = picked;
        fromDateController.text = CustomWidgets.formattedStringDateYy(
          picked.toIso8601String(),
        );
      });
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: resourceController.toDateFilter.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        resourceController.toDateFilter.value = picked;
        toDateController.text = CustomWidgets.formattedStringDateYy(
          picked.toIso8601String(),
        );
      });
    }
  }

  void _showFilterOptions(dynamic offset) {
    showMenu(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          enabled: false,
          padding: EdgeInsets.zero,
          child: Container(
            width: 80.w,
            constraints: BoxConstraints(
              maxHeight: 70.h,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(() => CustomDropdownButton(
                          items: eventOptions,
                          onChanged: (value) {
                            if (value != null) {
                              resourceController.selectedEventFilter.value =
                                  value;
                              Get.back();
                              _applyFilters();
                            }
                          },
                          heading: "Event",
                          selectedValue:
                              resourceController.selectedEventFilter.value,
                          suggestion: 'Select Event',
                        )),
                    const SizedBox(height: 16),

                    // From Date
                    InkWell(
                      onTap: () {
                        Get.back();
                        _selectFromDate(context).then((_) {
                          if (resourceController.fromDateFilter.value != null) {
                            _applyFilters();
                          }
                        });
                      },
                      child: CustomTextField(
                        contentPadding: const EdgeInsets.all(15),
                        borderColor: pinkColor,
                        heading: "From Date",
                        controller: fromDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // To Date
                    InkWell(
                      onTap: () {
                        Get.back();
                        _selectToDate(context).then((_) {
                          if (resourceController.toDateFilter.value != null) {
                            _applyFilters();
                          }
                        });
                      },
                      child: CustomTextField(
                        contentPadding: const EdgeInsets.all(15),
                        borderColor: pinkColor,
                        heading: "To Date",
                        controller: toDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sort By Dropdown
                    Obx(() => CustomDropdownButton(
                          items: sortOptions,
                          onChanged: (value) {
                            if (value != null) {
                              resourceController.selectedSortByFilter.value =
                                  value;
                              Get.back();
                              _applyFilters();
                            }
                          },
                          heading: "Sort By",
                          selectedValue:
                              resourceController.selectedSortByFilter.value,
                          suggestion: 'Select Sort',
                        )),
                    const SizedBox(height: 16),

                    // Clear All Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            fromDateController.clear();
                            toDateController.clear();
                            searchController.clear();
                            _lastSearchValue = '';
                            resourceController.clearAllFilters();
                          });
                          Get.back();
                          _applyFilters();
                        },
                        child: const CustomText(
                          text: "Clear all",
                          textColor: pinkColor,
                          textSize: 11,
                          underline: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
          child: Column(
        children: [
          CommonToolBar(),
          SizedBox(
            height: 1.h,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CustomText(
                      text: "Media Gallery",
                      textColor: whiteColor,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          iscrossbtn: true,
                          controller: searchController,
                          onSumbit: (value) {
                            if ((value ?? "").isNotEmpty) {
                            } else {}
                            return null;
                          },
                          onChanged: (value) {
                            if ((value ?? "").isNotEmpty) {
                            } else {}
                            return null;
                          },
                          hintText: "Search caption",
                          prefixIcon: "assets/images/ic_search.png",
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      InkWell(
                        onTapDown: (details) {
                          _showFilterOptions(details.globalPosition);
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 48, // Fixed height in logical pixels
                              width: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF00FF),
                                    Color(0xFF8F00FF)
                                  ],
                                  begin: FractionalOffset(0.0, 0.0),
                                  end: FractionalOffset(1.0, 0.0),
                                  stops: [0.0, 1.0],
                                  tileMode: TileMode.clamp,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.filter_list,
                                  color: whiteColor,
                                  size: isTab() ? 3.4.h : 25,
                                ),
                              ),
                            ),
                            if (filterCount > 0)
                              Positioned(
                                top: -10,
                                right: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: pinkColor,
                                    border: Border.all(color: whiteColor),
                                  ),
                                  child: CustomText(
                                    text: filterCount.toString(),
                                    textSize: 9,
                                    textColor: whiteColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Obx(
                    () => Expanded(
                      child: RefreshIndicator(
                        backgroundColor: pinkColor,
                        color: whiteColor,
                        onRefresh: () async {
                          MediaCardWidget.clearThumbnailCache();
                          ThumbnailPreloader
                              .clearCache(); // ADD: Clear preloader cache
                          _applyFilters();
                        },
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            // Conditional Content - Grid or Empty State
                            if (resourceController.allMediaList.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.photo_library_outlined,
                                        color: whiteColor.withAlpha(100),
                                        size: 60,
                                      ),
                                      SizedBox(height: 2.h),
                                      const CustomText(
                                        text: "No media files found",
                                        textColor: whiteColor,
                                        textSize: 14,
                                      ),
                                      SizedBox(height: 1.h),
                                      const CustomText(
                                        text:
                                            "Try adjusting your filters or upload new media",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isTab() ? 3 : 2,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 0.8,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final media =
                                        resourceController.allMediaList[index];
                                    final isImage = media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.jpg') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.jpeg') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.png') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.gif') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.webp') ==
                                            true;

                                    final isVideo = media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.mp4') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.mov') ==
                                            true ||
                                        media.fileName
                                                ?.toLowerCase()
                                                .endsWith('.avi') ==
                                            true;

                                    return MediaCardWidget(
                                      key: ValueKey(media.sId),
                                      media: media,
                                      onTap: () {
                                        if (isImage) {
                                          MediaViewerHelper.showImageViewer(
                                              media.url ?? '');
                                        } else if (isVideo) {
                                          MediaViewerHelper
                                              .showVideoPlayerScreen(
                                                  media.url ?? '');
                                        }
                                      },
                                      onDelete: () {
                                        resourceController.deletePositionMedia(
                                            // eventId: widget.eventId,
                                            media.sId ?? '');
                                      },
                                      isContractor: false,
                                    );
                                  },
                                  childCount:
                                      resourceController.allMediaList.length,
                                ),
                              ),

                            if (resourceController.isLoadingMoreAllMedia.value)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: const Center(
                                    child: CupertinoActivityIndicator(
                                      color: whiteColor,
                                      radius: 15,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }
}
