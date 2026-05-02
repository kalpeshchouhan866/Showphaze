class SearchUserModel {
  final String? id;
  final String? fullName;
  final String? email;
  final String? userRole;
  final String? profileImage;

  SearchUserModel({
     this.id,
     this.fullName,
     this.email,
     this.userRole,
    this.profileImage,
  });

  factory SearchUserModel.fromJson(Map<String, dynamic> json) {
    return SearchUserModel(
      id: json['_id'],
      fullName: json['fullName'],
      email: json['email'],
      userRole: json['userRole'],
      profileImage: json['profileImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'userRole': userRole,
      'profileImage': profileImage,
    };
  }
}

