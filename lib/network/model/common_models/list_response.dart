import 'base_response.dart';

class ListResponse<T> extends BaseResponse {
  List<T>? data;
  Meta? meta;

  ListResponse({
    super.message,
    super.success,
    this.data,
    this.meta,
  });

  factory ListResponse.fromJson(
      Map<String, dynamic> json, Function(Map<String, dynamic>) create) {
    var items = <T>[];

    if (json.containsKey("data") && json["data"] is List) {
      for (var v in json["data"]) {
        items.add(create(v));
      }
    } else if (json.containsKey("videos") && json["videos"] is List) {
      for (var v in json["videos"]) {
        items.add(create(v));
      }
    } else if (json.containsKey("result") && json["result"] is List) {
      for (var v in json["result"]) {
        items.add(create(v));
      }
    }

    return ListResponse<T>(
        success: json["success"],
        message: json["message"],
        data: items.isNotEmpty ? items : null,
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]));
  }
}

class Meta {
  int? totalCount;
  int? currentPage;
  int? perPage;
  int? totalPages;

  Meta({
    this.totalCount,
    this.currentPage,
    this.perPage,
    this.totalPages,
  });

  // Constructor from JSON map
  Meta.fromJson(Map<String, dynamic> json) {
    totalCount = json['totalCount'];
    currentPage = json['currentPage'];
    perPage = json['perPage'];
    totalPages = json['totalPages'] ?? 0;
  }
}
