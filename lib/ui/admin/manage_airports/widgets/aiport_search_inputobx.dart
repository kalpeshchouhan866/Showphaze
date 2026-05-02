// Add this new widget above your AdminAirportManagementScreen class
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AirportSearchInput extends StatefulWidget {
  final String googleApiKey;
  final String airportName;
  final Function(Map<String, String>) onAirportSelected;
  final List<Airport> allAirports;

  const AirportSearchInput(
      {super.key,
      required this.googleApiKey,
      required this.airportName,
      required this.onAirportSelected,
      required this.allAirports});

  @override
  State<AirportSearchInput> createState() => _AirportSearchInputState();
}

class _AirportSearchInputState extends State<AirportSearchInput> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  Timer? _debounceTimer;
  List<Prediction> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.airportName ?? "";
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus && _searchController.text.isNotEmpty) {
      _showOverlay();
    } else {
      _hideOverlay();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _searchController.dispose();
    _hideOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: _searchController,
            heading: "Airport Name",
            hintText: "Enter Airport Name",
            prefixIcon: "assets/images/ic_search.png",
            focusNode: _focusNode,
            onChanged: (value) {
              _handleSearchInput(value!);
              return value;
            },
          ),
        ],
      ),
    );
  }

  void _handleSearchInput(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.isEmpty) {
        _hideOverlay();
        return;
      }
      _fetchSuggestions(value);
      if (_overlayEntry == null) _showOverlay();
    });
  }

  void _showOverlay() {
    _hideOverlay();

    if (widget.airportName.isNotEmpty) {
      _handleSearchInput(widget.airportName);
    }
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy + size.height * 1,
        width: size.width,
        child: Material(
          elevation: 4,
          child: Container(
            color: blackColor,
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _suggestions.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(
                  _suggestions[index].description!,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () => _selectSuggestion(_suggestions[index]),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _fetchSuggestions(String input) async {
    final url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=$input'
        '&types=airport'
        '&key=${widget.googleApiKey}';

    try {
      final response = await DioClient().get(url);
      if (response?.statusCode != 200) return;

      final data = response?.data;

      setState(() {
        _suggestions = (data['predictions'] as List)
            .map((p) => Prediction.fromJson(p))
            .toList();
      });
      // Force overlay rebuild after data update
      _overlayEntry?.markNeedsBuild(); // Add this line
    } catch (e) {
      _hideOverlay();
    }
  }

  void _selectSuggestion(Prediction prediction) async {
    try {
      // Extract just the airport name without code
      String rawName =
          prediction.structuredFormatting?.mainText ?? prediction.description!;
      String airportName = _extractCleanAirportName(rawName);
      _searchController.text = airportName;
      _hideOverlay();
      _focusNode.unfocus();

      final details = await _fetchPlaceDetails(prediction.placeId!);
      final address = _parseAddressComponents(details['address_components']);

      // Format location without explicitly adding 'India'
      String formattedLocation =
          _formatLocation(address, prediction.description!);

      widget.onAirportSelected({
        'airportName': airportName.trim(),
        'airportCode': _extractIataCode(prediction, widget.allAirports),
        'city': address['city'] ?? '',
        'state': address['state'] ?? '',
        'location': formattedLocation,
        'latitude': details['geometry']['location']['lat'].toString(),
        'longitude': details['geometry']['location']['lng'].toString(),
      });
    } catch (e) {
      // log('Error fetching place details: $e');
      // Optionally show error to user
      CustomWidgets.errorSnackBar(content: 'Failed to get location details');
    }
  }

  Future<Map<String, dynamic>> _fetchPlaceDetails(String placeId) async {
    final url = 'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId'
        '&fields=address_component,geometry'
        '&key=${widget.googleApiKey}';
    final response = await DioClient().get(url);
    return response?.data['result'];
  }

  String _extractCleanAirportName(String input) {
    // Remove IATA code in parentheses and any trailing commas
    return input.replaceAll(RegExp(r'\s*\([A-Z]{3}\)\s*,?\s*'), '').trim();
  }

  String _formatLocation(
      Map<String, String> address, String originalDescription) {
    // Clean base from original description
    String base = originalDescription
        .replaceAll(RegExp(r'^.*?\s*-\s*'), '')
        .replaceAll(RegExp(r'\s*\([A-Z]{3}\)\s*'), '')
        .trim();

    // Inject postal code if available in address components
    if (address['postalCode']?.isNotEmpty ?? false) {
      final postalCode = address['postalCode']!;
      // Insert postal code before country
      base = base.replaceAllMapped(RegExp(r'(.*?)(,\s*\w+,\s*\w+)$'),
          (Match m) => '${m[1]} $postalCode${m[2]}');
    }

    return base
        .replaceAll(RegExp(r',\s*,+'), ', ') // Fix double commas
        .trim();
  }

  Map<String, String> _parseAddressComponents(List<dynamic> components) {
    Map<String, String> result = {};
    for (var component in components) {
      final types = component['types'] as List<dynamic>;
      if (types.contains('locality')) {
        result['city'] = component['long_name'];
      } else if (types.contains('administrative_area_level_1')) {
        result['state'] = component['long_name'];
      } else if (types.contains('postal_code')) {
        result['postalCode'] = component['long_name'];
      }
    }
    return result;
  }

  String _extractIataCode(Prediction prediction, List<Airport> apiAirports) {
    // Try to find matching airport in API data first
    final googleAirportName = prediction.structuredFormatting?.mainText ??
        prediction.description?.split(',').first ??
        '';

    // Normalize names for better matching
    final normalizedGoogleName = _normalizeAirportName(googleAirportName);

    // Find first matching airport from API data
    final matchedAirport = apiAirports.firstWhere(
      (apiAirport) =>
          _normalizeAirportName(apiAirport.airportName ?? '') ==
          normalizedGoogleName,
      orElse: () => Airport(),
    );

    // Return API airport code if found
    if (matchedAirport.airportCode != null &&
        matchedAirport.airportCode!.isNotEmpty) {
      return matchedAirport.airportCode!;
    }

    // Fallback to regex parsing
    final matches = RegExp(r'\(([A-Z]{3})\)').firstMatch(googleAirportName);
    return matches?.group(1) ?? '';
  }

  String _normalizeAirportName(String name) {
    return name
        .toLowerCase()
        .replaceAll('international airport', '')
        .replaceAll(RegExp(r'[^a-z]'), '')
        .trim();
  }

  String _parseLocation(Map<String, dynamic> location) {
    return '${location['lat']}, ${location['lng']}';
  }
}
