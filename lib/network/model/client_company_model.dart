// import 'package:showphaze/network/model/admin_model/admin_user.dart';

// class ClientCompanyModel {
//   String? id;
//   String? companyName;
//   bool? isSameAddress;
//   ClientDetails? clientDetails;
//   String? createdAt;
//   String? updatedAt;
//   int? v;

//   ClientCompanyModel({
//     this.id,
//     this.companyName,
//     this.isSameAddress,
//     this.clientDetails,
//     this.createdAt,
//     this.updatedAt,
//     this.v,
//   });

//   ClientCompanyModel.fromJson(Map<String, dynamic> json) {
//     id = json['_id'];
//     companyName = json['companyName'];
//     isSameAddress = json['isSameAddress'];
//     clientDetails = json['clientDetails'] != null
//         ? ClientDetails.fromJson(json['clientDetails'])
//         : null;
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//     v = json['__v'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['_id'] = id;
//     data['companyName'] = companyName;
//     data['isSameAddress'] = isSameAddress;
//     if (clientDetails != null) {
//       data['clientDetails'] = clientDetails!.toJson();
//     }
//     data['createdAt'] = createdAt;
//     data['updatedAt'] = updatedAt;
//     data['__v'] = v;
//     return data;
//   }
// }



