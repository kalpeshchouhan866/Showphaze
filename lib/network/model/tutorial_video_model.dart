class TutorialVideoModel {
  String? id;
  List<String>? userType;
  String? videoTitle;
  String? description;
  VideoData? video;
  bool? isDeleted;
  String? createdAt;
  String? updatedAt;
  UserData? user;

  TutorialVideoModel({
    this.id,
    this.userType,
    this.videoTitle,
    this.description,
    this.video,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory TutorialVideoModel.fromJson(Map<String, dynamic> json) {
    return TutorialVideoModel(
      id: json['_id'],
      userType: (json['userType'] as List?)?.map((e) => e.toString()).toList(),
      videoTitle: json['videoTitle'],
      description: json['description'],
      video: json['video'] != null ? VideoData.fromJson(json['video']) : null,
      isDeleted: json['isDeleted'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userType': userType,
      'videoTitle': videoTitle,
      'description': description,
      'video': video?.toJson(),
      'isDeleted': isDeleted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'user': user?.toJson(),
    };
  }
}

class VideoData {
  String? url;
  String? key;

  VideoData({this.url, this.key});

  factory VideoData.fromJson(Map<String, dynamic> json) {
    return VideoData(
      url: json['url'],
      key: json['key'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'key': key,
    };
  }
}

class UserData {
  String? userId;
  String? name;
  String? email;
  String? mobile;
  String? userRole;
  bool? isDeleted;
  String? createdAt;
  String? updatedAt;

  UserData({
    this.userId,
    this.name,
    this.email,
    this.mobile,
    this.userRole,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      mobile: json['mobile'],
      userRole: json['userRole'],
      isDeleted: json['isDeleted'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'mobile': mobile,
      'userRole': userRole,
      'isDeleted': isDeleted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
