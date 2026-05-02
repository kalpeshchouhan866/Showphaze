class NonHarassmentVideoModel {
  String? id;
  String? contractorType;
  String? name;
  String? description;
  VideoModel? video;
  bool? isDeleted;
  String? videoDuration;
  List<VideoStatusModel>? videoStatus;
  String? createdAt;
  String? updatedAt;
  UserModel? user;

  NonHarassmentVideoModel({
    this.id,
    this.contractorType,
    this.name,
    this.description,
    this.video,
    this.isDeleted,
    this.videoDuration,
    this.videoStatus,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory NonHarassmentVideoModel.fromJson(Map<String, dynamic> json) {
    return NonHarassmentVideoModel(
      id: json['_id'],
      contractorType: json['contractorType'],
      name: json['name'],
      description: json['description'],
      video: json['video'] != null ? VideoModel.fromJson(json['video']) : null,
      isDeleted: json['isDeleted'],
      videoDuration: json['videoDuration'],
      videoStatus: json['videoStatus'] != null
          ? (json['videoStatus'] as List)
              .map((e) => VideoStatusModel.fromJson(e))
              .toList()
          : null,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}

class VideoModel {
  String? url;
  String? key;

  VideoModel({this.url, this.key});

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      url: json['url'],
      key: json['key'],
    );
  }
}

class VideoStatusModel {
  String? status;
  String? userId;
  String? name;
  String? email;
  String? id;
  String? videoWatched;

  VideoStatusModel({
    this.status,
    this.userId,
    this.name,
    this.email,
    this.videoWatched,
    this.id,
  });

  factory VideoStatusModel.fromJson(Map<String, dynamic> json) {
    return VideoStatusModel(
      status: json['status'],
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      videoWatched: json['videoWatched'],
      id: json['_id'],
    );
  }
}

class UserModel {
  String? name;
  String? email;
  String? mobile;
  String? userRole;
  bool? isDeleted;
  String? createdAt;
  String? updatedAt;

  UserModel({
    this.name,
    this.email,
    this.mobile,
    this.userRole,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'],
      email: json['email'],
      mobile: json['mobile'],
      userRole: json['userRole'],
      isDeleted: json['isDeleted'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
}
