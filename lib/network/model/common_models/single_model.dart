import 'base_response.dart';

class SingleResponse<T> extends BaseResponse {
  T? data;

  SingleResponse({
    bool? success,
    int? code,
    String? message,
    String? token,
    String? refreshToken,
    this.data,
  }) : super(
          success: success,
          code: code,
          message: message,
          token: token,
          refreshToken: refreshToken,
        );

  factory SingleResponse.fromJson(
      Map<String, dynamic> json, Function(Map<String, dynamic>) create) {
    return SingleResponse<T>(
        success: json["success"],
        code: json["code"],
        message: json["msg"] ?? json["message"],
        token: json["token"] ?? "",
        refreshToken: json["refreshToken"],
        data: json.containsKey("data")
            ? json["data"] != null
                ? create(json["data"])
                : null
            : create(json));
  }
}
