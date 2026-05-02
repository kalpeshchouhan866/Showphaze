import 'package:flutter/material.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class MultipleContractorSelectDropdown extends StatefulWidget {
  final List<Map<String, String?>> selectedContractors;
  final String? heading;
  final ValueChanged<List<Map<String, String?>>> onChanged;
  final bool isContractor;
  final String? contractorId;

  const MultipleContractorSelectDropdown({
    super.key,
    required this.selectedContractors,
    required this.onChanged,
    required this.heading,
    required this.isContractor,
    this.contractorId,
  });

  @override
  _MultipleContractorSelectDropdownState createState() =>
      _MultipleContractorSelectDropdownState();
}

class _MultipleContractorSelectDropdownState
    extends State<MultipleContractorSelectDropdown> {
  List<String> contractorNames = [];
  List<String> eventsNames = [];
  String searchQuery = "";

  var contractorsSearchList = <Contractor>[].obs;
  var filteredContractorsList = <Contractor>[].obs;
  var resourcesList = <ResourcesModel>[].obs;
  var filteredResourcesList = <ResourcesModel>[].obs;

  bool isDropdownOpen = false;
  bool isLoading = false;
  bool hasFetchedContractors = false;
  bool hasFetchedEvents = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _fetchContractors() async {
    if (hasFetchedContractors) return;
    setState(() => isLoading = true);
    await hitSearchContractor();
    setState(() {
      contractorNames = contractorsSearchList
          .map((c) => '${c.firstName} ${c.lastName}')
          .toList();
      filteredContractorsList.value = List.from(contractorsSearchList);
      isLoading = false;
      hasFetchedContractors = true;
    });
  }

  Future<void> _fetchEvents() async {
    setState(() => isLoading = true);
    await hitGetResourcesApi(widget.contractorId);
    setState(() {
      eventsNames = resourcesList.map((c) => '${c.eventName}').toList();
      filteredResourcesList.value = List.from(resourcesList);
      isLoading = false;
    });
  }

  void _filterSearchResults(String query) {
    setState(() {
      searchQuery = query;
      if (widget.isContractor) {
        filteredContractorsList.value =
            contractorsSearchList.where((contractor) {
          final fullName =
              '${contractor.firstName} ${contractor.lastName}'.toLowerCase();
          final email = contractor.email?.toLowerCase() ?? '';
          final phone = contractor.mobile?.toLowerCase() ?? '';

          return fullName.contains(query.toLowerCase()) ||
              email.contains(query.toLowerCase()) ||
              phone.contains(query.toLowerCase());
        }).toList();
      } else {
        filteredResourcesList.value = resourcesList.where((resource) {
          return resource.eventName
                  ?.toLowerCase()
                  .contains(query.toLowerCase()) ??
              false;
        }).toList();
      }
    });
  }

  void _toggleContractorSelection(Contractor contractor) {
    final selectedContractor = {
      'id': contractor.id,
      'name': '${contractor.firstName} ${contractor.lastName}',
    };

    final newList = List<Map<String, String?>>.from(widget.selectedContractors);

    if (widget.selectedContractors.any((c) => c['id'] == contractor.id)) {
      setState(() {
        newList.removeWhere((c) => c['id'] == contractor.id);
      });
    } else {
      newList.add(selectedContractor);
    }

    widget.onChanged(newList);
  }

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
        GestureDetector(
          onTap: () {
            final wasOpen = isDropdownOpen;
            setState(() {
              isDropdownOpen = !isDropdownOpen;
              if (!wasOpen && isDropdownOpen) {
                searchQuery = "";
                if (widget.isContractor) {
                  _fetchContractors();
                } else {
                  _fetchEvents();
                }
              }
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
                isDropdownOpen
                    ? Expanded(
                        child: TextFormField(
                          autofocus: true,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.sp,
                          ),
                          onChanged: _filterSearchResults,
                          decoration: InputDecoration(
                            counterText: "",
                            border: InputBorder.none,
                            hintText: "Search contractor...",
                            hintStyle: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      )
                    : Expanded(
                        child: widget.selectedContractors.isEmpty
                            ? Text(
                                widget.isContractor
                                    ? "Select Contractor"
                                    : "Select contractor first",
                                style: TextStyle(
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: widget.selectedContractors
                                      .map((contractor) {
                                    return Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        color: pinkColor,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        child: Row(
                                          children: [
                                            Text(
                                              contractor['name'] ?? '',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  widget.selectedContractors
                                                      .removeWhere((c) =>
                                                          c['id'] ==
                                                          contractor['id']);
                                                });
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                size: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                      ),
                Icon(
                  isDropdownOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
        if (isDropdownOpen && widget.isContractor)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(200),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white),
            ),
            constraints: const BoxConstraints(
              minHeight: 80,
              minWidth: double.infinity,
              maxHeight: 250,
            ),
            child: Obx(() => ListView.builder(
                  itemCount: filteredContractorsList.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final contractor = filteredContractorsList[index];
                    final isSelected = widget.selectedContractors
                        .any((c) => c['id'] == contractor.id);

                    return isSelected
                        ? _buildSelectedContractorInList(contractor)
                        : _buildUnselectedContractorItem(contractor);
                  },
                )),
          ),
      ],
    );
  }

  Widget _buildSelectedContractorInList(Contractor contractor) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: pinkColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.pink),
      ),
      child: ListTile(
        dense: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CustomText(
                overflow: TextOverflow.ellipsis,
                text: '${contractor.firstName} ${contractor.lastName}',
                textSize: 10,
                textColor: whiteColor,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                    text: "Phone: ", textSize: 9, textColor: greenColor),
                CustomText(
                  text:
                      CustomWidgets.formatMobileNumber(contractor.mobile ?? ""),
                  textSize: 9,
                  textColor: whiteColor,
                ),
              ],
            )
          ],
        ),
        subtitle: Row(
          children: [
            const CustomText(
                text: "Email: ", textSize: 9, textColor: greenColor),
            CustomText(
              text: contractor.email ?? "",
              textSize: 9,
              textColor: whiteColor,
            ),
          ],
        ),
        onTap: () => _toggleContractorSelection(contractor),

        // trailing: IconButton(
        //   icon: const Icon(Icons.close, color: Colors.white, size: 20),
        //   onPressed: () => _toggleContractorSelection(contractor),
        // ),
      ),
    );
  }

  Widget _buildUnselectedContractorItem(Contractor contractor) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white),
      ),
      child: ListTile(
        dense: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CustomText(
                overflow: TextOverflow.ellipsis,
                text: '${contractor.firstName} ${contractor.lastName}',
                textSize: 10,
                textColor: whiteColor,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                    text: "Phone: ", textSize: 9, textColor: greenColor),
                CustomText(
                  text:
                      CustomWidgets.formatMobileNumber(contractor.mobile ?? ""),
                  textSize: 9,
                  textColor: whiteColor,
                ),
              ],
            )
          ],
        ),
        subtitle: Row(
          children: [
            const CustomText(
                text: "Email: ", textSize: 9, textColor: greenColor),
            CustomText(
              text: contractor.email ?? "",
              textSize: 9,
              textColor: whiteColor,
            ),
          ],
        ),
        onTap: () => _toggleContractorSelection(contractor),
      ),
    );
  }

  Future<void> hitSearchContractor() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    String url = ApiUrls.getContractors;

    await DioClient().get(url).then((value) async {
      Get.back();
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

  hitGetResourcesApi(String? id) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    await DioClient().get("${ApiUrls.getContractorEventV3}/$id").then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<ResourcesModel>.fromJson(
            value.data, (json) => ResourcesModel.fromJson(json));
        resourcesList.value = response.data ?? [];
      }
    });
  }
}
