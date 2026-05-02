class AdminRateLimitModel {
  final String? id;
  final String? cityId;
  final String? name; // ✅ ADDED
  final bool? isMaster;
  final bool? isActive;
  final String? clientId;
  final ClientInfo? clientInfo;
  final List<Rate>? rates;

  AdminRateLimitModel({
    this.id,
    this.cityId,
    this.name,
    this.isMaster,
    this.isActive,
    this.clientId,
    this.clientInfo,
    this.rates,
  });

  factory AdminRateLimitModel.fromJson(Map<String, dynamic> json) {
    return AdminRateLimitModel(
      id: json['_id'] as String?,
      cityId: json['cityId'] as String?,
      name: json['name'] as String?, // ✅ ADDED
      isMaster: json['isMaster'] as bool?,
      isActive: json['isActive'] as bool?,
      clientId: json['clientId'] as String?,
      clientInfo: json['clientInfo'] != null
          ? ClientInfo.fromJson(json['clientInfo'] as Map<String, dynamic>)
          : null,
      rates: json['rates'] != null
          ? (json['rates'] as List)
              .map((e) => Rate.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'cityId': cityId,
      'name': name,
      'isMaster': isMaster,
      'isActive': isActive,
      'clientId': clientId,
      'clientInfo': clientInfo?.toJson(),
      'rates': rates?.map((e) => e.toJson()).toList(),
    };
  }
}


class ClientInfo {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? email;
  final String? companyName;
  final String? businessProfileId;

  ClientInfo({
    this.id,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.companyName,
    this.businessProfileId,
  });

  factory ClientInfo.fromJson(Map<String, dynamic> json) {
    return ClientInfo(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      companyName: json['companyName'] as String?,
      businessProfileId: json['businessProfileId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'companyName': companyName,
      'businessProfileId': businessProfileId,
    };
  }
}

class Rate {
  final String? id;
  final String? positionId;
  final String? positionName;
  final String? abbreviation;
  final String? category;
  final double? clientTier1;
  final double? clientTier2;
  final double? clientTier3;
  final double? clientAppliedTier1;
  final double? clientAppliedTier2;
  final double? clientAppliedTier3;
  final double? contractorTier1;
  final double? contractorTier2;
  final double? contractorTier3;
  final String? createdAt;
  final String? updatedAt;
  final bool? isDeleted;
  final double? payrollCostW2Tier1;
  final double? payrollCost1099Tier1;
  final double? profitW2Tier1;
  final double? profit1099Tier1;
  final double? payrollCostW2Tier2;
  final double? payrollCost1099Tier2;
  final double? profitW2Tier2;
  final double? profit1099Tier2;
  final double? payrollCostW2Tier3;
  final double? payrollCost1099Tier3;
  final double? profitW2Tier3;
  final double? profit1099Tier3;

  Rate({
    this.id,
    this.positionId,
    this.positionName,
    this.abbreviation,
    this.category,
    this.clientTier1,
    this.clientTier2,
    this.clientTier3,
    this.clientAppliedTier1,
    this.clientAppliedTier2,
    this.clientAppliedTier3,
    this.contractorTier1,
    this.contractorTier2,
    this.contractorTier3,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
    this.payrollCostW2Tier1,
    this.payrollCost1099Tier1,
    this.profitW2Tier1,
    this.profit1099Tier1,
    this.payrollCostW2Tier2,
    this.payrollCost1099Tier2,
    this.profitW2Tier2,
    this.profit1099Tier2,
    this.payrollCostW2Tier3,
    this.payrollCost1099Tier3,
    this.profitW2Tier3,
    this.profit1099Tier3,
  });

  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      id: json['_id'] as String?,
      positionId: json['positionId'] as String?,
      positionName: json['positionName'] as String?,
      abbreviation: json['abbreviation'] as String?,
      category: json['category'] as String?,
      clientTier1: (json['clientTier1'] as num?)?.toDouble(),
      clientTier2: (json['clientTier2'] as num?)?.toDouble(),
      clientTier3: (json['clientTier3'] as num?)?.toDouble(),
      clientAppliedTier1: (json['clientAppliedTier1'] as num?)?.toDouble(),
      clientAppliedTier2: (json['clientAppliedTier2'] as num?)?.toDouble(),
      clientAppliedTier3: (json['clientAppliedTier3'] as num?)?.toDouble(),
      contractorTier1: (json['contractorTier1'] as num?)?.toDouble(),
      contractorTier2: (json['contractorTier2'] as num?)?.toDouble(),
      contractorTier3: (json['contractorTier3'] as num?)?.toDouble(),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      payrollCostW2Tier1: (json['payrollCostW2Tier1'] as num?)?.toDouble(),
      payrollCost1099Tier1: (json['payrollCost1099Tier1'] as num?)?.toDouble(),
      profitW2Tier1: (json['profitW2Tier1'] as num?)?.toDouble(),
      profit1099Tier1: (json['profit1099Tier1'] as num?)?.toDouble(),
      payrollCostW2Tier2: (json['payrollCostW2Tier2'] as num?)?.toDouble(),
      payrollCost1099Tier2: (json['payrollCost1099Tier2'] as num?)?.toDouble(),
      profitW2Tier2: (json['profitW2Tier2'] as num?)?.toDouble(),
      profit1099Tier2: (json['profit1099Tier2'] as num?)?.toDouble(),
      payrollCostW2Tier3: (json['payrollCostW2Tier3'] as num?)?.toDouble(),
      payrollCost1099Tier3: (json['payrollCost1099Tier3'] as num?)?.toDouble(),
      profitW2Tier3: (json['profitW2Tier3'] as num?)?.toDouble(),
      profit1099Tier3: (json['profit1099Tier3'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'positionId': positionId,
      'positionName': positionName,
      'abbreviation': abbreviation,
      'category': category,
      'clientTier1': clientTier1,
      'clientTier2': clientTier2,
      'clientTier3': clientTier3,
      'clientAppliedTier1': clientAppliedTier1,
      'clientAppliedTier2': clientAppliedTier2,
      'clientAppliedTier3': clientAppliedTier3,
      'contractorTier1': contractorTier1,
      'contractorTier2': contractorTier2,
      'contractorTier3': contractorTier3,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isDeleted': isDeleted,
      'payrollCostW2Tier1': payrollCostW2Tier1,
      'payrollCost1099Tier1': payrollCost1099Tier1,
      'profitW2Tier1': profitW2Tier1,
      'profit1099Tier1': profit1099Tier1,
      'payrollCostW2Tier2': payrollCostW2Tier2,
      'payrollCost1099Tier2': payrollCost1099Tier2,
      'profitW2Tier2': profitW2Tier2,
      'profit1099Tier2': profit1099Tier2,
      'payrollCostW2Tier3': payrollCostW2Tier3,
      'payrollCost1099Tier3': payrollCost1099Tier3,
      'profitW2Tier3': profitW2Tier3,
      'profit1099Tier3': profit1099Tier3,
    };
  }
}