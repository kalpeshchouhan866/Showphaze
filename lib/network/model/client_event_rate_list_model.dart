class ClientEventRateListModel {
  String? id;
  String? cityId;
  TiersModel? tiers;

  String? clientId;
  bool? isMaster;
  bool? isActive;
  String? comment;
  String? name;
  bool? clientVisibility;
  bool? includeIntegrationRate;
  bool? isDefaultRateVisibleToClient;
  bool? isPremiumTierVisible;
  bool? isTier1Visible;
  bool? isTier2Visible;
  bool? isTier3Visible;
  List<dynamic>? representativesList;
  List<BusinessProfileModel>? businessProfileList;
  ClientInfoModel? clientInfo;
  BusinessProfileInfoModel? businessProfileInfo;
  String? category;
  int? categorySortIndex;
  List<RateModel>? rates;
  ClientModel? client;

  ClientEventRateListModel({
    this.id,
    this.cityId,
    this.tiers,
    this.clientId,
    this.isMaster,
    this.isActive,
    this.comment,
    this.name,
    this.clientVisibility,
    this.includeIntegrationRate,
    this.isDefaultRateVisibleToClient,
    this.isPremiumTierVisible,
    this.isTier1Visible,
    this.isTier2Visible,
    this.isTier3Visible,
    this.representativesList,
    this.businessProfileList,
    this.clientInfo,
    this.businessProfileInfo,
    this.category,
    this.categorySortIndex,
    this.rates,
    this.client,
  });

  factory ClientEventRateListModel.fromJson(Map<String, dynamic> json) {
    return ClientEventRateListModel(
      id: json['_id'],
      cityId: json['cityId'],
      clientId: json['clientId'],
      isMaster: json['isMaster'],
      isActive: json['isActive'],
      comment: json['comment'],
      name: json['name'],
      clientVisibility: json['clientVisibility'],
      includeIntegrationRate: json['includeIntegrationRate'],
      isDefaultRateVisibleToClient: json['isDefaultRateVisibleToClient'],
      isPremiumTierVisible: json['isPremiumTierVisible'],
      isTier1Visible: json['isTier1Visible'],
      isTier2Visible: json['isTier2Visible'],
      isTier3Visible: json['isTier3Visible'],
      representativesList: json['representativesList'],
      businessProfileList: json['businessProfileList'] != null
          ? (json['businessProfileList'] as List)
              .map((e) => BusinessProfileModel.fromJson(e))
              .toList()
          : null,
      clientInfo: json['clientInfo'] != null
          ? ClientInfoModel.fromJson(json['clientInfo'])
          : null,
      businessProfileInfo: json['businessProfileInfo'] != null
          ? BusinessProfileInfoModel.fromJson(json['businessProfileInfo'])
          : null,
      category: json['category'],
      categorySortIndex: json['categorySortIndex'],
      rates: json['rates'] != null
          ? (json['rates'] as List).map((e) => RateModel.fromJson(e)).toList()
          : null,
      tiers: json['tiers'] != null ? TiersModel.fromJson(json['tiers']) : null,
      client:
          json['client'] != null ? ClientModel.fromJson(json['client']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'cityId': cityId,
      'clientId': clientId,
      'isMaster': isMaster,
      'isActive': isActive,
      'comment': comment,
      'name': name,
      'clientVisibility': clientVisibility,
      'includeIntegrationRate': includeIntegrationRate,
      'isDefaultRateVisibleToClient': isDefaultRateVisibleToClient,
      'isPremiumTierVisible': isPremiumTierVisible,
      'isTier1Visible': isTier1Visible,
      'isTier2Visible': isTier2Visible,
      'isTier3Visible': isTier3Visible,
      'representativesList': representativesList,
      'businessProfileList':
          businessProfileList?.map((e) => e.toJson()).toList(),
      'clientInfo': clientInfo?.toJson(),
      'businessProfileInfo': businessProfileInfo?.toJson(),
      'category': category,
      'categorySortIndex': categorySortIndex,
      'rates': rates?.map((e) => e.toJson()).toList(),
      'tiers': tiers?.toJson(),
      'client': client?.toJson(),
    };
  }
}

class TiersModel {
  TierCitiesModel? tier1;
  TierCitiesModel? tier2;
  TierCitiesModel? tier3;

  TiersModel({
    this.tier1,
    this.tier2,
    this.tier3,
  });

  factory TiersModel.fromJson(Map<String, dynamic> json) {
    return TiersModel(
      tier1: json['Tier1'] != null
          ? TierCitiesModel.fromJson(json['Tier1'])
          : null,
      tier2: json['Tier2'] != null
          ? TierCitiesModel.fromJson(json['Tier2'])
          : null,
      tier3: json['Tier3'] != null
          ? TierCitiesModel.fromJson(json['Tier3'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Tier1': tier1?.toJson(),
      'Tier2': tier2?.toJson(),
      'Tier3': tier3?.toJson(),
    };
  }
}

class TierCitiesModel {
  List<String>? cities;
  int? total;

  TierCitiesModel({this.cities, this.total});

  factory TierCitiesModel.fromJson(Map<String, dynamic> json) {
    return TierCitiesModel(
      cities: json['cities'] != null ? List<String>.from(json['cities']) : null,
      total: json['total'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cities': cities,
      'total': total,
    };
  }
}

class ClientModel {
  String? id;
  String? firstName;
  String? lastName;
  String? companyName;
  String? mobile;
  String? email;

  ClientModel({
    this.id,
    this.firstName,
    this.lastName,
    this.companyName,
    this.mobile,
    this.email,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      companyName: json['companyName'],
      mobile: json['mobile'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'companyName': companyName,
      'mobile': mobile,
      'email': email,
    };
  }
}

class BusinessProfileModel {
  String? id;
  String? firstName;
  String? lastName;
  String? email;

  BusinessProfileModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
  });

  factory BusinessProfileModel.fromJson(Map<String, dynamic> json) {
    return BusinessProfileModel(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
    };
  }
}

class ClientInfoModel {
  String? id;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  bool? isBusinessProfile;
  String? companyName;
  String? businessProfileId;

  ClientInfoModel({
    this.id,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.isBusinessProfile,
    this.companyName,
    this.businessProfileId,
  });

  factory ClientInfoModel.fromJson(Map<String, dynamic> json) {
    return ClientInfoModel(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      mobile: json['mobile'],
      email: json['email'],
      isBusinessProfile: json['isBusinessProfile'],
      companyName: json['companyName'],
      businessProfileId: json['businessProfileId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'isBusinessProfile': isBusinessProfile,
      'companyName': companyName,
      'businessProfileId': businessProfileId,
    };
  }
}

class BusinessProfileInfoModel {
  String? id;
  String? companyName;
  ClientDetailsModel? clientDetails;
  bool? isSameAddress;

  BusinessProfileInfoModel({
    this.id,
    this.companyName,
    this.clientDetails,
    this.isSameAddress,
  });

  factory BusinessProfileInfoModel.fromJson(Map<String, dynamic> json) {
    return BusinessProfileInfoModel(
      id: json['_id'],
      companyName: json['companyName'],
      clientDetails: json['clientDetails'] != null
          ? ClientDetailsModel.fromJson(json['clientDetails'])
          : null,
      isSameAddress: json['isSameAddress'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'companyName': companyName,
      'clientDetails': clientDetails?.toJson(),
      'isSameAddress': isSameAddress,
    };
  }
}

class ClientDetailsModel {
  EmailsModel? emails;
  bool? isDeleted;
  String? companyAddress;
  String? coiAddress;

  ClientDetailsModel({
    this.emails,
    this.isDeleted,
    this.companyAddress,
    this.coiAddress,
  });

  factory ClientDetailsModel.fromJson(Map<String, dynamic> json) {
    return ClientDetailsModel(
      emails:
          json['emails'] != null ? EmailsModel.fromJson(json['emails']) : null,
      isDeleted: json['isDeleted'],
      companyAddress: json['companyAddress'],
      coiAddress: json['COIAddress'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emails': emails?.toJson(),
      'isDeleted': isDeleted,
      'companyAddress': companyAddress,
      'COIAddress': coiAddress,
    };
  }
}

class EmailsModel {
  List<EmailContactModel>? estimateEmails;
  List<EmailContactModel>? invoiceEmails;
  List<EmailContactModel>? depositInvoiceEmails;

  EmailsModel({
    this.estimateEmails,
    this.invoiceEmails,
    this.depositInvoiceEmails,
  });

  factory EmailsModel.fromJson(Map<String, dynamic> json) {
    return EmailsModel(
      estimateEmails: json['estimateEmails'] != null
          ? (json['estimateEmails'] as List)
              .map((e) => EmailContactModel.fromJson(e))
              .toList()
          : null,
      invoiceEmails: json['invoiceEmails'] != null
          ? (json['invoiceEmails'] as List)
              .map((e) => EmailContactModel.fromJson(e))
              .toList()
          : null,
      depositInvoiceEmails: json['depositInvoiceEmails'] != null
          ? (json['depositInvoiceEmails'] as List)
              .map((e) => EmailContactModel.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estimateEmails': estimateEmails?.map((e) => e.toJson()).toList(),
      'invoiceEmails': invoiceEmails?.map((e) => e.toJson()).toList(),
      'depositInvoiceEmails':
          depositInvoiceEmails?.map((e) => e.toJson()).toList(),
    };
  }
}

class EmailContactModel {
  String? id;
  String? name;
  String? estimateEmail;
  String? estimateMobile;
  String? invoiceEmail;
  String? invoiceMobile;
  String? depositInvoiceEmail;
  String? depositInvoiceMobile;

  EmailContactModel({
    this.id,
    this.name,
    this.estimateEmail,
    this.estimateMobile,
    this.invoiceEmail,
    this.invoiceMobile,
    this.depositInvoiceEmail,
    this.depositInvoiceMobile,
  });

  factory EmailContactModel.fromJson(Map<String, dynamic> json) {
    return EmailContactModel(
      id: json['_id'],
      name: json['name'],
      estimateEmail: json['estimateEmail'],
      estimateMobile: json['estimateMobile'],
      invoiceEmail: json['invoiceEmail'],
      invoiceMobile: json['invoiceMobile'],
      depositInvoiceEmail: json['depositInvoiceEmail'],
      depositInvoiceMobile: json['depositInvoiceMobile'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'estimateEmail': estimateEmail,
      'estimateMobile': estimateMobile,
      'invoiceEmail': invoiceEmail,
      'invoiceMobile': invoiceMobile,
      'depositInvoiceEmail': depositInvoiceEmail,
      'depositInvoiceMobile': depositInvoiceMobile,
    };
  }
}

class RateModel {
  String? id;
  String? positionId;
  String? positionName;
  String? positionDescription;
  String? positionBrief;
  List<String>? tag;
  String? abbreviation;
  String? category;
  int? orderInRateSheet;
  int? orderSortIndex;
  num? clientTier1;
  num? clientTier2;
  num? clientTier3;
  num? clientAppliedTier1;
  num? clientAppliedTier2;
  num? clientAppliedTier3;
  num? contractorTier1;
  num? contractorTier2;
  num? contractorTier3;
  String? createdAt;
  String? updatedAt;
  num? profitW2Tier1;
  num? profitW2Tier2;
  num? profitW2Tier3;
  num? payrollCost1099Tier1;
  num? payrollCost1099Tier2;
  num? payrollCost1099Tier3;
  num? profit1099Tier1;
  num? profit1099Tier2;
  num? profit1099Tier3;
  num? payrollCostW2Tier1;
  num? payrollCostW2Tier2;
  num? payrollCostW2Tier3;
  bool? isDeleted;

  RateModel({
    this.id,
    this.positionId,
    this.positionName,
    this.positionDescription,
    this.positionBrief,
    this.tag,
    this.abbreviation,
    this.category,
    this.orderInRateSheet,
    this.orderSortIndex,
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
    this.profitW2Tier1,
    this.profitW2Tier2,
    this.profitW2Tier3,
    this.payrollCost1099Tier1,
    this.payrollCost1099Tier2,
    this.payrollCost1099Tier3,
    this.profit1099Tier1,
    this.profit1099Tier2,
    this.profit1099Tier3,
    this.payrollCostW2Tier1,
    this.payrollCostW2Tier2,
    this.payrollCostW2Tier3,
    this.isDeleted,
  });

  factory RateModel.fromJson(Map<String, dynamic> json) {
    return RateModel(
      id: json['_id'],
      positionId: json['positionId'],
      positionName: json['positionName'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      tag: json['tag'] != null ? List<String>.from(json['tag']) : null,
      abbreviation: json['abbreviation'],
      category: json['category'],
      orderInRateSheet: json['orderInRateSheet'],
      orderSortIndex: json['orderSortIndex'],
      clientTier1: json['clientTier1'],
      clientTier2: json['clientTier2'],
      clientTier3: json['clientTier3'],
      clientAppliedTier1: json['clientAppliedTier1'],
      clientAppliedTier2: json['clientAppliedTier2'],
      clientAppliedTier3: json['clientAppliedTier3'],
      contractorTier1: json['contractorTier1'],
      contractorTier2: json['contractorTier2'],
      contractorTier3: json['contractorTier3'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      profitW2Tier1: json['profitW2Tier1'],
      profitW2Tier2: json['profitW2Tier2'],
      profitW2Tier3: json['profitW2Tier3'],
      payrollCost1099Tier1: json['payrollCost1099Tier1'],
      payrollCost1099Tier2: json['payrollCost1099Tier2'],
      payrollCost1099Tier3: json['payrollCost1099Tier3'],
      profit1099Tier1: json['profit1099Tier1'],
      profit1099Tier2: json['profit1099Tier2'],
      profit1099Tier3: json['profit1099Tier3'],
      payrollCostW2Tier1: json['payrollCostW2Tier1'],
      payrollCostW2Tier2: json['payrollCostW2Tier2'],
      payrollCostW2Tier3: json['payrollCostW2Tier3'],
      isDeleted: json['isDeleted'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'positionId': positionId,
      'positionName': positionName,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'tag': tag,
      'abbreviation': abbreviation,
      'category': category,
      'orderInRateSheet': orderInRateSheet,
      'orderSortIndex': orderSortIndex,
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
      'profitW2Tier1': profitW2Tier1,
      'profitW2Tier2': profitW2Tier2,
      'profitW2Tier3': profitW2Tier3,
      'payrollCost1099Tier1': payrollCost1099Tier1,
      'payrollCost1099Tier2': payrollCost1099Tier2,
      'payrollCost1099Tier3': payrollCost1099Tier3,
      'profit1099Tier1': profit1099Tier1,
      'profit1099Tier2': profit1099Tier2,
      'profit1099Tier3': profit1099Tier3,
      'payrollCostW2Tier1': payrollCostW2Tier1,
      'payrollCostW2Tier2': payrollCostW2Tier2,
      'payrollCostW2Tier3': payrollCostW2Tier3,
      'isDeleted': isDeleted,
    };
  }
}
