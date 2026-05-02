import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/network/model/contact_info_model.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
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

  bool get isRaffleSuppressed =>
      (restorePromotionData().dontShowAgain ?? false);

  void storeContactInfo(ContactInformationId model) {
    box.write('contactInfo', model.toJson());
  }

  ContactInformationId? restoreContactInfo() {
    final contactInfoJson = box.read<Map<String, dynamic>>('contactInfo');
    if (contactInfoJson != null) {
      final contactInfo = ContactInformationId.fromJson(contactInfoJson);
      // debugPrint("ContactInfoModel retrieved: ${contactInfo.toJson()}");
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

/* (if may needed we use in future optional)
  void storeSavedEventInfo(SavedDraftModel model) {
    box.write('eventInfo', model.toJson());
  }

  SavedDraftModel? restoreSavedEventInfo() {
    final eventInfoJson = box.read<Map<String, dynamic>>('eventInfo');
    if (eventInfoJson != null) {
      final eventInfo = SavedDraftModel.fromJson(eventInfoJson);
      debugPrint("SavedEventInfoModel retrieved: ${eventInfo.toJson()}");
      return eventInfo;
    }
    return null;
  }
  */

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

// Method to store sessions in GetStorage
  void storeSessionsLocally(List<SessionInfoModel> sessions) {
    box.write("storedSessions", sessions.map((e) => e.toJson()).toList());
  }

// Method to retrieve sessions from GetStorage
  List<SessionInfoModel> getStoredSessions() {
    List<dynamic>? storedSessions = box.read<List<dynamic>>("storedSessions");
    if (storedSessions != null) {
      return storedSessions
          .map((session) => SessionInfoModel.fromJson(session))
          .toList();
    }
    return [];
  }

// Method to store session positions locally by session ID
  void storeSessionPositionsLocally(
      String sessionId, List<PositionsDetails> positions) {
    box.write("storedPositions_$sessionId",
        positions.map((e) => e.toJson()).toList());
  }

// Method to retrieve session positions from GetStorage by session ID
  List<PositionsDetails> getStoredPositions(String sessionId) {
    List<dynamic>? storedPositions =
        box.read<List<dynamic>>("storedPositions_$sessionId");
    if (storedPositions != null) {
      update();
      return storedPositions
          .map((position) => PositionsDetails.fromJson(position))
          .toList();
    }
    return [];
  }

  Future<void> updateStoredPositions(
      String sessionId, PositionsDetails positionData) async {
    // Get the stored positions for the session
    List<PositionsDetails>? positions = getStoredPositions(sessionId);

    // Find the position to update
    int positionIndex =
        positions.indexWhere((position) => position.sId == positionData.sId);

    if (positionIndex != -1) {
      // Update the position's applied rate
      // positions[positionIndex].positionData!.estimateAppliedRate = positionData.positionData?.estimateAppliedRate;

      // Save the updated positions
      storeSessionPositionsLocally(sessionId, positions);

      //  Get.find<Estimatecontroller>().updateSessionPositions(sessionId);

      update();
    }
  }

// Method to clear all stored session and position data
  void clearAllSessionAndPositionData() {
    // Remove all stored positions associated with each session
    List<dynamic>? storedSessions = box.read<List<dynamic>>("storedSessions");

    if (storedSessions != null) {
      for (var session in storedSessions) {
        var sessionId = session['_id']; // Assuming session has an ID key 'sId'
        box.remove("storedPositions_$sessionId");
        log("Session Positions Removed: $sessionId");
      }
    }
    // Remove stored sessions
    box.remove("storedSessions");
  }

  // Device ID storage methods
  void storeDeviceId(String deviceId) {
    box.write('device_id', deviceId);
  }

  String? getDeviceId() {
    return box.read('device_id');
  }
}
