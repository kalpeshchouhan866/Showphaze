import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/add_extra_email_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';

import '../../../../../widgets/custom_widgets.dart';

class SelectedEmail {
  final String id;
  final String name;
  final String email;
  final bool
      isClient; // true if from clientData, false if from extraContactEmail

  SelectedEmail({
    required this.id,
    required this.name,
    required this.email,
    required this.isClient,
  });
}

class SendClientEstimateWithEmailDialog {
  static void showClientEstimateWithEmailDialog(
    String estimateId,
    Function(Map<String, dynamic>) onSend,
    List<Client> clients,
    List<ExtraContactEmail> extraContactEmails,
    Function(dynamic responseData) onSuccess,
    List<EmailContact> emailContacts,
  ) {
    List<SelectedEmail> selectedEmails = [];
    showDialog(
        context: Get.context!,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                color: pinkColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            insetPadding: EdgeInsets.zero,
            backgroundColor: blackColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Center(
                      child: CustomText(
                        text: "Send Estimate Link",
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const CustomText(
                      text: "Select recipients to share this Estimate:",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                    CustomSearchableDropdown(
                      onChanged: (emails) {
                        selectedEmails = emails;
                      },
                      eventId: estimateId,
                      clients: clients,
                      extraContactEmails: extraContactEmails,
                      onSuccess: onSuccess,
                      emailContacts: emailContacts,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: CustomStrokeBtn(
                                onTap: () => Get.back(), title: "Close")),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              Get.back();

                              // Prepare response
                              final clientEmails = selectedEmails
                                  .where((e) => e.isClient)
                                  .map((e) => {
                                        "name": e.name,
                                        "email": CustomWidgets.sanitizeEmail(
                                            e.email),
                                      })
                                  .toList();
                              final clientIds = selectedEmails
                                  .where((e) => e.isClient)
                                  .map((e) => e.id)
                                  .where((id) => id.isNotEmpty)
                                  .toSet()
                                  .toList();
                              final estimateEmails = selectedEmails
                                  .where((e) => !e.isClient)
                                  .map((e) => {
                                        "name": e.name,
                                        "email": CustomWidgets.sanitizeEmail(
                                            e.email),
                                      })
                                  .toList();
                              onSend({
                                "clientEmails": clientEmails,
                                "clientIds": clientIds,
                                "estimateEmails": estimateEmails,
                              });
                            },
                            color: pinkColor,
                            title: "Send",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}

class CustomSearchableDropdown extends StatefulWidget {
  final Function(List<SelectedEmail>) onChanged;
  final bool? isDisableText;
  final String? eventId;
  final List<Client> clients;
  final List<ExtraContactEmail> extraContactEmails;
  final Function(dynamic responseData) onSuccess;
  final List<EmailContact> emailContacts;

  const CustomSearchableDropdown({
    super.key,
    required this.onChanged,
    this.isDisableText,
    this.eventId,
    required this.clients,
    required this.extraContactEmails,
    required this.onSuccess,
    required this.emailContacts,
  });

  @override
  State<CustomSearchableDropdown> createState() =>
      _CustomSearchableDropdownState();
}

class _CustomSearchableDropdownState extends State<CustomSearchableDropdown> {
  // final estimateController = Get.put(Estimatecontroller());

  final TextEditingController _controller = TextEditingController();
  final FocusNode node = FocusNode();
  List<Client> clientData = [];
  List<ExtraContactEmail> extraContactEmail = [];
  List<SelectedEmail> selectedEmails = [];
  List<SelectedEmail> filteredEmails = [];

  @override
  void initState() {
    node.addListener(_handleFocusChange);
    clientData = widget.clients;
    extraContactEmail = widget.extraContactEmails;

    // Remove duplicates and filter empty emails
    final uniqueClients = <String, Client>{};
    for (var client in clientData) {
      final email = client.email ?? "";
      if (email.isNotEmpty && !uniqueClients.containsKey(email)) {
        uniqueClients[email] = client;
      }
    }

    // By default, select all unique clientData emails
    selectedEmails = uniqueClients.values
        .map((c) => SelectedEmail(
              id: c.id ?? "",
              name: "${c.firstName ?? ""} ${c.lastName ?? ""}".trim(),
              email: c.email ?? "",
              isClient: true,
            ))
        .toList();

    // Pre-select estimate emails from emailContacts
    for (var contact in widget.emailContacts) {
      final email = contact.estimateEmail ?? "";
      if (email.isNotEmpty && !selectedEmails.any((e) => e.email == email)) {
        selectedEmails.add(SelectedEmail(
          id: contact.sId ?? "",
          name: contact.name ?? "",
          email: email,
          isClient: false,
        ));
      }
    }

    widget.onChanged(selectedEmails);
    super.initState();
    // Initially, filteredEmails is just clientData emails
    filteredEmails = selectedEmails.toList();
  }

  void _handleFocusChange() {
    setState(() {
      if (node.hasFocus) {
        // Create unique email map to avoid duplicates
        final uniqueEmails = <String, SelectedEmail>{};

        // Add clients
        for (var c in clientData) {
          final email = c.email ?? "";
          if (email.isNotEmpty && !uniqueEmails.containsKey(email)) {
            uniqueEmails[email] = SelectedEmail(
              id: c.id ?? "",
              name: "${c.firstName ?? ""} ${c.lastName ?? ""}".trim(),
              email: email,
              isClient: true,
            );
          }
        }

        // Add extra contact emails
        for (var e in extraContactEmail) {
          final email = e.email ?? "";
          if (email.isNotEmpty && !uniqueEmails.containsKey(email)) {
            uniqueEmails[email] = SelectedEmail(
              id: e.id ?? "",
              name: e.name ?? "",
              email: email,
              isClient: false,
            );
          }
        }

        // Add estimate email contacts
        for (var contact in widget.emailContacts) {
          final email = contact.estimateEmail ?? "";
          if (email.isNotEmpty && !uniqueEmails.containsKey(email)) {
            uniqueEmails[email] = SelectedEmail(
              id: contact.sId ?? "",
              name: contact.name ?? "",
              email: email,
              isClient: false,
            );
          }
        }

        filteredEmails = uniqueEmails.values.toList();
      } else {
        // When not focused, show only selected emails
        filteredEmails = selectedEmails;
      }
    });
  }

  void _removeEmail(SelectedEmail email) {
    setState(() {
      selectedEmails.removeWhere(
          (e) => e.email == email.email && e.isClient == email.isClient);
      widget.onChanged(selectedEmails);
    });
  }

  void _addEmail(SelectedEmail email) {
    if (!selectedEmails
        .any((e) => e.email == email.email && e.isClient == email.isClient)) {
      setState(() {
        selectedEmails.add(email);
        widget.onChanged(selectedEmails);
        _controller.clear();
      });
    } else {
      setState(() {
        selectedEmails.removeWhere(
            (e) => e.email == email.email && e.isClient == email.isClient);
        widget.onChanged(selectedEmails);
        _controller.clear();
      });
    }
  }

  void _clearAll() {
    setState(() {
      selectedEmails.clear();
      widget.onChanged(selectedEmails);
      if (node.hasFocus) {
        node.unfocus();
      }
    });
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
                        ...selectedEmails.map((email) => Chip(
                              backgroundColor: pinkColor,
                              label: CustomText(
                                text: email.name.isNotEmpty
                                    ? "${email.name} (${email.email})"
                                    : email.email,
                                textSize: 11,
                                textColor: whiteColor,
                              ),
                              deleteIcon: const Icon(Icons.close,
                                  size: 18, color: Colors.white),
                              onDeleted: () => _removeEmail(email),
                            )),
                        ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 50, maxWidth: 400),
                          child: TextField(
                            focusNode: node,
                            controller: _controller,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: "Type here to search email...",
                              hintStyle: TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            onChanged: (value) {
                              setState(() {
                                filteredEmails = [
                                  ...clientData
                                      .where((c) =>
                                          (c.email ?? "")
                                              .toLowerCase()
                                              .contains(value.toLowerCase()) ||
                                          ("${c.firstName} ${c.lastName ?? ""}"
                                              .toLowerCase()
                                              .contains(value.toLowerCase())))
                                      .map((c) => SelectedEmail(
                                            id: c.id ?? "",
                                            name:
                                                "${c.firstName} ${c.lastName ?? ""}",
                                            email: c.email ?? "",
                                            isClient: true,
                                          )),
                                  ...extraContactEmail
                                      .where((e) =>
                                          (e.email ?? "")
                                              .toLowerCase()
                                              .contains(value.toLowerCase()) ||
                                          (e.name ?? "")
                                              .toLowerCase()
                                              .contains(value.toLowerCase()))
                                      .map((e) => SelectedEmail(
                                            id: e.id ?? "",
                                            name: e.name ?? "",
                                            email: e.email ?? "",
                                            isClient: false,
                                          )),
                                  ...widget.emailContacts
                                      .where((contact) =>
                                          (contact.estimateEmail ?? "")
                                              .toLowerCase()
                                              .contains(value.toLowerCase()) ||
                                          (contact.name ?? "")
                                              .toLowerCase()
                                              .contains(value.toLowerCase()))
                                      .map((contact) => SelectedEmail(
                                            id: contact.sId ?? "",
                                            name: contact.name ?? "",
                                            email: contact.estimateEmail ?? "",
                                            isClient: false,
                                          )),
                                ];
                                // Remove already selected
                                filteredEmails.removeWhere((e) =>
                                    selectedEmails.any((sel) =>
                                        sel.email == e.email &&
                                        sel.isClient == e.isClient));
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _clearAll,
                  ),
                ],
              ),
              if (node.hasFocus)
                SizedBox(
                  height: 200,
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: whiteColor)),
                    child: ListView.builder(
                      itemCount: filteredEmails.length + 1,
                      itemBuilder: (context, index) {
                        if (index < filteredEmails.length) {
                          final email = filteredEmails[index];
                          final isSelected =
                              selectedEmails.any((e) => e.email == email.email)
                                  ? pinkColor.withAlpha(100)
                                  : Colors.transparent;
                          return Container(
                            color: isSelected,
                            child: ListTile(
                              title: CustomText(
                                text: email.name.isNotEmpty
                                    ? "${email.name} (${email.email})"
                                    : email.email,
                                textSize: 11,
                                textColor: whiteColor,
                              ),
                              onTap: () {
                                _addEmail(email);
                              },
                            ),
                          );
                        } else {
                          // Add new email option
                          return ListTile(
                            title: const CustomText(
                              text: "Add new email",
                              textSize: 11,
                              textColor: whiteColor,
                            ),
                            leading: const Icon(Icons.add, color: pinkColor),
                            onTap: () {
                              AddExtraEmailDialog.showAddExtraEmailDialog(
                                  widget.eventId ?? "", (responseData) {
                                if (responseData != null &&
                                    responseData['data'] != null &&
                                    responseData['data']
                                            ['extraContactEmails'] !=
                                        null) {
                                  var extraEmails = responseData['data']
                                      ['extraContactEmails'];
                                  widget.onSuccess(responseData);

                                  setState(() {
                                    filteredEmails.add(
                                      SelectedEmail(
                                        id: extraEmails.last['_id'],
                                        name: extraEmails.last['name'],
                                        email: extraEmails.last['email'],
                                        isClient: false,
                                      ),
                                    );
                                  });
                                }
                              });
                            },
                          );
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
