import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:http/http.dart' as http;
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class PreferredAirportsInputBoxWithChip extends StatefulWidget {
  final String googleApiKey;
  final RxList<Map<String, String>> selectedPlaces;
  const PreferredAirportsInputBoxWithChip({
    super.key,
    required this.googleApiKey,
    required this.selectedPlaces,
  });

  @override
  State<PreferredAirportsInputBoxWithChip> createState() =>
      _PreferredAirportsInputBoxWithChipState();
}

class _PreferredAirportsInputBoxWithChipState
    extends State<PreferredAirportsInputBoxWithChip> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  Timer? _debounceTimer;
  List<Prediction> _suggestions = [];

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _searchController.dispose();
    _hideOverlay();
    super.dispose();
  }

  void _handleFocusChange() {
    //_focusNode.hasFocus &&
    if (_searchController.text.isNotEmpty) {
      _showOverlay();
    } else {
      _hideOverlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomText(
            text: "Preferred Airports",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w200,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: whiteColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildChipsWithInput()),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _clearAllChips,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipsWithInput() {
    return Obx(() {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          ...widget.selectedPlaces
              .map((place) => _buildChip(place['name']!, place['type']!)),
          _buildInputField(),
        ],
      );
    });
  }

  Widget _buildChip(String name, String type) {
    return Chip(
      label: Text(name, style: const TextStyle(color: Colors.white)),
      backgroundColor: type == 'cities' ? pinkColor : redColor,
      deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
      onDeleted: () => _removeChip(name),
    );
  }

  Widget _buildInputField() {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 50, maxWidth: 200),
      child: TextField(
        focusNode: _focusNode,
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: "Select your preferred airport",
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
        ),
        onChanged: _handleSearchInput,
      ),
    );
  }

  void _handleSearchInput(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      if (value.isEmpty) {
        _hideOverlay();
        return;
      }
      _fetchSuggestions(value);
      if (_overlayEntry == null) _showOverlay();
    });
  }

  void _showOverlay() {
    // Remove any existing overlay before creating a new one
    _hideOverlay();

    if (context.findRenderObject() != null) {
      RenderBox renderBox = context.findRenderObject() as RenderBox;
      var size = renderBox.size;
      var offset = renderBox.localToGlobal(Offset.zero);

      _overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          left: offset.dx,
          top: size.height + offset.dy,
          width: size.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0.0, size.height + 5.0),
            child: Material(
              elevation: 4,
              child: Container(
                color: Colors.black,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height *
                      0.3, // 30% of screen height
                ),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) => _buildSuggestionItem(index),
                ),
              ),
            ),
          ),
        ),
      );
      Overlay.of(context).insert(_overlayEntry!);
    }
  }

  Widget _buildSuggestionItem(int index) {
    final suggestion = _suggestions[index];
    return ListTile(
      title: Text(
        suggestion.description!,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: () => _selectSuggestion(suggestion),
    );
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _fetchSuggestions(String input) async {
    final url =
        Uri.parse('https://maps.googleapis.com/maps/api/place/autocomplete/json'
            '?input=$input&types=(regions)&key=${widget.googleApiKey}');

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return;

      final data = json.decode(response.body);
      final predictions = (data['predictions'] as List)
          .where((p) => _isValidPrediction(p))
          .map((p) => Prediction.fromJson(p))
          .toList();

      setState(() => _suggestions = predictions);
      _overlayEntry?.markNeedsBuild();
    } catch (e) {
      _hideOverlay();
    }
  }

  bool _isValidPrediction(dynamic prediction) {
    final types = (prediction['types'] as List<dynamic>).cast<String>();
    return types
        .any((t) => t == 'locality' || t == 'administrative_area_level_1');
  }

  void _selectSuggestion(Prediction prediction) {
    _searchController.clear();
    _hideOverlay();
    _focusNode.unfocus();
    _processPlaceSelection(prediction);
  }

  void _processPlaceSelection(Prediction prediction) async {
    try {
      final details = await _fetchPlaceDetails(prediction.placeId!);
      final placeName = details['name'] ?? prediction.description!;
      final type = _determinePlaceType(details['types']);

      if (!widget.selectedPlaces.any((p) => p['name'] == placeName)) {
        widget.selectedPlaces.add({'name': placeName, 'type': type});
      }
    } catch (e) {

    }
  }

  Future<Map<String, dynamic>> _fetchPlaceDetails(String placeId) async {
    final url =
        Uri.parse('https://maps.googleapis.com/maps/api/place/details/json'
            '?place_id=$placeId&key=${widget.googleApiKey}');
    final response = await http.get(url);
    return json.decode(response.body)['result'];
  }

  String _determinePlaceType(List<dynamic> types) {
    if (types.contains('administrative_area_level_1')) return 'states';
    if (types.contains('locality')) return 'cities';
    return 'cities';
  }

  void _removeChip(String name) {
    widget.selectedPlaces.removeWhere((place) => place['name'] == name);
  }

  void _clearAllChips() {
    _searchController.clear();
    _focusNode.unfocus();
    _hideOverlay();
    widget.selectedPlaces.clear();
  }
}

/* old code (PreferredAirportsInput)
 import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:http/http.dart' as http;
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class PreferredAirportsInput extends StatefulWidget {
  final String googleApiKey;
  final RxList<Map<String, String>> selectedPlaces;
  const PreferredAirportsInput(
      {super.key, required this.googleApiKey, required this.selectedPlaces});

  @override
  State<PreferredAirportsInput> createState() => _PreferredAirportsInputState();
}

class _PreferredAirportsInputState extends State<PreferredAirportsInput> {
  final TextEditingController searchController = TextEditingController();
  // final List<Map<String, String>> selectedPlaces = [];
  Timer? debounceTimer;
  List<Prediction> suggestions = [];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "Preferred Airports",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w200,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: whiteColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildChipsWithInput()),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _clearAllChips,
                    ),
                  ],
                ),
                if (suggestions.isNotEmpty) _buildSuggestionsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipsWithInput() {
    return Obx(() {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          ...widget.selectedPlaces
              .map((place) => _buildChip(place['name']!, place['type']!)),
          _buildInputBox(),
        ],
      );
    });
  }

  Widget _buildChip(String name, String type) {
    Color chipColor = type == 'cities' ? pinkColor : redColor;

    return Chip(
      label: Text(name, style: const TextStyle(color: Colors.white)),
      backgroundColor: chipColor,
      deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
      onDeleted: () {
        setState(() {
          widget.selectedPlaces.removeWhere((place) => place['name'] == name);
        });
      },
    );
  }

  Widget _buildInputBox() {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 50, maxWidth: 200),
      child: TextField(
        controller: searchController,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: "Select your preferred airport",
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
        ),
        onChanged: _onSearchChanged,
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return Container(
      color: Colors.black,
      constraints: const BoxConstraints(maxHeight: 150),
      child: ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            title: Text(suggestion.description!,
                style: const TextStyle(color: Colors.white)),
            onTap: () {
              _selectPlace(suggestion);
            },
          );
        },
      ),
    );
  }

  void _onSearchChanged(String value) {
    if (debounceTimer?.isActive ?? false) debounceTimer?.cancel();
    debounceTimer = Timer(const Duration(milliseconds: 800), () {
      if (value.isNotEmpty) {
        _fetchPlaceSuggestions(value);
      } else {
        setState(() {
          suggestions.clear();
        });
      }
    });
  }

  Future<void> _fetchPlaceSuggestions(String input) async {
    final String url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&types=(regions)&key=${widget.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      final predictions = result['predictions'] as List;
      // Filter results to only show 'locality' and 'administrative_area_level_1'
      final filteredPredictions = predictions.where((p) {
        final types = p['types'] as List<dynamic>;
        return types.contains('locality') ||
            types.contains('administrative_area_level_1');
      }).toList();
      setState(() {
        suggestions =
            filteredPredictions.map((p) => Prediction.fromJson(p)).toList();
      });
    } else {
      setState(() {
        suggestions.clear();
      });
    }
  }

  void _selectPlace(Prediction prediction) {
    final placeName = prediction.description;
    _fetchPlaceDetails(prediction.placeId!, placeName!);
    searchController.clear();
    setState(() {
      suggestions.clear();
    });
  }

/*
  Future<void> _fetchPlaceDetails(String placeId, String placeName) async {
    final String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=${widget.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      final components = result['result']['address_components'] as List;

      String detectedName = placeName; // Fallback if no good match is found
      String type = 'city'; // Default to city

      for (var component in components) {
        final types = List<String>.from(component['types']);
        if (types.contains('administrative_area_level_1')) {
          type = 'state';
          detectedName = component['long_name']; // Use the state name directly
          break;
        } else if (types.contains('locality')) {
          type = 'city';
          detectedName = component['long_name']; // Use the city name directly
        }
      }

      _addPlace(detectedName, type);
    }
  }
*/
  Future<void> _fetchPlaceDetails(String placeId, String placeName) async {
    final String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=${widget.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final result = json.decode(response.body)['result'];

      // Extract place name directly
      String detectedName = result['name'] ?? placeName;

      // Determine if it's a city or state based on types
      List<String> types = List<String>.from(result['types'] ?? []);

      String type = 'cities'; // Default to city
      if (types.contains('administrative_area_level_1')) {
        type = 'states';
      } else if (types.contains('locality')) {
        type = 'cities';
      }

      _addPlace(detectedName, type);
    }
  }

  void _addPlace(String name, String type) {
    setState(() {
      if (!widget.selectedPlaces.any((place) => place['name'] == name)) {
        widget.selectedPlaces.add({"name": name, "type": type});
      }
    });
  }

  void _clearAllChips() {
    setState(() {
      widget.selectedPlaces.clear();
    });
  }
}
*/
