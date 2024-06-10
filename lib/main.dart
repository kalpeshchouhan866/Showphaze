import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/RouteGenerator.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/new_request/event_deatil_screen.dart';
import 'package:showphaze/ui/authentication/splash_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/my_upgrade_alert.dart';
import 'package:sizer/sizer.dart';

import 'network/notifications_services.dart';
import 'package:upgrader/upgrader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.put(Storage()).initStorage();
  await Firebase.initializeApp();
  // FirebaseMessaging.onBackgroundMessage();

  NotificationServices().firebaseInit();
  NotificationServices().requestNotificationPermission();
  NotificationServices().isTokenRefresh();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        localizationsDelegates: const [
          // Add more locales here
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'), // English
          // Add more locales here
        ],
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          appBarTheme:
              const AppBarTheme(systemOverlayStyle: SystemUiOverlayStyle.light),
          fontFamily: 'Kanit',
          primaryColor: Colors.white,
          brightness: Brightness.light,
          backgroundColor: Colors.white,
          scaffoldBackgroundColor: Colors.white,
          dividerColor: Colors.grey,
          cardColor: Colors.white,
          sliderTheme: const SliderThemeData(
            activeTrackColor: Color(0xffffffff),
            inactiveTrackColor: Color(0x0c000000),
          ),
          colorScheme:
              ColorScheme.fromSwatch().copyWith(secondary: Colors.white),
          textSelectionTheme:
              const TextSelectionThemeData(cursorColor: Colors.white),
        ),
        title: 'ShowPhaze',
        initialRoute: Routes.splashScreen,
        // home: MyUpgradeAlert(
        //   dialogStyle: UpgradeDialogStyle.material,
        //   showIgnore: false,
        //   showLater: false,
        //   upgrader: Upgrader(
        //     messages: UpgraderMessages(
        //       code: 'en',
        //     ),
        //     languageCode: 'en',
        //     debugDisplayAlways: true,
        //     debugLogging: true,
        //   ),
        //   child: const SplashScreen(),
        // ),
        navigatorObservers: [ClearFocusOnPush()],
        defaultTransition: Transition.native,
        onGenerateRoute: RouteGenerator.generateRoute,
      );
    });
  }
}

class ClearFocusOnPush extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final focus = FocusManager.instance.primaryFocus;
    focus?.unfocus();
  }
}
