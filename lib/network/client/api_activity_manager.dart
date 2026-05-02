class ApiActivityManager {
  static final ApiActivityManager _instance = ApiActivityManager._internal();
  bool isApiRunning = false;

  factory ApiActivityManager() => _instance;

  ApiActivityManager._internal();
}

// Use like this everywhere
final apiActivityManager = ApiActivityManager();
