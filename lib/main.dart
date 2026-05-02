import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/new_notifications_services.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/services/device_registration_service.dart';
import 'package:showphaze/services/app_state_service.dart';
import 'package:showphaze/services/version_controller.dart';
import 'package:showphaze/ui/authentication/login_option_screen.dart';
import 'package:showphaze/ui/authentication/splash_screen.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/scan_qr/scan_qr_detail_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/routes/RouteGenerator.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/new_relic_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'network/notifications_services.dart';
import 'app_flavor.dart';
import 'services/js_calculator_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

late String environmentBaseUrl;

// Background message handler must be a top-level function
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   // Initialize Firebase first - this is critical
//   await Firebase.initializeApp();

//   // Explicitly initialize notification services for background processing
//   final notificationServices = NotificationServices();
//   await notificationServices.initialize();

//   // Now handle the background notification
//   await NotificationServices.firebaseMessagingBackgroundHandler(message);
// }

void main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Determine environment and base URL
  const baseUrl = String.fromEnvironment('BASE_URL',
      defaultValue: 'https://api-app.showphaze.com/mobile');
  AppFlavor.appFlavor = Flavor.prod;
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    // systemNavigationBarColor: Colors.blue, // navigation bar color
    statusBarColor: Colors.white, // status bar color
  ));

  // Initialize Firebase and other services inside runWithBaseUrl
  await runWithBaseUrl(baseUrl);
}

Future<void> runWithBaseUrl(String baseUrl) async {
  environmentBaseUrl = baseUrl;

  // Initialize Firebase first
  try {
    await Firebase.initializeApp();

    // Register background handler AFTER Firebase initialization
    // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler),,;

    // Set up Crashlytics after Firebase is initialized
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    FirebaseCrashlytics.instance
        .setUserIdentifier("user_${DateTime.now().millisecondsSinceEpoch}");

    // Set up Flutter error handling
    FlutterError.onError = (FlutterErrorDetails details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);

      // Only attempt to record to New Relic if on Android
      if (Platform.isAndroid &&
          !details.exception.toString().contains('NewrelicMobile')) {
        try {
          NewRelicService.instance.recordError(
              details.exception, details.stack ?? StackTrace.current);
        } catch (e) {}
      }
    };

    // Set up platform (non-Flutter) error handling
    PlatformDispatcher.instance.onError = (error, stack) {
      // Network connectivity errors (e.g. "Software caused connection abort")
      // are benign transient failures — record them as non-fatal so they don't
      // pollute the Crashlytics crash dashboard.
      final bool isNetworkError = error is SocketException ||
          error is HttpException ||
          (error is DioException &&
              (error.type == DioExceptionType.connectionError ||
                  error.type == DioExceptionType.connectionTimeout ||
                  error.type == DioExceptionType.receiveTimeout ||
                  error.type == DioExceptionType.sendTimeout ||
                  error.error is SocketException ||
                  error.error is HttpException ||
                  error.type == DioExceptionType.unknown &&
                      (error.error?.toString().contains('SocketException') ==
                              true ||
                          error.error?.toString().contains('HttpException') ==
                              true ||
                          error.toString().contains('SocketException') ||
                          error.toString().contains('HttpException'))));

      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        fatal: !isNetworkError,
        reason:
            isNetworkError ? 'Network connectivity error (non-fatal)' : null,
      );

      // Only attempt to record to New Relic if on Android
      if (Platform.isAndroid && !error.toString().contains('NewrelicMobile')) {
        try {
          NewRelicService.instance.recordError(error, stack);
        } catch (e) {}
      }
      return true;
    };
  } catch (e, stackTrace) {
    // Don't let Firebase initialization failure stop the app
  }

  // Initialize New Relic only for Android
  if (Platform.isAndroid) {
    try {
      await NewRelicService.instance.initialize();
    } catch (e, stackTrace) {
      // Report to Firebase if available
      try {
        FirebaseCrashlytics.instance.recordError(e, stackTrace, fatal: false);
      } catch (firebaseError) {}
    }
  } else {}

  // Continue with app setup
  BiometricService();
  await Get.put(Storage()).initStorage();

  Get.put(NotesController(), permanent: true);
  Get.put(VersionController());

  await DeepLinkService().initialize();

  // Initialize device registration service
  await DeviceRegistrationService.instance.initialize();

  // Initialize app state tracking service
  await AppStateService.instance.initialize();

  await _setupCrashlytics();

  // Only run memory monitoring on Android
  if (Platform.isAndroid) {
    _setupMemoryMonitoring();
  }

  tz.initializeTimeZones();

  // Initialize notification services
  final notificationServices = NotificationServices();
  notificationServices.initialize().then((_) {
    // notificationServices.requestNotificationPermission();
  }).catchError((e) {
    log("Notification init failed: $e");
  });
  // await notificationServices.requestNotificationPermission();
  // await notificationServices.initialize();

  await JsCalculatorService.instance.initializeJavaScript();
  await dotenv.load(fileName: ".env");
  ApiUrls.init();

  String postHogKey = dotenv.env['POSTHOG_API_KEY'] ?? '';
  final config = PostHogConfig(postHogKey);
  config.host = 'https://us.i.posthog.com';
  config.debug = true;
  config.captureApplicationLifecycleEvents = true;

  // Enable session recording. Requires enabling in your project settings as well.
  // Default is false.
  config.sessionReplay = true;

  // Enable masking of all text and text input fields. Default is true.
  config.sessionReplayConfig.maskAllTexts = false;

  // Enable masking of all images. Default is true.
  config.sessionReplayConfig.maskAllImages = false;

  // Throttling delay used to reduce the number of snapshots captured. Default is 1s.
  config.sessionReplayConfig.throttleDelay = const Duration(milliseconds: 1000);

  await Posthog().setup(config);
  runApp(const MyApp());
}

// Memory monitoring setup
void _setupMemoryMonitoring() {
  const memoryCheckInterval = Duration(minutes: 5);
  Timer.periodic(memoryCheckInterval, (timer) {
    try {
      // Only call New Relic on Android
      if (Platform.isAndroid) {
        NewRelicService.instance.recordMemoryWarning(0);
      }
    } catch (e) {}
  });
}

// Crashlytics setup
Future<void> _setupCrashlytics() async {
  try {
    FirebaseCrashlytics.instance
        .setCustomKey('appFlavor', AppFlavor.isDev ? 'dev' : 'prod');
    FirebaseCrashlytics.instance.setCustomKey('appVersion', '1.2.9+34');
    FirebaseCrashlytics.instance.log('Crashlytics initialized successfully');
  } catch (e) {}
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PostHogWidget(
      child: Sizer(builder: (context, orientation, deviceType) {
        return GetMaterialApp(
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
          ],
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            appBarTheme: const AppBarTheme(
                systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.white,

              // Status bar brightness (optional)
              statusBarIconBrightness:
                  Brightness.dark, // For Android (dark icons)
              statusBarBrightness: Brightness.light,
            )),
            fontFamily: 'Kanit',
            primaryColor: Colors.white,
            brightness: Brightness.light,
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
          navigatorObservers: [
            ClearFocusOnPush(),
            PosthogObserver(),
          ],
          defaultTransition: Transition.native,
          onGenerateInitialRoutes: (String initialRoute) {
            log("🚀 onGenerateInitialRoutes called with: $initialRoute");

            // Check if it's a deep link
            if (_isDeepLink(initialRoute)) {
              log("⚠️ Deep link detected as initial route");

              // Skip contractor signup URLs - they're handled by deep_link_service
              if (initialRoute.contains('/contractor-signup') ||
                  initialRoute.contains('/contractor-invite')) {
                log("⚠️ Contractor signup/invite URL detected - skipping main.dart, handled by deep_link_service");
                // Return splash screen to let deep_link_service handle it
                return [
                  PageRouteBuilder(
                    settings: const RouteSettings(name: Routes.splashScreen),
                    pageBuilder: (_, __, ___) => const SplashScreen(),
                  )
                ];
              }

              // Extract QR data
              final qrData = _extractQRData(initialRoute);

              if (qrData == null || qrData.isEmpty) {
                log("❌ No valid QR data found");
                return [
                  PageRouteBuilder(
                    settings: const RouteSettings(name: Routes.splashScreen),
                    pageBuilder: (_, __, ___) => const SplashScreen(),
                  )
                ];
              }

              // Check if user is logged in
              try {
                final token =
                    Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

                if (token.isEmpty) {
                  // Not logged in - store QR data and go to login
                  DeepLinkService().storePendingQRData(qrData);
                  log("🔗 Stored QR data, redirecting to login");

                  return [
                    PageRouteBuilder(
                      settings:
                          const RouteSettings(name: Routes.loginOptionScreen),
                      pageBuilder: (_, __, ___) => const LoginOptionScreen(),
                    )
                  ];
                } else {
                  final userModel = Get.find<Storage>().restoreUserData();

                  final role = userModel.userRole;
                  if (role != "client" &&
                      role != "superAdmin" &&
                      role != "admin" &&
                      role != "coordinator") {
                    // User is logged in - go DIRECTLY to ScanQrDetailScreen
                    log("✅ User logged in, navigating DIRECTLY to ScanQrDetailScreen");

                    // ✅ CRITICAL: Set flag BEFORE creating route
                    DeepLinkService().setDeepLinkFlag();

                    // ✅ Use a unique route name to prevent confusion
                    return [
                      PageRouteBuilder(
                        settings: RouteSettings(
                            name:
                                "${Routes.scanQrDetailScreen}_deeplink", // ✅ Unique name
                            arguments: {'qrData': qrData}),
                        pageBuilder: (_, __, ___) =>
                            ScanQrDetailScreen(arguments: {'qrData': qrData}),
                      )
                    ];
                  } else {
                    DeepLinkService().getPendingQRData();
                  }
                }
              } catch (e) {
                log("❌ Error in onGenerateInitialRoutes: $e");
                // Fallback to splash
                return [
                  PageRouteBuilder(
                    settings: const RouteSettings(name: Routes.splashScreen),
                    pageBuilder: (_, __, ___) => const SplashScreen(),
                  )
                ];
              }
            }

            // Normal route handling - NOT a deep link
            return [
              RouteGenerator.generateRoute(RouteSettings(name: initialRoute))
            ];
          },
          onGenerateRoute: RouteGenerator.generateRoute,
          builder: (context, child) {
            if (AppFlavor.isDev) {
              return Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                color: Colors.red.withOpacity(0.6),
                child: child!,
              );
            }
            return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                ),
                child: child!);
          },
        );
      }),
    );
  }

  String? _extractQRData(String route) {
    try {
      Uri uri;

      // If it's a relative path, prepend a dummy scheme/hos
      if (route.startsWith('/?') || route.startsWith('/')) {
        uri = Uri.parse('https://dummy.com$route');
      } else {
        uri = Uri.parse(route);
      }

      final qrData = uri.queryParameters['data'];

      if (qrData != null && qrData.isNotEmpty) {
        log('✅ QR data extracted from route: ${qrData.substring(0, 20)}...');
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
}

bool _isDeepLink(String route) {
  return route.startsWith('https://') ||
      route.startsWith('http://') ||
      route.startsWith('/?') || // Relative path with query params
      route.contains('email=true') || // Your specific deep link pattern
      route.contains('redirect=') ||
      route.contains('qr-data') ||
      route.contains('contractor-signup');
}

class ClearFocusOnPush extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final focus = FocusManager.instance.primaryFocus;
    focus?.unfocus();
  }
}
