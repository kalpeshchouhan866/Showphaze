import 'base_response.dart';

class ListResponse<T> extends BaseResponse {
  List<T>? data;

  ListResponse({
    String? message,
    bool? success,
    this.data,
  }) : super(message: message, success: success);

  factory ListResponse.fromJson(
      Map<String, dynamic> json, Function(Map<String, dynamic>) create) {
    var data = <T>[];
    (json.containsKey("data") ? json['data'] : json).forEach((v) {
      data.add(create(v));
    });

    return ListResponse<T>(
        success: json["success"], message: json["message"], data: data);
  }
}
