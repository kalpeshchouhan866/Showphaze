import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/ui/client_side/event_rate_list/controller/client_event_rate_list_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import 'package:sizer/sizer.dart';

class ClientConfigurationScreen extends StatefulWidget {
  const ClientConfigurationScreen({super.key});

  @override
  State<ClientConfigurationScreen> createState() =>
      _ClientConfigurationScreenState();
}

class _ClientConfigurationScreenState extends State<ClientConfigurationScreen>
    with SingleTickerProviderStateMixin {
  final ClientEventRateListController controller =
      Get.put(ClientEventRateListController());
  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      controller.fetchRateListByCityForClientSide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: CustomBackgroundContainer(
          child: Column(
            children: [
              CommonHeading(),
              const Center(
                  child: CustomText(
                text: "Configuration",
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 20,
              )),
              SizedBox(
                height: 1.5.h,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: pinkColor),
                ),
                child: ListTile(
                  title: const CustomText(
                    text: "Tutorial Videos",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w500,
                    textSize: 14,
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: whiteColor,
                  ),
                  onTap: () {
                    Get.toNamed(Routes.tutorialVideoScreen);
                  },
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: pinkColor),
                ),
                child: ListTile(
                  title: const CustomText(
                    text: "Event Rate List",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w500,
                    textSize: 14,
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: whiteColor,
                  ),
                  onTap: () async {
                    final data = controller.clientEventRateList;
                    await ApiService.downloadRateListPDF(
                        fileName: 'Rate-List',
                        additionalData: {
                          "isMaster": data.first.isMaster,
                          "clientId": data.first.clientId,
                          "id": data.first.id,
                          "forClient": true,
                          "visibility": {
                            "showAbvr": true,
                            "showOnlyAppliedRate":
                                !(data.first.isDefaultRateVisibleToClient ??
                                    false),
                            "showClientRate": true,
                            "showDescription": true,
                            "showIntegrationRate":
                                data.first.includeIntegrationRate,
                            "showPayrollCost": false,
                            "showPremiumTier": data.first.isPremiumTierVisible,
                            "showProfit": false,
                            "showTechRate": false,
                            "showTier1": data.first.isTier1Visible,
                            "showTier2": data.first.isTier2Visible,
                            "showTier3": data.first.isTier3Visible,
                          },
                        });
                    // Get.toNamed(Routes.clientEventRateListScreen);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
