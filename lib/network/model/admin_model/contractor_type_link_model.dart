class ContractorTypeLink {
  final String id;
  final String contractorType;
  final String link;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;

  ContractorTypeLink({
    required this.id,
    required this.contractorType,
    required this.link,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ContractorTypeLink.fromJson(Map<String, dynamic> json) {
    return ContractorTypeLink(
      id: json['_id'] ?? '',
      contractorType: json['contractorType'] ?? '',
      link: json['link'] ?? '',
      isDeleted: json['isDeleted'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'contractorType': contractorType,
      'link': link,
      'isDeleted': isDeleted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class ContractorTypeLinksResponse {
  final bool success;
  final int count;
  final List<ContractorTypeLink> data;

  ContractorTypeLinksResponse({
    required this.success,
    required this.count,
    required this.data,
  });

  factory ContractorTypeLinksResponse.fromJson(Map<String, dynamic> json) {
    return ContractorTypeLinksResponse(
      success: json['success'] ?? false,
      count: json['count'] ?? 0,
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => ContractorTypeLink.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}
