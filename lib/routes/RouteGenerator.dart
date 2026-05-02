import 'dart:developer';
import 'dart:math' hide log;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/admin_main_screen.dart';
import 'package:showphaze/ui/admin/configuration/admin_event_rate_list_detail_screen.dart';
import 'package:showphaze/ui/admin/configuration/admin_event_rate_list_screen.dart';
import 'package:showphaze/ui/admin/configuration/admin_media_gallary_screen.dart';
import 'package:showphaze/ui/admin/configuration/admin_safety_and_non_harassment_videos_screen.dart';
import 'package:showphaze/ui/admin/configuration/admin_text_templates_screen.dart';
import 'package:showphaze/ui/admin/configuration/tutorial_video_screen.dart';
import 'package:showphaze/ui/admin/contractors/contractor_video_status_screen.dart';
import 'package:showphaze/ui/admin/contractors/contractors_details_screen.dart';
import 'package:showphaze/ui/admin/contractors/contractors_screen.dart';
import 'package:showphaze/ui/admin/create_event/build_new_event_screen1.dart';
import 'package:showphaze/ui/admin/drawer/message_settings_screen.dart';
import 'package:showphaze/ui/admin/event_search/admin_event_search_screen.dart';
import 'package:showphaze/ui/admin/generate_qr/generate_qr_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_approved_estimate_position_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_approved_position_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_approved_reimbursement_positions.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_approved_reported_issue_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_approved_reported_positions.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_assign_coordinator_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_list_contractors.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_session_management_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/admin_sow_and_po_generate_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/approved_event_detail_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/admin_Reimbursement_sowpo.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/admin_reimbuersment.dart';
import 'package:showphaze/ui/admin/home/deposite_invoice/view/deposite_page.dart';
import 'package:showphaze/ui/admin/home/estimate/estimateAdminPositions.dart';
import 'package:showphaze/ui/admin/home/estimate/estimate_detail_screen.dart';
import 'package:showphaze/ui/admin/home/estimate/view_comments_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_postion_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_send_oppurtunity_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_view_oppurtunity_screen.dart';
import 'package:showphaze/ui/admin/home/pre_book_contractors/admin_pre_book_contractors_screen.dart';
import 'package:showphaze/ui/admin/home/save_draft/admin_save_draft_screen.dart';
import 'package:showphaze/ui/admin/logistics_quotes/logistics_quotes_detail_screen.dart';
import 'package:showphaze/ui/admin/logistics_quotes/logistics_quotes_screen.dart';
import 'package:showphaze/ui/admin/manage_airports/manage_airport_screen.dart';
import 'package:showphaze/ui/admin/message/admin_contractor_chat_screen.dart';
import 'package:showphaze/ui/admin/positions/positions_details_screen.dart';
import 'package:showphaze/ui/admin/positions/positions_screen.dart';
import 'package:showphaze/ui/admin/profile/admin_profile_screen.dart';
import 'package:showphaze/ui/admin/reports/admin_reports_screen.dart';
import 'package:showphaze/ui/admin/reports/assigned_by_users_report_screen.dart';
import 'package:showphaze/ui/admin/reports/payroll_report_screen.dart';
import 'package:showphaze/ui/admin/search_sow_and_po/admin_search_sow_and_po.dart';
import 'package:showphaze/ui/admin/users/user_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/client_details_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/coordinators_details_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/user_details_screen.dart';
import 'package:showphaze/ui/authentication/change_passswod_screen.dart';
import 'package:showphaze/ui/authentication/client_signup_screen.dart';
import 'package:showphaze/ui/authentication/delete_account_screen.dart';
import 'package:showphaze/ui/authentication/login_screen.dart';
import 'package:showphaze/ui/client_side/client_main_screen.dart';
import 'package:showphaze/ui/client_side/event_rate_list/client_event_rate_list_screen.dart';
import 'package:showphaze/ui/client_side/home/client_event_search_screen.dart';
import 'package:showphaze/ui/client_side/message/admin_chat_screen.dart';
import 'package:showphaze/ui/client_side/message/event_chat_screen.dart';
import 'package:showphaze/ui/client_side/profile/client_profile_screen.dart';
import 'package:showphaze/ui/create_event/build_your_event_screen_loggedin.dart';
import 'package:showphaze/ui/create_event/map_screen.dart';
import 'package:showphaze/ui/create_event/thank_you_screen.dart';
import 'package:showphaze/ui/home/in_app_browser.dart';
import 'package:showphaze/ui/home/messages/contractor_admin_chat_screen.dart';
import 'package:showphaze/ui/home/messages/contractor_event_chat_screen.dart';
import 'package:showphaze/ui/home/notesOneToOne/notesOneToOneScreen_message_screen.dart';
import 'package:showphaze/ui/home/notesOneToOne/notesOneToOne_screen.dart';
import 'package:showphaze/ui/home/notification/notification_screen.dart';
import 'package:showphaze/ui/home/oppertunities/new_opportunities_detail_screen.dart';
import 'package:showphaze/ui/home/profile/contractor_profile_screen.dart';
import 'package:showphaze/ui/home/resources/event_resources_screen.dart';
import 'package:showphaze/ui/home/scan_qr/controller/scan_qr_controller.dart';
import 'package:showphaze/ui/home/scan_qr/scan_qr_detail_screen.dart';
import 'package:showphaze/ui/home/schedule/schedule_list_screen.dart';
import 'package:showphaze/ui/home/schedule/widgets/request_reimbursement_screen.dart';
import 'package:showphaze/ui/home/terms&smsconsent/terms_sms_consent_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding_screen.dart';
import 'package:showphaze/ui/profile/edit_profile_screen_client.dart';
import 'package:showphaze/ui/profile/profile_screen.dart';
import 'package:showphaze/widgets/video_player_screen.dart';
import '../ui/admin/home/approved_events/admin_freelance_po_generate_screen.dart';
import '../ui/admin/home/approved_events/deduction_detail_screen.dart';
import '../ui/admin/home/approved_events/reimbursement_detail_screen.dart';
import '../ui/admin/home/approved_events/travel_day_screen.dart';
import '../ui/admin/onboarding_links/onboarding_links_screen.dart';
import '../ui/admin/home/new_request/event_deatil_screen.dart';
import '../ui/admin/message/admin_client_chat_screen.dart';
import '../ui/admin/message/admin_event_chat_screen.dart';
import '../ui/authentication/complete_forgot_password_screen.dart';
import '../ui/authentication/forgot_password_screen.dart';
import '../ui/authentication/login_option_screen.dart';
import '../ui/authentication/otp_verify_screen.dart';
import '../ui/authentication/security_pin_screen.dart';
import '../ui/authentication/splash_screen.dart';
import '../ui/client_side/home/action_require_detail_screen.dart';
import '../ui/client_side/home/client_event_detail_screen.dart';
import '../ui/client_side/home/client_session_information_screen.dart';
import '../ui/client_side/home/client_travel_day_screen.dart';
import '../ui/client_side/home/submitted_event_detail_screen.dart';
import '../ui/create_event/build_your_event_screen.dart';
import '../ui/freelance_ec/freelance_main_screen.dart';
import '../ui/freelance_ec/home/freelance_event_detail_screen.dart';
import '../ui/freelance_ec/home/freelance_session_detail_screen.dart';
import '../ui/freelance_ec/profile/freelance_profile_screen.dart';
import '../ui/home/document&contracts/document_contracts_screen.dart';
import '../ui/home/home_screen.dart';
import '../ui/home/oppertunities/opportunities_detail_screen.dart';
import '../ui/home/resources/content_detail_screen.dart';
import '../ui/home/resources/resources_detail_screen.dart';
import '../ui/home/scan_qr/scan_qr_detail_dialog.dart';
import '../ui/home/schedule/position_media_screen.dart';
import '../ui/home/schedule/report_issue_screen.dart';
import '../ui/home/schedule/schedule_detail_screen.dart';
import '../ui/home/schedule/schedule_sow_screen.dart';
import '../ui/profile/edit_profile_screen.dart';
import '../ui/profile/reported_issue_screen.dart';
import 'Routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;
    log("📍 RouteGenerator.generateRoute called with: ${settings.name}");

    // Handle deep link in RouteGenerator as well (for runtime navigation)
    if (settings.name != null && _isDeepLink(settings.name!)) {
      log("⚠️ Deep link caught in RouteGenerator: ${settings.name}");

      // Skip contractor signup URLs - they're handled by deep_link_service
      if (settings.name!.contains('/contractor-signup') ||
          settings.name!.contains('/contractor-invite')) {
        log("⚠️ Contractor signup/invite URL detected - checking login status");

        // Check if user is logged in
        final token =
            Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

        if (token.isEmpty) {
          log("✅ User NOT logged in - Bypassing Splash, going to Onboarding");
          // Parse the URI to get arguments
          final uri = Uri.parse(settings.name!);

          if (settings.name!.contains('/contractor-signup')) {
            final contractorId = uri.queryParameters['provisionalContractorId'];
            return PageRouteBuilder(
              settings: RouteSettings(
                  name: Routes.onboardingScreen,
                  arguments: {'provisionalContractorId': contractorId}),
              pageBuilder: (_, __, ___) => const OnboardingScreen(),
            );
          } else {
            // contractor-invite
            final inviteData = uri.queryParameters['data'];
            return PageRouteBuilder(
              settings: RouteSettings(
                  name: Routes.onboardingScreen,
                  arguments: {'contractorInviteData': inviteData}),
              pageBuilder: (_, __, ___) => const OnboardingScreen(),
            );
          }
        } else {
          log("⚠️ User IS logged in - Returning Splash to handle dialog logic");
          // Return splash screen to prevent navigation
          return PageRouteBuilder(
            settings: const RouteSettings(name: Routes.splashScreen),
            pageBuilder: (_, __, ___) => const SplashScreen(),
          );
        }
      }

      // Handle simple "open app" URLs for Play/Apple stores
      if (settings.name!.contains('/play') ||
          settings.name!.contains('/apple')) {
        log("✅ Open only deep link caught in RouteGenerator - returning Splash");
        return PageRouteBuilder(
          settings: const RouteSettings(name: Routes.splashScreen),
          pageBuilder: (_, __, ___) => const SplashScreen(),
        );
      }

      // Extract QR data
      final qrData = _extractQRData(settings.name!);

      if (qrData == null || qrData.isEmpty) {
        log("❌ No valid QR data in RouteGenerator");
        // Return error or splash
        return PageRouteBuilder(
          settings: const RouteSettings(name: Routes.splashScreen),
          pageBuilder: (_, __, ___) => const SplashScreen(),
        );
      }

      // Check if user is logged in
      try {
        final token =
            Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

        if (token.isEmpty) {
          // Not logged in
          DeepLinkService().storePendingQRData(qrData);
          log("🔗 Stored QR data from RouteGenerator, navigating to login");

          return PageRouteBuilder(
            settings: const RouteSettings(name: Routes.loginOptionScreen),
            pageBuilder: (_, __, ___) => const LoginOptionScreen(),
          );
        } else {
          // Logged in - DIRECTLY to ScanQrDetailScreen
          final userModel = Get.find<Storage>().restoreUserData();

          final role = userModel.userRole;
          if (role != "client" &&
              role != "superAdmin" &&
              role != "admin" &&
              role != "coordinator" &&
              role != "FreelanceEC") {
            log("✅ RouteGenerator: Direct to ScanQrDetailScreen");

            DeepLinkService().setDeepLinkFlag();

            return PageRouteBuilder(
              settings: RouteSettings(
                  name: Routes.scanQrDetailScreen,
                  arguments: {'qrData': qrData}),
              pageBuilder: (_, __, ___) =>
                  ScanQrDetailScreen(arguments: {'qrData': qrData}),
            );
          } else {
            DeepLinkService().getPendingQRData();
            if (role == "client") {
              return PageRouteBuilder(
                settings: RouteSettings(
                  name: Routes.clientMainScreen,
                ),
                pageBuilder: (_, __, ___) => ClientMainScreen(),
              );
            } else if (role == "FreelanceEC") {
              return PageRouteBuilder(
                settings: RouteSettings(
                  name: Routes.freelanceMainScreen,
                ),
                pageBuilder: (_, __, ___) => FreelanceMainScreen(),
              );
            } else if (role == "superAdmin" ||
                role == "admin" ||
                role == "coordinator") {
              return PageRouteBuilder(
                settings: RouteSettings(
                  name: Routes.adminHomeScreen,
                ),
                pageBuilder: (_, __, ___) => AdminMainScreen(),
              );
              // Get.offAllNamed(Routes.adminHomeScreen);
            } else {
              return PageRouteBuilder(
                settings: RouteSettings(
                  name: Routes.homeScreen,
                ),
                pageBuilder: (_, __, ___) => HomeScreen(),
              );
            }
          }
        }
      } catch (e) {
        log("❌ Error in RouteGenerator deep link handling: $e");
        return PageRouteBuilder(
          settings: const RouteSettings(name: Routes.splashScreen),
          pageBuilder: (_, __, ___) => const SplashScreen(),
        );
      }
    }

    Widget widgetScreen;
    switch (settings.name) {
      case Routes.splashScreen:
        widgetScreen = const SplashScreen();
        break;
      case Routes.loginScreen:
        widgetScreen = const LoginScreen();
        break;
      case Routes.clientSignupScreen:
        widgetScreen = const ClientSignupScreen();
        break;
      case Routes.onboardingScreen:
        widgetScreen = const OnboardingScreen();
        break;
      case Routes.termsAndSmsConsentScreen:
        widgetScreen = const TermsAndSmsConsentScreen();
        break;
      case Routes.homeScreen:
        widgetScreen = const HomeScreen();
        break;
      case Routes.opportunitiesDetailScreen:
        widgetScreen = const OpportunitiesDetailScreen();
        break;
      case Routes.newOpportunitiesDetailScreen:
        widgetScreen = const NewOpportunitiesDetailScreen();
        break;
      case Routes.scheduleDetailScreen:
        widgetScreen = const ScheduleDetailScreen();
        break;
      case Routes.positionMediaScreen:
        widgetScreen = const PositionMediaScreen();
        break;
      case Routes.reReimbursementScreen:
        widgetScreen = const ReimbursementRecordsPage();
        break;
      case Routes.reportIssueScreen:
        widgetScreen = const ReportIssueScreen();
        break;
      case Routes.securityPinScreen:
        widgetScreen = const SecurityPinScreen();
        break;
      case Routes.forgotPasswordScreen:
        widgetScreen = const ForgotPasswordScreen();
        break;
      case Routes.otpVerifyScreen:
        widgetScreen = const OtpVerifyScreen();
        break;
      case Routes.completeForgotPasswordScreen:
        widgetScreen = const CompleteForgotPasswordScreen();
        break;
      case Routes.scheduleSowScreen:
        widgetScreen = const ScheduleSowScreen();
        break;
      case Routes.contractorProfileScreen:
        widgetScreen = const ContractorProfileScreen();
        break;
      case Routes.scheduleListScreen:
        widgetScreen = const ScheduleListScreen();
        break;
      case Routes.resourceDetailScreen:
        widgetScreen = const ResourceDetailScreen();
        break;
      case Routes.contentDetailScreen:
        widgetScreen = const ContentDetailScreen();
        break;
      case Routes.profileScreen:
        widgetScreen = const ProfileScreen();
        break;
      case Routes.freelanceProfileScreen:
        widgetScreen = const FreelanceProfileScreen();
        break;
      case Routes.freelanceSessionDetailScreen:
        widgetScreen = const FreelanceSessionDetailScreen();
        break;
      case Routes.freelanceEventDetailScreen:
        widgetScreen = const FreelanceEventDetailScreen();
        break;
      case Routes.adminProfileScreen:
        widgetScreen = const AdminProfileScreen();
      case Routes.clientProfileScreen:
        widgetScreen = const ClientProfileScreen();
        break;
      case Routes.editProfileScreen:
        widgetScreen = const EditProfileScreen();
        break;
      case Routes.editProfileScreenClient:
        widgetScreen = const EditProfileScreenClient();
        break;
      case Routes.reportedIssueScreen:
        widgetScreen = const ReportedIssueScreen();
        break;
      case Routes.changePasswordScreen:
        widgetScreen = const ChangePasswordScreen();
        break;
      case Routes.loginOptionScreen:
        widgetScreen = const LoginOptionScreen();
        // widgetScreen = const DocumentAndContractsScreen();
        break;
      case Routes.deleteAccountScreen:
        widgetScreen = const DeleteAccountScreen();
        break;
      case Routes.buildYourEventScreen:
        widgetScreen = const BuildYourEventScreen();
        break;
      // case Routes.buildYourEventScreenLoggedin:
      //   widgetScreen = BuildYourEventScreenLoggedin(onBackTap: () {});
      //   break;
      case Routes.thankYouScreen:
        widgetScreen = const ThankYouScreen();
        break;
      case Routes.clientMainScreen:
        widgetScreen = const ClientMainScreen();
        break;

      case Routes.freelanceMainScreen:
        widgetScreen = const FreelanceMainScreen();
        break;

      case Routes.adminFreelancePoGenerateScreen:
        widgetScreen = const AdminFreelancePoGenerateScreen();
        break;

      case Routes.submittedEventDetailScreen:
        widgetScreen = const SubmittedEventDetailScreen();
        break;
      case Routes.actionRequireDetailScreen:
        widgetScreen = const ActionRequireDetailScreen();
        break;
      case Routes.clientEventDetailScreen:
        widgetScreen = const ClientEventDetailScreen();
        break;
      case Routes.clientSessionInfoScreen:
        widgetScreen = const ClientSessionInfoScreen();
        break;
      case Routes.eventChatScreen:
        widgetScreen = const EventChatScreen();
        break;

      case Routes.contractorEventChatScreen:
        widgetScreen = const ContractorEventChatScreen();
        break;
      case Routes.adminChatScreen:
        widgetScreen = const AdminChatScreen();
        break;

      case Routes.contractorAdminChatScreen:
        widgetScreen = const ContractorAdminChatScreen();
        break;

      ///Admin side screens
      case Routes.adminHomeScreen:
        widgetScreen = const AdminMainScreen();
        break;
      case Routes.eventDetailScreen:
        widgetScreen = const EventDetailScreen();
        break;

      case Routes.adminPositionScreen:
        widgetScreen = const AdminPositionScreen();
        break;
      case Routes.travelDayScreen:
        widgetScreen = const TravelDayScreen();
        break;
      // case Routes.clientTravelDayViewScreen:
      //   widgetScreen = const ClientTravelDayViewDialog();
      //   break;
      case Routes.reimbursementDetailScreen:
        widgetScreen = const ReimbursementDetailScreen();
        break;
      case Routes.deductionDetailScreen:
        widgetScreen = const DeductionDetailScreen();
        break;
      case Routes.estimatePositionsAdminScreen:
        widgetScreen = EstimatePositionAdminScreen(onBackTap: () {});
        break;
      case Routes.estimateDetailScreen:
        widgetScreen = const EstimateDetailScreen();
        break;
      case Routes.viewCommentsScreen:
        widgetScreen = const ViewCommentsScreen();
        break;
      case Routes.adminNotificationScreen:
        widgetScreen = const NotificationScreen();
        break;
      case Routes.notesScreen:
        widgetScreen = const NotesScreen();
        break;
      case Routes.notesOneToOneScreen:
        widgetScreen = const NotesOneToOneScreen();
        break;
      case Routes.notificationScreen:
        widgetScreen = const NotificationScreen();
        break;
      case Routes.adminEventChatScreen:
        widgetScreen = const AdminEventChatScreen();
        break;
      case Routes.adminClientChatScreen:
        widgetScreen = const AdminClientChatScreen();
        break;
      case Routes.adminContractorChatScreen:
        widgetScreen = const AdminContractorChatScreen();
        break;
      case Routes.messageSettingsScreen:
        widgetScreen = const MessageSettingsScreen();
        break;
      case Routes.mapScreen:
        widgetScreen = const MapScreen();
        break;
      case Routes.adminContractor:
        widgetScreen = const ContractorsScreen();
      case Routes.logisticsQuotesScreen:
        widgetScreen = const LogisticsQuotesScreen();
        break;
      case Routes.logisticsQuotesDetailScreen:
        widgetScreen = const LogisticsQuotesDetailScreen();
        break;
      case Routes.adminUsersScreen:
        widgetScreen = const UsersScreen();
        break;
      case Routes.adminTextTemplatesScreen:
        widgetScreen = const AdminTextTemplatesScreen();
        break;
      case Routes.adminHarassmentVideoScreen:
        widgetScreen = const AdminSafetyAndNonHarassmentVideosScreen();
        break;
      case Routes.tutorialVideoScreen:
        widgetScreen = const TutorialVideoScreen();
        break;
      case Routes.eventRateListScreen:
        widgetScreen = const AdminEventRateListScreen();
        break;
      case Routes.adminMediaGallaryScreen:
        widgetScreen = const AdminMediaGallaryScreen();
        break;
      case Routes.adminEventRateListDetailScreen:
        widgetScreen = const AdminEventRateListDetailScreen();
        break;
      case Routes.qrGenerationScreen:
        widgetScreen = const GenerateQRCodeScreen();
        break;
      case Routes.manageAiports:
        widgetScreen = const AdminAirportManagementScreen();
        break;
      case Routes.adminContractorVideoStatusScreen:
        widgetScreen = const VideoStatusScreen();
        break;
      case Routes.videoPlayerScreen:
        widgetScreen = const VideoPlayerScreen();
        break;
      case Routes.adminReportScreen:
        widgetScreen = const AdminReportsScreen();
        break;
      case Routes.assignedByUsersReportScreen:
        widgetScreen = const AssignedByUsersReportScreen();
        break;
      case Routes.payrollReportScreen:
        widgetScreen = const PayrollReportScreen();
        break;
      case Routes.adminCoordinatorsDetailsScreen:
        widgetScreen = const CoordinatorsDetailsScreen();
        break;
      case Routes.adminUsersDetailsScreen:
        widgetScreen = const UserDetailsScreen();
        break;
      case Routes.adminClientsDetailsScreen:
        widgetScreen = const ClientsDetailsScreen();
        break;
      case Routes.adminContractorsDetailsScreen:
        widgetScreen = const ContractorsDetailsScreen();
        break;
      case Routes.adminPositions:
        widgetScreen = const PositionsScreen();
        break;
      case Routes.adminPositionsDetailsScreen:
        widgetScreen = const PositionsDetailsScreen();
        break;
      case Routes.adminSendOppurtunityScreen:
        widgetScreen = const AdminSendOppurtunityScreen();
        break;
      case Routes.adminViewOppurtunityScreen:
        widgetScreen = const AdminViewOppurtunityScreen();
        break;
      case Routes.adminNewEventScreen:
        widgetScreen = AdminNewEventScreen(onBackTap: () {});
        break;
      case Routes.approvedEventDetailScreen:
        widgetScreen = const ApprovedEventDetailScreen();
        break;
      case Routes.adminApprovedPositionScreen:
        widgetScreen = const AdminApprovedPositionScreen();
        break;
      case Routes.adminReportedPositionsScreen:
        widgetScreen = const AdminReportedPositionsScreen();
        break;
      // case Routes.adminreimbursementPositionsScreen:
      //   widgetScreen = const AdminreimbursementPositionsScreen();
      //   break;
      case Routes.adminReimbursement:
        widgetScreen = AdminReimbursement();
        break;
      case Routes.adminSaveDraftScreen:
        widgetScreen = const AdminSaveDraftScreen();
        break;
      case Routes.adminPreBookContractorsScreen:
        widgetScreen = const AdminPreBookContractorsScreen();
        break;
      case Routes.adminEventSearchScreen:
        widgetScreen = const AdminEventSearchScreen();
        break;
      case Routes.clientEventSearchScreen:
        widgetScreen = const ClientEventSearchScreen();
        break;
      case Routes.adminReimbursementSOW:
        widgetScreen = const AdminReimbursementSOW();
        break;
      case Routes.adminApprovedEstimatePositionScreen:
        widgetScreen = const AdminApprovedEstimatePositionScreen();
        break;
      case Routes.adminAssignCoordinatorScreen:
        widgetScreen = const AdminAssignCoordinatorScreen();
        break;
      case Routes.adminSessionManagementScreen:
        widgetScreen = const AdminSessionManagementScreen();
        break;
      case Routes.adminSowAndPoGenerateScreen:
        widgetScreen = const AdminSowAndPoGenerateScreen();
        break;
      case Routes.adminApprovedReportedIssueScreen:
        widgetScreen = const AdminApprovedReportedIssueScreen();
        break;
      // case Routes.adminContractorListScreen:
      //   widgetScreen = const AdminContractosListScreen();
      //   break;
      case Routes.adminSearchSowAndPo:
        widgetScreen = const AdminSearchSowAndPo();
        break;
      case Routes.depositeScreen:
        widgetScreen = const DepositPage();
        break;
      case Routes.eventResourcesScreen:
        widgetScreen = const EventResourcesScreen();
        break;
      case Routes.gustoWebViewScreen:
        widgetScreen = const GustoWebViewScreen();
        break;
      case Routes.inAppBrowserScreen:
        final arguments = args as Map<String, dynamic>?;
        final url = arguments?['url'] as String? ?? '';
        final title = arguments?['title'] as String? ?? 'ShowPhaze';
        widgetScreen = InAppBrowserScreen(url: url, title: title);
        break;
      case Routes.scanQrDetailScreen:
        widgetScreen = ScanQrDetailScreen(arguments: args);
        break;
      case Routes.adminOnboardingLinksScreen:
        widgetScreen = const OnboardingLinksScreen();
        break;
      case Routes.clientEventRateListScreen:
        widgetScreen = const ClientEventRateListScreen();
        break;

      case Routes.documentAndContractsScreen:
        widgetScreen = const DocumentAndContractsScreen();
        break;

      default:
        widgetScreen = _errorRoute();
    }

    return PageRouteBuilder(
        settings: settings, pageBuilder: (_, __, ___) => widgetScreen);
  }

  static String? _extractQRData(String route) {
    try {
      Uri uri;

      if (route.startsWith('/?') || route.startsWith('/')) {
        uri = Uri.parse('https://dummy.com$route');
      } else {
        uri = Uri.parse(route);
      }

      final qrData = uri.queryParameters['data'];

      if (qrData != null && qrData.isNotEmpty) {
        log('✅ QR data extracted: ${qrData.substring(0, min(20, qrData.length))}...');
        return qrData;
      } else {
        log('⚠️ No QR data found in route');
        return null;
      }
    } catch (e) {
      log('❌ Error extracting QR data: $e');
      return null;
    }
  }

  static bool _isDeepLink(String route) {
    return route.startsWith('https://') ||
        route.startsWith('http://') ||
        route.startsWith('/?') ||
        (route.startsWith('/') && route.contains('?')) ||
        route.contains('email=true') ||
        route.contains('redirect=') ||
        route.contains('qr-data') ||
        route.contains('data=ey') ||
        route.contains('contractor-signup') ||
        route.contains('contractor-invite') ||
        route.contains('/play') ||
        route.contains('/apple');
  }

  static Widget _errorRoute() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: const Center(
        child: Text(
          'No such screen found in route generator',
        ),
      ),
    );
  }
}
