import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:showphaze/network/model/contact_info_model.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/promotion_data_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';

import '../network/model/user_model.dart';

class Storage extends GetxController {
  final box = GetStorage();

  Future<void> initStorage() async {
    await GetStorage.init();
  }

  void storeValue(String constant, dynamic value) {
    box.write(constant, value);
  }

  getValue(String constant) {
    return box.read(constant);
  }

  clearData() {
    return box.erase();
  }

  void storeUserData(UserModel model) {
    box.write('model', model.toJson());
  }

  UserModel restoreUserData() {
    final map = box.read('model') ?? UserModel().toJson();
    return UserModel.fromJson(map);
  }

  void storePromotionData(PromotionDataModel model) {
    box.write('promotionData', model.toJson());
  }

  PromotionDataModel restorePromotionData() {
    final map = box.read('promotionData') ?? PromotionDataModel().toJson();
    return PromotionDataModel.fromJson(map);
  }

  void storeContactInfo(ContactInfoModel model) {
    box.write('contactInfo', model.toJson());
  }

  ContactInfoModel? restoreContactInfo() {
    final contactInfoJson = box.read<Map<String, dynamic>>('contactInfo');
    if (contactInfoJson != null) {
      final contactInfo = ContactInfoModel.fromJson(contactInfoJson);
      debugPrint("ContactInfoModel retrieved: ${contactInfo.toJson()}");
      return contactInfo;
    }
    return null;
  }

  void storeEventInfo(EventInfoModel model) {
    box.write('eventInfo', model.toJson());
  }

  EventInfoModel? restoreEventInfo() {
    final eventInfoJson = box.read<Map<String, dynamic>>('eventInfo');
    if (eventInfoJson != null) {
      final eventInfo = EventInfoModel.fromJson(eventInfoJson);
      debugPrint("EventInfoModel retrieved: ${eventInfo.toJson()}");
      return eventInfo;
    }
    return null;
  }

  void storeSessionInfo(SessionInfoModel model) {
    box.write('sessionInfo', model.toJson());
  }

  SessionInfoModel? restoreSessionInfo() {
    final sessionInfoJson = box.read<Map<String, dynamic>>('sessionInfo');
    if (sessionInfoJson != null) {
      final sessionInfo = SessionInfoModel.fromJson(sessionInfoJson);
      debugPrint("SessionInfoModel retrieved: ${sessionInfo.toJson()}");
      return sessionInfo;
    }
    return null;
  }

  void storePositionInfo(Position model) {
    box.write('positionInfo', model.toJson());
  }

  Position? restorePositionInfo() {
    final positionInfoJson = box.read<Map<String, dynamic>>('positionInfo');
    if (positionInfoJson != null) {
      final positionInfo = Position.fromJson(positionInfoJson);
      debugPrint("PositionInfoModel retrieved: ${positionInfo.toJson()}");
      return positionInfo;
    }
    return null;
  }

  void clearCreateEventInfo() {
    box.remove('contactInfo');
    box.remove('eventInfo');
    box.remove('sessionInfo');
    box.remove('positionInfo');
    debugPrint("Clear All Form Data");
  }

}
