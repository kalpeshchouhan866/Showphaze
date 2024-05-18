class BaseResponse {
  bool? success;
  int? code;
  String? message;
  int? page;
  int? size;
  int? totalCount;
  String? token;
  String? refreshToken;

  BaseResponse(
      {this.success,
      this.code,
      this.message,
      this.page,
      this.size,
      this.totalCount,
      this.token,
      this.refreshToken});

  factory BaseResponse.fromJson(Map<String, dynamic> json) {
    return BaseResponse(
      success: json["success"],
      code: json["code"],
      message: json["msg"] ?? json["message"],
      page: json["page"],
      size: json["size"],
      totalCount: json["totalCount"],
      token: json["token"],
      refreshToken: json["refreshToken"],
    );
  }
}
