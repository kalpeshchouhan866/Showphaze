class ThirdPartyContractor {
  String? id;
  String? companyName;

  ThirdPartyContractor({this.id, this.companyName});

  ThirdPartyContractor.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    companyName = json['companyName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['companyName'] = companyName;
    return data;
  }
}