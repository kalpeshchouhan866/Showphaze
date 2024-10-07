class PromotionDataModel {
  bool? dontShowAgain;
  PromotionDataResult? result;

  PromotionDataModel({this.dontShowAgain});

  PromotionDataModel.fromJson(Map<String, dynamic> json) {
    dontShowAgain = json['dontShowAgain'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['dontShowAgain'] = dontShowAgain;
    return data;
  }
}

class PromotionDataResult {
  int? status;
  bool? success;
  String? message;
  PromotionData? data;

  PromotionDataResult({this.status, this.success, this.message, this.data});

  PromotionDataResult.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? PromotionData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class PromotionData {
  String? name;
  String? mobile;
  String? email;
  String? appliedDate;

  PromotionData({this.name, this.mobile, this.email, this.appliedDate});

  PromotionData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    mobile = json['mobile'];
    email = json['email'];
    appliedDate = json['appliedDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['mobile'] = mobile;
    data['email'] = email;
    data['appliedDate'] = appliedDate;
    return data;
  }
}