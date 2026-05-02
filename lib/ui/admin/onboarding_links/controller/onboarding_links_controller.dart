import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor_type_link_model.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class EditableLink {
  String? contractorType;
  TextEditingController linkController;
  String? id;

  EditableLink({
    this.contractorType,
    String? link,
    this.id,
  }) : linkController = TextEditingController(text: link);

  void dispose() {
    linkController.dispose();
  }
}

class OnboardingLinksController extends GetxController {
  var isLoading = false.obs;
  var contractorTypeLinks = <ContractorTypeLink>[].obs;
  var isEditMode = false.obs;
  var editableLinks = <EditableLink>[].obs;

  final List<String> contractorTypes = ['1099', 'V.C.', 'W2'];
  var isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchContractorTypeLinks();
  }

  @override
  void onClose() {
    for (var link in editableLinks) {
      link.dispose();
    }
    super.onClose();
  }

  Future<void> fetchContractorTypeLinks(
      {bool showLoader = true, bool hideLoader = true}) async {
    try {
      if (showLoader) {
        isLoading.value = true;
      }
      if (!hideLoader) {
        CustomWidgets.showLoader();
      }

      await DioClient().get(ApiUrls.getContractorTypeLinks).then((value) {
        if (value != null && value.statusCode == 200) {
          final linksResponse =
              ContractorTypeLinksResponse.fromJson(value.data);
          contractorTypeLinks.value = linksResponse.data;
        } else {
          CustomWidgets.errorSnackBar(
            content: 'Failed to fetch onboarding links',
          );
        }
      });
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: 'An error occurred while fetching onboarding links',
      );
    } finally {
      if (showLoader) {
        isLoading.value = false;
      }
      if (!hideLoader) {
        CustomWidgets.hideLoader();
      }
    }
  }

  void copyLinkToClipboard(String link) {
    Clipboard.setData(ClipboardData(text: link));
    CustomWidgets.successSnackBar(
      content: 'Link copied to clipboard',
    );
  }

  void toggleEditMode() {
    isEditMode.value = !isEditMode.value;

    if (isEditMode.value) {
      // Enter edit mode - convert current links to editable format
      editableLinks.clear();
      for (var link in contractorTypeLinks) {
        editableLinks.add(EditableLink(
          contractorType: link.contractorType,
          link: link.link,
          id: link.id,
        ));
      }
    } else {
      // Exit edit mode - clear editable links
      for (var link in editableLinks) {
        link.dispose();
      }
      editableLinks.clear();
    }
  }

  void addNewLink() {
    // Validate existing links before adding new one
    if (!_validateLinks(showError: true)) {
      return;
    }

    editableLinks.add(EditableLink(
      contractorType:
          null, // Start with null to force selection or default to available
      link: '',
    ));
  }

  bool isContractorTypeAvailable(String type, EditableLink currentLink) {
    for (var link in editableLinks) {
      // Case insensitive comparison (e.g., 'w2' vs 'W2')
      if (link != currentLink &&
          (link.contractorType?.toLowerCase() == type.toLowerCase())) {
        return false;
      }
    }
    return true;
  }

  bool _validateLinks({bool showError = false}) {
    // Check for duplicate contractor types
    Set<String> usedTypes = {};

    for (int i = 0; i < editableLinks.length; i++) {
      final link = editableLinks[i];

      // Check if contractor type is selected
      if (link.contractorType == null || link.contractorType!.isEmpty) {
        if (showError) {
          CustomWidgets.errorSnackBar(
            content: 'Please select contractor type for all links',
          );
        }
        return false;
      }

      // Check for duplicate contractor types
      if (usedTypes.contains(link.contractorType)) {
        if (showError) {
          CustomWidgets.errorSnackBar(
            content: 'This contractor type is already used',
          );
        }
        return false;
      }
      usedTypes.add(link.contractorType!);

      // Check if link URL is provided
      if (link.linkController.text.trim().isEmpty) {
        if (showError) {
          CustomWidgets.errorSnackBar(
            content: 'Link url is required',
          );
        }
        return false;
      }

      // Basic URL validation
      final urlText = link.linkController.text.trim();
      if (!urlText.startsWith('http://') && !urlText.startsWith('https://')) {
        if (showError) {
          CustomWidgets.errorSnackBar(
            content:
                'Please enter a valid URL (must start with http:// or https://)',
          );
        }
        return false;
      }
    }

    return true;
  }

  void removeLink(int index) {
    if (index >= 0 && index < editableLinks.length) {
      editableLinks[index].dispose();
      editableLinks.removeAt(index);
    }
  }

  Future<void> saveLinks() async {
    // Validate all links before saving
    if (!_validateLinks(showError: true)) {
      return;
    }

    try {
      isSaving.value = true;
      CustomWidgets.showLoader();

      // Prepare payload
      List<Map<String, dynamic>> linkData = [];

      for (var link in editableLinks) {
        Map<String, dynamic> linkMap = {
          'contractorType':
              link.contractorType == 'W2' ? 'w2' : link.contractorType,
          'link': link.linkController.text.trim(),
        };

        // Add ID if it exists (for existing links)
        if (link.id != null && link.id!.isNotEmpty) {
          linkMap['_id'] = link.id;
        }

        linkData.add(linkMap);
      }

      final payload = {'linkData': linkData};

      // Make API call
      await DioClient()
          .put(ApiUrls.addContractorTypeLink, payload)
          .then((value) {
        if (value != null && value.statusCode == 200) {
          CustomWidgets.hideLoader();
          CustomWidgets.successSnackBar(
            content: value.data['message'] ?? 'Links saved successfully',
          );

          // Exit edit mode
          isEditMode.value = false;
          for (var link in editableLinks) {
            link.dispose();
          }
          editableLinks.clear();

          // Refresh the links from API
          fetchContractorTypeLinks(showLoader: false);
        } else {
          CustomWidgets.hideLoader();
          CustomWidgets.errorSnackBar(
            content: 'Failed to save links',
          );
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(
        content: 'An error occurred while saving links',
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteLinkInViewMode(
      String linkId, String contractorType) async {
    // Show confirmation dialog using CustomAlertDialog
    CustomAlertDialog.showAlertDialog(
      title: 'Warning',
      subTitle: 'Are you sure, you wish to delete this link?',
      btnText: 'Delete',
      onTap: () async {
        Get.back();
        await _performDelete(linkId);
      },
    );
  }

  Future<void> _performDelete(String linkId) async {
    try {
      CustomWidgets.showLoader();

      // Make API call to delete endpoint
      await DioClient().put(
          '${ApiUrls.deleteContractorTypeLink}?id=$linkId', {}).then((value) {
        if (value != null && value.statusCode == 200) {
          CustomWidgets.hideLoader();
          CustomWidgets.successSnackBar(
            content: value.data['message'] ?? 'Link deleted successfully',
          );

          // Refresh the links from API
          fetchContractorTypeLinks(showLoader: false);
        } else {
          CustomWidgets.hideLoader();
          CustomWidgets.errorSnackBar(
            content: 'Failed to delete link',
          );
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(
        content: 'An error occurred while deleting link',
      );
    }
  }
}
