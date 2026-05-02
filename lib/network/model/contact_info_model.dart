// class ContactInfoModel {
//   String? firstName;
//   String? lastName;
//   String? mobile;
//   String? email;
//   String? company;
//   bool? isDeleted;
//   String? sId;
//   String? createdAt;
//   String? updatedAt;
//   int? iV;
 
//   ContactInfoModel({
//     this.firstName,
//     this.lastName,
//     this.mobile,
//     this.email,
//     this.company,
//     this.isDeleted,
//     this.sId,
//     this.createdAt,
//     this.updatedAt,
//     this.iV
//   });
 
//   ContactInfoModel.fromJson(Map<String, dynamic> json) {
//     firstName = json['firstName']?.toString();
//     lastName = json['lastName']?.toString();
//     mobile = json['mobile']?.toString(); // This will convert number to string
//     email = json['email']?.toString();
//     company = json['company']?.toString();
//     isDeleted = json['isDeleted'];
//     sId = json['_id']?.toString();
//     createdAt = json['createdAt']?.toString();
//     updatedAt = json['updatedAt']?.toString();
//     iV = json['__v'];
//   }
 
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['firstName'] = firstName;
//     data['lastName'] = lastName;
//     data['mobile'] = mobile;
//     data['email'] = email;
//     data['company'] = company;
//     data['isDeleted'] = isDeleted;
//     data['_id'] = sId;
//     data['createdAt'] = createdAt;
//     data['updatedAt'] = updatedAt;
//     data['__v'] = iV;
//     return data;
//   }
// }