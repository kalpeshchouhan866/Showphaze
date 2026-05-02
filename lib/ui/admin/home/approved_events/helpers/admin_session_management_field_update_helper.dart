
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:get/get.dart';
class AdminSessionManagementFieldUpdateHelper {
  

  bool isClientAndConPosTermsDifferent({
    required PositionsDetails pos,
    bool isCalifornia = false,
  }) {
    final termsForContractor =
        isCalifornia ? false : (pos.positionTerms?.termsForContractor ?? false);
    return (pos.positionTerms?.termsForClient ?? false) != termsForContractor ||
        (pos.positionTerms?.clientHourlyRate ?? false) !=
            (pos.positionTerms?.contractorHourlyRate ?? false) ||
        (pos.positionTerms?.clientHalfDayInc ?? false) !=
            (pos.positionTerms?.contractorHalfDayInc ?? false);
  }

  
}
