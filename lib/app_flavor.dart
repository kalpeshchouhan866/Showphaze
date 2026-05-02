enum Flavor {
  dev,
  prod,
}

class AppFlavor {
  static late Flavor appFlavor;

  static String get name => appFlavor.toString().split('.').last;
  static bool get isDev => appFlavor == Flavor.dev;
  static bool get isProd => appFlavor == Flavor.prod;
}
