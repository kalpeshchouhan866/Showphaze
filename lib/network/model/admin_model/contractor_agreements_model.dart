class ContractorAgreementsModel {
  String? id;
  String? contractorId;
  String? createdAt;
  String? updatedAt;
  String? contractorType;
  bool? isAgreementAccepted;
  Map<String, Agreement>? agreementsMap;

  ContractorAgreementsModel({
    this.id,
    this.contractorId,
    this.createdAt,
    this.updatedAt,
    this.contractorType,
    this.isAgreementAccepted,
    this.agreementsMap,
  });

  ContractorAgreementsModel.fromJson(Map<String, dynamic> json) {
    id = json['_id'] ?? json['id'];
    contractorId = json['contractorId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    contractorType = json['contractorType'];
    isAgreementAccepted = json['isAgreementAccepted'];

    agreementsMap = {};

    // 1. Look for agreements at the top level
    json.forEach((key, value) {
      if (value is Map<String, dynamic> && value.containsKey('acceptances')) {
        agreementsMap![key] = Agreement.fromJson(value);
      }
    });

    // 2. Look for agreements inside contractorAgreementId (if nested)
    if (json.containsKey('contractorAgreementId') &&
        json['contractorAgreementId'] is Map<String, dynamic>) {
      final nestedJson = json['contractorAgreementId'] as Map<String, dynamic>;

      // Extract metadata from nested object if available
      id = nestedJson['_id'] ?? nestedJson['id'] ?? id;
      contractorId = nestedJson['contractorId'] ?? contractorId;
      createdAt = nestedJson['createdAt'] ?? createdAt;
      updatedAt = nestedJson['updatedAt'] ?? updatedAt;
      contractorType = nestedJson['contractorType'] ?? contractorType;

      nestedJson.forEach((key, value) {
        if (value is Map<String, dynamic> && value.containsKey('acceptances')) {
          agreementsMap![key] = Agreement.fromJson(value);
        }
      });
    }
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = {
      '_id': id,
      'contractorId': contractorId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'contractorType': contractorType,
      'isAgreementAccepted': isAgreementAccepted,
    };
    agreementsMap?.forEach((key, value) {
      data[key] = value.toJson();
    });
    return data;
  }
}

class Agreement {
  List<Acceptance>? acceptances;
  String? currentVersion;

  Agreement({this.acceptances, this.currentVersion});

  Agreement.fromJson(Map<String, dynamic> json) {
    if (json['acceptances'] != null) {
      acceptances = <Acceptance>[];
      json['acceptances'].forEach((v) {
        acceptances!.add(Acceptance.fromJson(v));
      });
    }
    currentVersion = json['currentVersion'];
  }

  Map<String, dynamic> toJson() {
    return {
      'acceptances': acceptances?.map((v) => v.toJson()).toList(),
      'currentVersion': currentVersion,
    };
  }
}

class Acceptance {
  bool? consent;
  String? consentedAt;
  String? expiresAt;
  String? version;
  String? docUrl;
  String? sId;
  String? id;

  Acceptance({
    this.consent,
    this.consentedAt,
    this.expiresAt,
    this.version,
    this.docUrl,
    this.sId,
    this.id,
  });

  Acceptance.fromJson(Map<String, dynamic> json) {
    consent = json['consent'];
    consentedAt = json['consentedAt'];
    expiresAt = json['expiresAt'];
    version = json['version'];
    docUrl = json['docUrl'];
    sId = json['_id'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    return {
      'consent': consent,
      'consentedAt': consentedAt,
      'expiresAt': expiresAt,
      'version': version,
      'docUrl': docUrl,
      '_id': sId,
      'id': id,
    };
  }
}
