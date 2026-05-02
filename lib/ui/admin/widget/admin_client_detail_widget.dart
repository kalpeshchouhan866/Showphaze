import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/widget/event_billing_details.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminClientDetailWidget extends StatefulWidget {
  final ClientDetails clientDetails;
  final List<Client?> clients;

  const AdminClientDetailWidget(
      {super.key, required this.clientDetails, required this.clients});

  @override
  State<AdminClientDetailWidget> createState() =>
      _AdminClientDetailWidgetState();
}

class _AdminClientDetailWidgetState extends State<AdminClientDetailWidget> {
  bool isClientDetailsExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              isClientDetailsExpanded = !isClientDetailsExpanded;
            });
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                  text: "Client Details", textColor: whiteColor, textSize: 12),
              SizedBox(width: 1.w),
              InkWell(
                onTap: () {
                  setState(() {
                    isClientDetailsExpanded = !isClientDetailsExpanded;
                  });
                },
                child: Icon(
                  isClientDetailsExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: whiteColor,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        if (isClientDetailsExpanded) ...[
          SizedBox(height: 0.5.h),
          Wrap(
            children: [
              ...() {
                // Remove duplicates based on client ID
                final seenIds = <String>{};
                final uniqueClients = widget.clients
                    .where((client) => client != null && client.id != null)
                    .where((client) {
                  if (seenIds.contains(client?.id)) {
                    return false;
                  }
                  seenIds.add(client?.id ?? "");
                  return true;
                }).toList();

                return uniqueClients.asMap().entries.map((entry) {
                  final index = entry.key;
                  final client = entry.value;
                  String displayName;
                  if ((client?.companyName?.isNotEmpty ?? false)) {
                    displayName = client!.companyName!;
                  } else {
                    displayName =
                        "${client?.firstName ?? ""} ${client?.lastName ?? ""}"
                            .trim();
                  }

                  bool isLast = index == (uniqueClients.length - 1);

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTapDown: (TapDownDetails details) {
                          final RenderBox overlay = Overlay.of(context)
                              .context
                              .findRenderObject() as RenderBox;

                          showMenu(
                            color: blackColor,
                            position: RelativeRect.fromRect(
                              details.globalPosition & const Size(40, 40),
                              Offset.zero & overlay.size,
                            ),
                            context: context,
                            items: [
                              PopupMenuItem(
                                  height: 0,
                                  child: Row(
                                    children: [
                                      const CustomText(
                                        text: "Name: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text:
                                            "${client?.firstName ?? ""} ${client?.lastName ?? ""}",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )
                                    ],
                                  )),
                              PopupMenuItem(
                                  height: 0,
                                  child: Row(
                                    children: [
                                      const CustomText(
                                        text: "Email: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text: client?.email ?? "",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )
                                    ],
                                  )),
                              PopupMenuItem(
                                  height: 0,
                                  child: Row(
                                    children: [
                                      const CustomText(
                                        text: "Mobile: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text: CustomWidgets.formatMobileNumber(
                                            client?.mobile ?? ""),
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )
                                    ],
                                  )),
                              if ((client?.companyName?.trim() ?? "")
                                  .isNotEmpty)
                                PopupMenuItem(
                                    height: 0,
                                    child: Row(
                                      children: [
                                        const CustomText(
                                          text: "Company: ",
                                          textColor: pinkColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text: client?.companyName ?? "",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )
                                      ],
                                    )),
                            ],
                          );
                        },
                        child: CustomText(
                          underline: true,
                          text: displayName,
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                      if (!isLast)
                        const Text(
                          ', ',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                    ],
                  );
                }).toList();
              }(),
            ],
          ),
          SizedBox(height: 1.h),
          EventBillingDetails(clientDetails: widget.clientDetails)
        ],
      ],
    );
  }
}
