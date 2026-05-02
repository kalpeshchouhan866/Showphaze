// To parse this JSON data, do
//
//     final scheduledConflictContractors = scheduledConflictContractorsFromJson(jsonString);

class ScheduledConflictContractors {
  String? message;
  bool? data;
  List<ScheduledConflictContractor>? scheduledConflictContractors;
  int? status;
  bool? success;

  ScheduledConflictContractors({
    this.message,
    this.data,
    this.scheduledConflictContractors,
    this.status,
    this.success,
  });

  factory ScheduledConflictContractors.fromJson(Map<String, dynamic> json) =>
      ScheduledConflictContractors(
        message: json["message"],
        data: json["data"],
        scheduledConflictContractors:
            json["scheduledConflictContractors"] == null
                ? []
                : List<ScheduledConflictContractor>.from(
                    json["scheduledConflictContractors"]!
                        .map((x) => ScheduledConflictContractor.fromJson(x))),
        status: json["status"],
        success: json["success"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data,
        "scheduledConflictContractors": scheduledConflictContractors == null
            ? []
            : List<dynamic>.from(
                scheduledConflictContractors!.map((x) => x.toJson())),
        "status": status,
        "success": success,
      };
}

class ScheduledConflictContractor {
  String? id;
  String? name;

  ScheduledConflictContractor({
    this.id,
    this.name,
  });

  factory ScheduledConflictContractor.fromJson(Map<String, dynamic> json) =>
      ScheduledConflictContractor(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}
