import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:showphaze/network/model/promotion_data_model.dart';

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
}
