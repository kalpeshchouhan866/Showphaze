class EstimateComment {
  List<EstimateChat>? estimateChat;

  EstimateComment({this.estimateChat});

  EstimateComment.fromJson(Map<String, dynamic> json) {
    if (json['estimateChat'] != null) {
      estimateChat = <EstimateChat>[];
      json['estimateChat'].forEach((v) {
        estimateChat!.add(EstimateChat.fromJson(v));
      });
    } else {
      estimateChat = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (estimateChat != null) {
      data['estimateChat'] = estimateChat!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EstimateChat {
  String? comment;
  String? name;
  String? adminId;
  String? createdAt;
  String? updatedAt;

  EstimateChat({this.comment, this.name, this.adminId, this.createdAt, this.updatedAt});

  EstimateChat.fromJson(Map<String, dynamic> json) {
    comment = json['comment'] ?? '';
    name = json['name'] ?? '';
    adminId = json['adminId'] ?? '';
    createdAt = json['createdAt'] ?? '';
    updatedAt = json['updatedAt'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comment'] = comment ?? '';
    data['name'] = name ?? '';
    data['adminId'] = adminId ?? '';
    data['createdAt'] = createdAt ?? '';
    data['updatedAt'] = updatedAt ?? '';
    return data;
  }
}
