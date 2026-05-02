import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String?> getStateShortName(String placeId) async {
  final url =
      "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=AIzaSyAPQhuPckap8IecTrmVKovVLvOU_KIEU2I";
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final components = data['result']['address_components'] as List;

    for (var comp in components) {
      if ((comp['types'] as List).contains('administrative_area_level_1')) {
        return comp['short_name']; 
      }
    }
  }
  return null;
}
