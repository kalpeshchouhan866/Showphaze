import 'package:flutter/material.dart';
import 'package:showphaze/ui/authentication/login_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding1_screen.dart';
import '../ui/authentication/splash_screen.dart';
import '../ui/home/calendarshow_screen.dart';
import '../ui/home/home_screen.dart';
import '../ui/home/oppertunities/opportunities_detail_screen.dart';
import '../ui/home/schedule/report_issue_screen.dart';
import '../ui/home/schedule/schedule_detail_screen.dart';
import 'Routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Getting arguments passed in while calling Navigator.pushNamed
    final args = settings.arguments;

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
      case Routes.monthlyTab:
        widgetScreen = MonthlyTab();
        break;
      case Routes.reportIssueScreen:
        widgetScreen = ReportIssueScreen();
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
