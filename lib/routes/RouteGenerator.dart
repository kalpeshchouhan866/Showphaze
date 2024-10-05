import 'package:flutter/material.dart';
import 'package:showphaze/ui/admin/admin_main_screen.dart';
import 'package:showphaze/ui/admin/contractors/contractors_details_screen.dart';
import 'package:showphaze/ui/admin/contractors/contractors_screen.dart';
import 'package:showphaze/ui/admin/create_event/build_new_event_screen.dart';
import 'package:showphaze/ui/admin/drawer/message_settings_screen.dart';
import 'package:showphaze/ui/admin/home/estimate/estimate_detail_screen.dart';
import 'package:showphaze/ui/admin/home/estimate/view_comments_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_postion_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_send_oppurtunity_screen.dart';
import 'package:showphaze/ui/admin/home/new_request/admin_view_oppurtunity_screen.dart';
import 'package:showphaze/ui/admin/message/admin_contractor_chat_screen.dart';
import 'package:showphaze/ui/admin/notification/admin_notification_screen.dart';
import 'package:showphaze/ui/admin/positions/positions_details_screen.dart';
import 'package:showphaze/ui/admin/positions/positions_screen.dart';
import 'package:showphaze/ui/admin/profile/admin_profile_screen.dart';
import 'package:showphaze/ui/admin/users/user_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/client_details_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/coordinators_details_screen.dart';
import 'package:showphaze/ui/admin/users/users_details/user_details_screen.dart';
import 'package:showphaze/ui/authentication/change_passswod_screen.dart';
import 'package:showphaze/ui/authentication/delete_account_screen.dart';
import 'package:showphaze/ui/authentication/login_screen.dart';
import 'package:showphaze/ui/client_side/client_main_screen.dart';
import 'package:showphaze/ui/client_side/message/admin_chat_screen.dart';
import 'package:showphaze/ui/client_side/message/event_chat_screen.dart';
import 'package:showphaze/ui/client_side/profile/client_profile_screen.dart';
import 'package:showphaze/ui/create_event/build_your_event_screen_loggedin.dart';
import 'package:showphaze/ui/create_event/map_screen.dart';
import 'package:showphaze/ui/create_event/thank_you_screen.dart';
import 'package:showphaze/ui/home/schedule/schedule_list_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding_screen.dart';
import 'package:showphaze/ui/profile/edit_profile_screen_client.dart';
import 'package:showphaze/ui/profile/profile_screen.dart';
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
import '../ui/client_side/home/submitted_event_detail_screen.dart';
import '../ui/create_event/build_your_event_screen.dart';
import '../ui/home/home_screen.dart';
import '../ui/home/oppertunities/opportunities_detail_screen.dart';
import '../ui/home/resources/content_detail_screen.dart';
import '../ui/home/resources/resources_detail_screen.dart';
import '../ui/home/schedule/report_issue_screen.dart';
import '../ui/home/schedule/schedule_detail_screen.dart';
import '../ui/home/schedule/schedule_sow_screen.dart';
import '../ui/profile/edit_profile_screen.dart';
import '../ui/profile/reported_issue_screen.dart';
import 'Routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Getting arguments passed in while calling Navigator.pushNamed
    final args = settings.arguments;
print("Route:settings.name");
    Widget widgetScreen;
    switch (settings.name) {
      case Routes.splashScreen:
        widgetScreen = const SplashScreen();
        break;
      case Routes.loginScreen:
        widgetScreen = const LoginScreen();
        break;
      case Routes.onboardingScreen:
        widgetScreen = const OnboardingScreen();
        break;
      case Routes.homeScreen:
        widgetScreen = const HomeScreen();
        break;
      case Routes.opportunitiesDetailScreen:
        widgetScreen = const OpportunitiesDetailScreen();
        break;
      case Routes.scheduleDetailScreen:
        widgetScreen = const ScheduleDetailScreen();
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
        break;
      case Routes.deleteAccountScreen:
        widgetScreen = const DeleteAccountScreen();
        break;
      case Routes.buildYourEventScreen:
        widgetScreen = const BuildYourEventScreen();
        break;
      case Routes.buildYourEventScreenLoggedin:
        widgetScreen = BuildYourEventScreenLoggedin(onBackTap: () {});
        break;
      case Routes.thankYouScreen:
        widgetScreen = const ThankYouScreen();
        break;
      case Routes.clientMainScreen:
        widgetScreen = const ClientMainScreen();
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
      case Routes.adminChatScreen:
        widgetScreen = const AdminChatScreen();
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
      case Routes.estimateDetailScreen:
        widgetScreen = const EstimateDetailScreen();
        break;
      case Routes.viewCommentsScreen:
        widgetScreen = const ViewCommentsScreen();
        break;
      case Routes.adminNotificationScreen:
        widgetScreen = const AdminNotificationScreen();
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
        widgetScreen = MapScreen();
        break;
      case Routes.adminContractor:
        widgetScreen = const ContractorsScreen();
        break;
      case Routes.adminUsersScreen:
        widgetScreen = const UsersScreen();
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
        widgetScreen = const AdminNewEventScreen();
        break;

      default:
        widgetScreen = _errorRoute();
    }

    return PageRouteBuilder(
        settings: settings, pageBuilder: (_, __, ___) => widgetScreen);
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
