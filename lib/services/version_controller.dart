import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
class VersionController extends GetxController {
  RxString appVersion = "1.0.1".obs;

  Future<void> loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    appVersion.value = packageInfo.version;
  }

  String get currentVersion => appVersion.value;
}
