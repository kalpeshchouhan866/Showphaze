import 'base_response.dart';

class SingleResponse<T> extends BaseResponse {
  T? data;
  String? eventTimezone; // Add this line

  SingleResponse({
    super.success,
    super.code,
    super.message,
    super.token,
    super.refreshToken,
    this.data,
    this.eventTimezone, // Add this line
  });

  factory SingleResponse.fromJson(
      Map<String, dynamic> json, Function(Map<String, dynamic>) create) {
    return SingleResponse<T>(
      success: json["success"],
      code: json["code"],
      message: json["msg"] ?? json["message"],
      token: json["token"],
      refreshToken: json["refreshToken"],
      data: json.containsKey("data")
          ? json["data"] != null
              ? create(json["data"])
              : null
          : create(json),
      eventTimezone: json["eventTimezone"], // Add this line
    );
  }
}
