import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_storke_btn.dart';
import 'controller/travel_day_controller.dart';

class TravelDayScreen extends StatefulWidget {
  const TravelDayScreen({super.key});

  @override
  State<TravelDayScreen> createState() => _TravelDayScreenState();
}

class _TravelDayScreenState extends State<TravelDayScreen> {
  final ScrollController _tableScrollController = ScrollController();

  late bool isMultiplePosition;
  late List<dynamic>? positionIdList;

  // late bool isClient;

  Map<String, int> _originalNumberOfDays = {};

  // Arguments
  late String? contractorName;
  late String? positionName;
  late String? contractorId;
  late String eventId;
  String? positionId;
  DateTime? positionStartDate;

  Map<String, dynamic>? existingTravelDayDetails;
  bool isEditMode = false;

  // Dropdown values
  String _travelDayType = 'Proceeding Position';
  String _numberOfDays = '1';

  final List<TextEditingController> _customAmountControllers = [];

  final TravelDayController _travelDayController =
      Get.put(TravelDayController());

  String _customAmountType = 'Per Day';
  final List<String> _customAmountTypes = ['Per Day', 'Lump Sum'];

  // Toggle
  bool _perDiem = false;

  // Radio button values (for non-perDiem mode)
  String _rate = 'Full Day';
  String _chargesAppliedTo = 'Contractor Only';

  // Controllers
  final TextEditingController _customAmountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  // Dropdown options
  final List<String> _travelDayTypes = [
    'Proceeding Position',
    'Following Position',
    'Both'
  ];
  final List<String> _dayOptions =
      List.generate(3, (index) => (index + 1).toString());

  final List<String> _rateOptions = ['Full Day', 'Half Day', 'Custom Amount'];
  final List<String> _chargesOptions = [
    'Contractor Only',
    'Customer Only',
    'Both'
  ];

  // Per Diem table data - each row has its own rate and charges
  final List<Map<String, dynamic>> _perDiemRows = [];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    contractorName = args['contractorName'] as String?;
    positionName = args['positionName'] as String?;
    // isClient = args['isClient'] ?? false;
    contractorId = args['contractorId'] as String?;
    eventId = args['eventId'] as String;
    positionId = args['positionId'] as String?;
    isEditMode = args['isEditMode'] ?? false;
    // Handle multiple positions
    isMultiplePosition = args['isMultiplePosition'] ?? false;
    positionIdList = args['positionIdList'] as List<dynamic>?;

    // Get position start date from arguments or use current date
    if (args['positionStartDate'] != null) {
      if (args['positionStartDate'] is DateTime) {
        positionStartDate = args['positionStartDate'] as DateTime;
      } else if (args['positionStartDate'] is String) {
        positionStartDate =
            DateTime.tryParse(args['positionStartDate'] as String);
      }
    }

    // For multiple positions
    if (isMultiplePosition &&
        positionIdList != null &&
        positionIdList!.isNotEmpty) {
      _initializeMultiplePositions();
    } else {
      positionStartDate ??= DateTime.now();
      // Check for existing travel day data (single position)
      existingTravelDayDetails =
          args['traveldayDetails'] as Map<String, dynamic>?;

      if (existingTravelDayDetails != null) {
        _prefillData();
      } else {
        _generatePerDiemRows();
      }
    }
  }

  void _initializeMultiplePositions() {
    DateTime? earliestDate;
    int maxNumberOfDays = 1;
    String? commonTravelDayType;
    int positionsWithTravelDay = 0;
    int positionsWithoutTravelDay = 0;
    bool anyPositionHasPerDiem = false;

    List<Map<String, dynamic>> allTravelRows = [];
    _originalNumberOfDays.clear(); // Clear previous data

    for (var position in positionIdList!) {
      // Get earliest date
      if (position.startDate != null) {
        DateTime? posDate = DateTime.tryParse(position.startDate);
        if (posDate != null &&
            (earliestDate == null || posDate.isBefore(earliestDate))) {
          earliestDate = posDate;
        }
      }

      // Check for existing travel day data
      if (position.traveldayDetails != null) {
        positionsWithTravelDay++;

        // Store original numberOfDays for this position
        int numDays = position.traveldayDetails.numberOfDays ?? 1;
        if (position.sId != null) {
          _originalNumberOfDays[position.sId] = numDays;
        }

        // Get travel day type from first position with data
        if (commonTravelDayType == null) {
          commonTravelDayType = position.traveldayDetails.travelDayType;
        }

        if (numDays > maxNumberOfDays) {
          maxNumberOfDays = numDays;
        }

        // Check if this position has Per Diem ON (different settings in travel details)
        if (position.traveldayDetails.travelDetails != null &&
            position.traveldayDetails.travelDetails.isNotEmpty) {
          List<dynamic> travelDetails = position.traveldayDetails.travelDetails;
          bool hasSameSettings =
              _checkAllSameSettingsForPosition(travelDetails);

          if (!hasSameSettings) {
            anyPositionHasPerDiem = true;
          }

          // Extract travel details with position info
          for (var detail in travelDetails) {
            String posName = position.positionName ?? '';
            // int suffix = position.positionOrder ?? 1;
            // String fullPositionName = '$posName-$suffix';

            String? contName;
            if (position.assignedContractor != null) {
              contName = position.assignedContractor.preferredName ??
                  '${position.assignedContractor.firstName ?? ''} ${position.assignedContractor.lastName ?? ''}'
                      .trim();
            }

            allTravelRows.add({
              'positionId': position.sId,
              'positionName': posName,
              'contractorName': contName ?? '',
              'date': detail.date,
              'rate': detail.rate,
              'customRateValue': detail.customRateValue,
              'chargesAppliesTo': detail.chargesAppliesTo,
              'customRateType': detail.customRateType,
            });
          }
        }
      } else {
        positionsWithoutTravelDay++;
      }
    }

    positionStartDate = earliestDate ?? DateTime.now();

    // Set info message if mixed
    if (positionsWithTravelDay > 0 && positionsWithoutTravelDay > 0) {}

    // If any position has travel day data, prefill with combined data
    if (allTravelRows.isNotEmpty) {
      isEditMode = true;
      _travelDayType = _travelDayController
          .convertTravelDayTypeFromApi(commonTravelDayType ?? 'both');
      _numberOfDays = maxNumberOfDays.toString();

      // Show table only when there's existing data for multiple positions
      _perDiem = true;

      if (anyPositionHasPerDiem || _travelDayType == 'Both') {
        _generatePerDiemRowsFromMultiplePositions(allTravelRows);
      } else {
        // Has data but all same settings - still show table
        _generatePerDiemRowsFromMultiplePositions(allTravelRows);
      }
    } else {
      // No data exists - show default radio buttons (not table)
      _perDiem = false;
      _rate = 'Full Day';
      _chargesAppliedTo = 'Contractor Only';
      _travelDayType = 'Proceeding Position'; // Set default type
      _numberOfDays = '1'; // Set default days
    }

    setState(() {});
  }

  bool _checkAllSameSettingsForPosition(List<dynamic> travelDetails) {
    if (travelDetails.isEmpty || travelDetails.length == 1) return true;

    final firstDetail = travelDetails.first;
    String firstRate = firstDetail is Map
        ? (firstDetail['rate'] ?? 'fullDay')
        : (firstDetail.rate ?? 'fullDay');
    String firstCharges = firstDetail is Map
        ? (firstDetail['chargesAppliesTo'] ?? 'contractor')
        : (firstDetail.chargesAppliesTo ?? 'contractor');
    num firstCustomValue = firstDetail is Map
        ? (firstDetail['customRateValue'] ?? 0)
        : (firstDetail.customRateValue ?? 0);
    String firstCustomType = firstDetail is Map
        ? (firstDetail['customRateType'] ?? 'perDay')
        : (firstDetail.customRateType ?? 'perDay');

    for (var detail in travelDetails.skip(1)) {
      String rate = detail is Map
          ? (detail['rate'] ?? 'fullDay')
          : (detail.rate ?? 'fullDay');
      String charges = detail is Map
          ? (detail['chargesAppliesTo'] ?? 'contractor')
          : (detail.chargesAppliesTo ?? 'contractor');
      num customValue = detail is Map
          ? (detail['customRateValue'] ?? 0)
          : (detail.customRateValue ?? 0);
      String customType = detail is Map
          ? (detail['customRateType'] ?? 'perDay')
          : (detail.customRateType ?? 'perDay');

      if (rate != firstRate || charges != firstCharges) {
        return false;
      }

      if (rate == 'custom' &&
          (customValue != firstCustomValue || customType != firstCustomType)) {
        return false;
      }
    }

    return true;
  }

  void _generatePerDiemRowsFromMultiplePositions(
      List<Map<String, dynamic>> allTravelRows) {
    _perDiemRows.clear();

    for (var controller in _customAmountControllers) {
      controller.dispose();
    }
    _customAmountControllers.clear();

    // Sort by positionId first (to keep each position's rows together), then by date
    allTravelRows.sort((a, b) {
      // First sort by positionId to group each position's rows together
      String posIdA = a['positionId']?.toString() ?? '';
      String posIdB = b['positionId']?.toString() ?? '';
      int posIdCompare = posIdA.compareTo(posIdB);
      if (posIdCompare != 0) return posIdCompare;

      // Then sort by date within each position
      DateTime dateA;
      DateTime dateB;

      if (a['date'] is DateTime) {
        dateA = a['date'];
      } else {
        dateA =
            DateTime.tryParse(a['date']?.toString() ?? '') ?? DateTime.now();
      }

      if (b['date'] is DateTime) {
        dateB = b['date'];
      } else {
        dateB =
            DateTime.tryParse(b['date']?.toString() ?? '') ?? DateTime.now();
      }

      return dateA.compareTo(dateB);
    });

    int slNo = 1;
    for (var row in allTravelRows) {
      String rateValue = row['rate'] ?? 'fullDay';
      var customValue = row['customRateValue'];
      String customType = row['customRateType'] ?? 'perDay';
      String chargesValue = row['chargesAppliesTo'] ?? 'contractor';
      var dateValue = row['date'];

      final controller = TextEditingController(
        text: (customValue ?? 0).toString(),
      );
      _customAmountControllers.add(controller);

      DateTime date;
      if (dateValue is DateTime) {
        date = dateValue;
      } else {
        date = DateTime.tryParse(dateValue?.toString() ?? '') ?? DateTime.now();
      }

      _perDiemRows.add({
        'slNo': slNo++,
        'positionId': row['positionId'],
        'positionName': row['positionName'] ?? '',
        'contractorName': row['contractorName'] ?? '',
        'date': date,
        'rate': _travelDayController.convertRateFromApi(rateValue),
        'customAmount': (customValue ?? '').toString(),
        'customAmountType':
            _travelDayController.convertCustomRateTypeFromApi(customType),
        'chargesAppliedTo':
            _travelDayController.convertChargesFromApi(chargesValue),
        'type': _determineTravelType(date),
      });
    }
  }

  // ADD THIS METHOD
  void _prefillData() {
    if (existingTravelDayDetails == null) return;

    // Set travel day type
    _travelDayType = _travelDayController.convertTravelDayTypeFromApi(
        existingTravelDayDetails!['travelDayType'] ?? 'both');

    // Set number of days
    _numberOfDays = (existingTravelDayDetails!['numberOfDays'] ?? 1).toString();

    // Set note
    _noteController.text = existingTravelDayDetails!['note'] ?? '';

    // Get travel details
    List<dynamic>? travelDetails = existingTravelDayDetails!['travelDetails'];

    if (_travelDayType == 'Both' &&
        travelDetails != null &&
        travelDetails.isNotEmpty) {
      // Check if all travel details have the same rate and charges
      bool allSameSettings = _checkAllSameSettings(travelDetails);

      if (allSameSettings) {
        // All same settings - Per Diem OFF, use radio buttons
        _perDiem = false;
        final firstDetail = travelDetails.first;
        _rate = _travelDayController
            .convertRateFromApi(firstDetail['rate'] ?? 'fullDay');
        _chargesAppliedTo = _travelDayController.convertChargesFromApi(
            firstDetail['chargesAppliesTo'] ?? 'contractor');

        if (firstDetail['rate'] == 'custom') {
          _customAmountController.text =
              (firstDetail['customRateValue'] ?? 0).toString();
          _customAmountType = _travelDayController.convertCustomRateTypeFromApi(
              firstDetail['customRateType'] ?? 'perDay');
        }

        _generatePerDiemRows();
      } else {
        // Different settings - Per Diem ON, show table
        _perDiem = true;
        _generatePerDiemRowsFromExisting(travelDetails);
      }
    } else if (travelDetails != null && travelDetails.isNotEmpty) {
      // Not "Both" type - just use radio buttons
      _perDiem = false;
      final firstDetail = travelDetails.first;
      _rate = _travelDayController
          .convertRateFromApi(firstDetail['rate'] ?? 'fullDay');
      _chargesAppliedTo = _travelDayController.convertChargesFromApi(
          firstDetail['chargesAppliesTo'] ?? 'contractor');

      if (firstDetail['rate'] == 'custom') {
        _customAmountController.text =
            (firstDetail['customRateValue'] ?? 0).toString();
        _customAmountType = _travelDayController.convertCustomRateTypeFromApi(
            firstDetail['customRateType'] ?? 'perDay');
      }

      _generatePerDiemRows();
    } else {
      _generatePerDiemRows();
    }

    setState(() {});
  }

// ADD THIS NEW METHOD - Check if all travel details have the same settings
  bool _checkAllSameSettings(List<dynamic> travelDetails) {
    if (travelDetails.isEmpty || travelDetails.length == 1) return true;

    final firstDetail = travelDetails.first;
    String firstRate = firstDetail['rate'] ?? 'fullDay';
    String firstCharges = firstDetail['chargesAppliesTo'] ?? 'contractor';
    num firstCustomValue = firstDetail['customRateValue'] ?? 0;
    String firstCustomType = firstDetail['customRateType'] ?? 'perDay';

    for (var detail in travelDetails.skip(1)) {
      String rate = detail['rate'] ?? 'fullDay';
      String charges = detail['chargesAppliesTo'] ?? 'contractor';
      num customValue = detail['customRateValue'] ?? 0;
      String customType = detail['customRateType'] ?? 'perDay';

      // If rate or charges are different, return false
      if (rate != firstRate || charges != firstCharges) {
        return false;
      }

      // For custom rate, also check the value and type
      if (rate == 'custom' &&
          (customValue != firstCustomValue || customType != firstCustomType)) {
        return false;
      }
    }

    return true;
  }

  // ADD THIS METHOD
  void _generatePerDiemRowsFromExisting(List<dynamic> travelDetails) {
    _perDiemRows.clear();

    // Dispose old controllers
    for (var controller in _customAmountControllers) {
      controller.dispose();
    }
    _customAmountControllers.clear();

    int slNo = 1;
    for (var detail in travelDetails) {
      final controller = TextEditingController(
        text: (detail['customRateValue'] ?? 0).toString(),
      );
      _customAmountControllers.add(controller);

      // Parse the date
      DateTime date;
      if (detail['date'] is DateTime) {
        date = detail['date'];
      } else {
        date = DateTime.tryParse(detail['date'] ?? '') ?? DateTime.now();
      }

      _perDiemRows.add({
        'slNo': slNo++,
        'positionName': positionName ?? '',
        'contractorName': contractorName ?? '',
        'date': date,
        'rate': _travelDayController
            .convertRateFromApi(detail['rate'] ?? 'fullDay'),
        'customAmount': (detail['customRateValue'] ?? '').toString(),
        'customAmountType': _travelDayController
            .convertCustomRateTypeFromApi(detail['customRateType'] ?? 'perDay'),
        'chargesAppliedTo': _travelDayController
            .convertChargesFromApi(detail['chargesAppliesTo'] ?? 'contractor'),
        'type': _determineTravelType(date),
      });
    }
  }

  // ADD THIS METHOD
  String _determineTravelType(DateTime date) {
    if (positionStartDate == null) return 'proceeding';
    return date.isBefore(positionStartDate!) ? 'proceeding' : 'following';
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _noteController.dispose();
    _tableScrollController.dispose();
    for (var controller in _customAmountControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _generatePerDiemRows() {
    _perDiemRows.clear();

    // Dispose old controllers
    for (var controller in _customAmountControllers) {
      controller.dispose();
    }
    _customAmountControllers.clear();

    int days = int.tryParse(_numberOfDays) ?? 1;

    // For multiple positions, generate rows for each position
    if (isMultiplePosition &&
        positionIdList != null &&
        positionIdList!.isNotEmpty) {
      int slNo = 1;

      for (var position in positionIdList!) {
        String posName = position.positionName ?? '';

        String? contName;
        if (position.assignedContractor != null) {
          contName = position.assignedContractor.preferredName ??
              '${position.assignedContractor.firstName ?? ''} ${position.assignedContractor.lastName ?? ''}'
                  .trim();
        }

        DateTime posStartDate =
            DateTime.tryParse(position.startDate ?? '') ?? positionStartDate!;

        // Generate rows based on travel day type
        if (_travelDayType == 'Both') {
          // Generate "Proceeding" rows (before position date)
          for (int i = days; i >= 1; i--) {
            DateTime date = posStartDate.subtract(Duration(days: i));
            _perDiemRows.add({
              'slNo': slNo++,
              'positionId': position.sId,
              'positionName': posName,
              'contractorName': contName ?? '',
              'date': date,
              'rate': 'Full Day',
              'customAmount': '',
              'customAmountType': 'Per Day',
              'chargesAppliedTo': 'Contractor Only',
              'type': 'proceeding',
            });
            _customAmountControllers.add(TextEditingController());
          }

          // Generate "Following" rows (after position date)
          for (int i = 1; i <= days; i++) {
            DateTime date = posStartDate.add(Duration(days: i));
            _perDiemRows.add({
              'slNo': slNo++,
              'positionId': position.sId,
              'positionName': posName,
              'contractorName': contName ?? '',
              'date': date,
              'rate': 'Full Day',
              'customAmount': '',
              'customAmountType': 'Per Day',
              'chargesAppliedTo': 'Contractor Only',
              'type': 'following',
            });
            _customAmountControllers.add(TextEditingController());
          }
        } else if (_travelDayType == 'Proceeding Position') {
          // Generate only "Proceeding" rows
          for (int i = days; i >= 1; i--) {
            DateTime date = posStartDate.subtract(Duration(days: i));
            _perDiemRows.add({
              'slNo': slNo++,
              'positionId': position.sId,
              'positionName': posName,
              'contractorName': contName ?? '',
              'date': date,
              'rate': 'Full Day',
              'customAmount': '',
              'customAmountType': 'Per Day',
              'chargesAppliedTo': 'Contractor Only',
              'type': 'proceeding',
            });
            _customAmountControllers.add(TextEditingController());
          }
        } else if (_travelDayType == 'Following Position') {
          // Generate only "Following" rows
          for (int i = 1; i <= days; i++) {
            DateTime date = posStartDate.add(Duration(days: i));
            _perDiemRows.add({
              'slNo': slNo++,
              'positionId': position.sId,
              'positionName': posName,
              'contractorName': contName ?? '',
              'date': date,
              'rate': 'Full Day',
              'customAmount': '',
              'customAmountType': 'Per Day',
              'chargesAppliedTo': 'Contractor Only',
              'type': 'following',
            });
            _customAmountControllers.add(TextEditingController());
          }
        }
      }
    } else {
      // Single position - original logic
      int slNo = 1;

      if (_travelDayType == 'Both') {
        // Generate "Proceeding" rows (before position date)
        for (int i = days; i >= 1; i--) {
          DateTime date = positionStartDate!.subtract(Duration(days: i));
          _perDiemRows.add({
            'slNo': slNo++,
            'positionName': positionName ?? '',
            'contractorName': contractorName ?? '',
            'date': date,
            'rate': 'Full Day',
            'customAmount': '',
            'customAmountType': 'Per Day',
            'chargesAppliedTo': 'Contractor Only',
            'type': 'proceeding',
          });
          _customAmountControllers.add(TextEditingController());
        }
        // Generate "Following" rows (after position date)
        for (int i = 1; i <= days; i++) {
          DateTime date = positionStartDate!.add(Duration(days: i));
          _perDiemRows.add({
            'slNo': slNo++,
            'positionName': positionName ?? '',
            'contractorName': contractorName ?? '',
            'date': date,
            'rate': 'Full Day',
            'customAmount': '',
            'customAmountType': 'Per Day',
            'chargesAppliedTo': 'Contractor Only',
            'type': 'following',
          });
          _customAmountControllers.add(TextEditingController());
        }
      } else if (_travelDayType == 'Proceeding Position') {
        // Generate only "Proceeding" rows
        for (int i = days; i >= 1; i--) {
          DateTime date = positionStartDate!.subtract(Duration(days: i));
          _perDiemRows.add({
            'slNo': slNo++,
            'positionName': positionName ?? '',
            'contractorName': contractorName ?? '',
            'date': date,
            'rate': 'Full Day',
            'customAmount': '',
            'customAmountType': 'Per Day',
            'chargesAppliedTo': 'Contractor Only',
            'type': 'proceeding',
          });
          _customAmountControllers.add(TextEditingController());
        }
      } else if (_travelDayType == 'Following Position') {
        // Generate only "Following" rows
        for (int i = 1; i <= days; i++) {
          DateTime date = positionStartDate!.add(Duration(days: i));
          _perDiemRows.add({
            'slNo': slNo++,
            'positionName': positionName ?? '',
            'contractorName': contractorName ?? '',
            'date': date,
            'rate': 'Full Day',
            'customAmount': '',
            'customAmountType': 'Per Day',
            'chargesAppliedTo': 'Contractor Only',
            'type': 'following',
          });
          _customAmountControllers.add(TextEditingController());
        }
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool showBothOptions = _travelDayType == 'Both';
    // final bool showPerDiemTable = (isMultiplePosition && _perDiem) || (_perDiem && !isMultiplePosition);
    final bool showPerDiemTable = _perDiem;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
          child: Column(
            children: [
              // Toolbar
              CommonToolBar(),
              SizedBox(height: 2.h),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Main Container
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            const Center(
                              child: CustomText(
                                text: "Travel Day",
                                textColor: deepkyBlueColor,
                                textSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 3.h),

                            // Travel day type dropdowns - Add enabled parameter
                            if (showBothOptions)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomDropdownButton(
                                      heading: "Travel day type:",
                                      items: _travelDayTypes,
                                      selectedValue: _travelDayType,
                                      suggestion: 'Select type',
                                      onChanged: (value) {
                                        // if (isClient) return;
                                        setState(() {
                                          _travelDayType =
                                              value ?? 'Proceeding Position';
                                          _perDiem = false;
                                          _generatePerDiemRows();
                                        });
                                      },
                                      dropdownBgColor: blackColor,
                                      textColor: whiteColor,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: CustomDropdownButton(
                                      heading: "Number of Days:",
                                      items: _dayOptions,
                                      selectedValue: _numberOfDays,
                                      suggestion: 'Select days',
                                      onChanged: (value) {
                                        setState(() {
                                          _numberOfDays = value ?? '1';

                                          // Only regenerate rows if Per Diem is ON
                                          if (_perDiem) {
                                            _generatePerDiemRows();
                                          }
                                        });
                                      },
                                      dropdownBgColor: blackColor,
                                      textColor: whiteColor,
                                    ),
                                  ),
                                ],
                              )
                            else
                              CustomDropdownButton(
                                heading: "Travel day type:",
                                items: _travelDayTypes,
                                selectedValue: _travelDayType,
                                suggestion: 'Select type',
                                onChanged: (value) {
                                  setState(() {
                                    _travelDayType =
                                        value ?? 'Proceeding Position';

                                    // Check if any position has data for this travel day type
                                    bool hasDataForType = false;
                                    if (isMultiplePosition &&
                                        positionIdList != null) {
                                      // Convert selected dropdown value to API format for comparison
                                      String selectedApiType =
                                          _travelDayController
                                              .convertTravelDayTypeToApi(
                                                  value ??
                                                      'Proceeding Position');

                                      for (var position in positionIdList!) {
                                        if (position.traveldayDetails != null) {
                                          String positionType = position
                                                  .traveldayDetails
                                                  .travelDayType ??
                                              '';

                                          // Direct comparison of API values
                                          if (positionType == selectedApiType) {
                                            hasDataForType = true;
                                            break;
                                          }
                                        }
                                      }
                                    }

                                    // If no data exists for this type, show default radio buttons
                                    if (!hasDataForType) {
                                      _perDiem = false;
                                      _rate = 'Full Day';
                                      _chargesAppliedTo = 'Contractor Only';
                                      _customAmountController.clear();
                                      _perDiemRows.clear();

                                      // Clear custom amount controllers
                                      for (var controller
                                          in _customAmountControllers) {
                                        controller.dispose();
                                      }
                                      _customAmountControllers.clear();
                                    } else {
                                      // Has data, show Per Diem table and regenerate from existing data
                                      _perDiem = true;
                                      _generatePerDiemRows();
                                    }
                                  });
                                },
                                dropdownBgColor: blackColor,
                                textColor: whiteColor,
                              ),

                            // Per Diem toggle - Disable when isClient
                            if (showBothOptions) ...[
                              SizedBox(height: 1.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const CustomText(
                                    text: "Per Diem",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                  SizedBox(width: 2.w),
                                  Switch(
                                    value: _perDiem,
                                    onChanged: (value) {
                                      setState(() {
                                        _perDiem = value;
                                        if (_perDiem) {
                                          _generatePerDiemRows();
                                        }
                                      });
                                    },
                                    activeColor: pinkColor,
                                    activeTrackColor:
                                        pinkColor.withOpacity(0.5),
                                    inactiveThumbColor: whiteColor,
                                    inactiveTrackColor:
                                        whiteColor.withOpacity(0.3),
                                  ),
                                ],
                              ),
                            ],

                            SizedBox(height: 2.h),

                            if (showPerDiemTable) ...[
                              _buildPerDiemTable(),
                              SizedBox(height: 2.h),
                            ],

                            // Rate section - Disable radio buttons and hide when isClient
                            if (!showPerDiemTable) ...[
                              const CustomText(
                                text: "Rate:",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              SizedBox(height: 1.h),
                              Wrap(
                                spacing: 2.w,
                                runSpacing: 1.h,
                                children: [
                                  _buildRadioOption(
                                    label: "Full Day",
                                    value: "Full Day",
                                    groupValue: _rate,
                                    onChanged: (value) {
                                      //  if (isClient) return;
                                      setState(() {
                                        _rate = value!;
                                      });
                                    },
                                  ),
                                  _buildRadioOption(
                                    label: "Half Day",
                                    value: "Half Day",
                                    groupValue: _rate,
                                    onChanged: (value) {
                                      //  if (isClient) return;
                                      setState(() {
                                        _rate = value!;
                                      });
                                    },
                                  ),
                                  _buildRadioOption(
                                    label: "Custom Amount",
                                    value: "Custom Amount",
                                    groupValue: _rate,
                                    onChanged: (value) {
                                      //  if (isClient) return;
                                      setState(() {
                                        _rate = value!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              if (_rate == "Custom Amount") ...[
                                SizedBox(height: 1.5.h),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 120,
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: CustomTextField(
                                          controller: _customAmountController,
                                          hintText: "0",
                                          prefixText: "\$ ",
                                          textInputType: TextInputType.number,
                                          borderColor:
                                              whiteColor.withOpacity(0.5),
                                          // enabled: !isClient,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    CustomDropdownButton(
                                      items: _customAmountTypes,
                                      selectedValue: _customAmountType,
                                      suggestion: 'Select',
                                      onChanged: (value) {
                                        setState(() {
                                          _customAmountType =
                                              value ?? 'Per Day';
                                        });
                                      },
                                      customHeight: 50,
                                      customWidth: 140,
                                      dropdownBgColor: blackColor,
                                      textColor: whiteColor,
                                    ),
                                  ],
                                ),
                              ],
                              SizedBox(height: 2.h),
                            ],

                            // Hide "Charges Applied To" section when isClient is true
                            if (!showPerDiemTable) ...[
                              const CustomText(
                                text: "Charges Applied To:",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              SizedBox(height: 1.h),
                              Wrap(
                                spacing: 2.w,
                                runSpacing: 1.h,
                                children: [
                                  _buildRadioOption(
                                    label: "Contractor Only",
                                    value: "Contractor Only",
                                    groupValue: _chargesAppliedTo,
                                    onChanged: (value) {
                                      setState(() {
                                        _chargesAppliedTo = value!;
                                      });
                                    },
                                  ),
                                  _buildRadioOption(
                                    label: "Customer Only",
                                    value: "Customer Only",
                                    groupValue: _chargesAppliedTo,
                                    onChanged: (value) {
                                      setState(() {
                                        _chargesAppliedTo = value!;
                                      });
                                    },
                                  ),
                                  _buildRadioOption(
                                    label: "Both",
                                    value: "Both",
                                    groupValue: _chargesAppliedTo,
                                    onChanged: (value) {
                                      setState(() {
                                        _chargesAppliedTo = value!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                            ],

                            // Note section - Disable when isClient
                            CustomTextField(
                              controller: _noteController,
                              heading: "Note:",
                              hintText: "Enter note...",
                              maxLines: 4,
                              borderColor: whiteColor.withOpacity(0.5),
                              // enabled: !isClient,
                            ),

                            SizedBox(height: 3.h),

                            // Buttons - Conditionally show based on isClient
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Close Button
                                SizedBox(
                                  width: 35.w,
                                  child: CustomStrokeBtn(
                                    onTap: () {
                                      Get.back();
                                    },
                                    title: "Close",
                                  ),
                                ),

                                // Save Button - Hide when isClient is true
                                // if (!isClient) ...[
                                SizedBox(width: 4.w),
                                CustomButton(
                                  width: 35.w,
                                  onTap: () async {
                                    await _saveTravelDay();
                                  },
                                  color: pinkColor,
                                  title: "Save",
                                ),
                                // ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerDiemTable() {
    return Column(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            setState(() {});
            return false;
          },
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _tableScrollController,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pinkColor),
              ),
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                children: [
                  // Header Row
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      border: Border(
                        bottom: BorderSide(color: pinkColor),
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    child: Row(
                      children: [
                        _buildHeaderCell('Sl No.', 60),
                        _buildHeaderCell('Position Name', 120),
                        _buildHeaderCell('Contractor Name', 140),
                        _buildHeaderCell('Date', 140),
                        _buildHeaderCell('Rate', 180),
                        // Hide "Charges Applied To" column when isClient is true
                        // if (!isClient)
                        _buildHeaderCell('Charges Applied To', 160),
                      ],
                    ),
                  ),

                  // Data Rows
                  ..._perDiemRows.asMap().entries.map((entry) {
                    int index = entry.key;
                    Map<String, dynamic> row = entry.value;
                    bool isCustomAmount = row['rate'] == 'Custom Amount';
                    bool isLastRow = index == _perDiemRows.length - 1;

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border(
                          bottom: isLastRow
                              ? BorderSide.none
                              : const BorderSide(color: pinkColor),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ... existing cells (Sl No, Position Name, Contractor Name, Date) ...
                          SizedBox(
                            width: 60,
                            child: Text(
                              row['slNo'].toString(),
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: Text(
                              row['positionName'] ?? '-',
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(
                            width: 140,
                            child: Text(
                              (row['contractorName'] == null ||
                                      row['contractorName']
                                          .toString()
                                          .trim()
                                          .isEmpty)
                                  ? 'Not Assigned'
                                  : row['contractorName'],
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(
                            width: 140,
                            child: Text(
                              DateFormat('E MM/dd/yyyy').format(row['date']),
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          // Rate - Disable when isClient
                          SizedBox(
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomDropdownButton(
                                  items: _rateOptions,
                                  selectedValue: row['rate'],
                                  suggestion: 'Select',
                                  onChanged: (value) {
                                    // if (isClient) return;
                                    setState(() {
                                      _perDiemRows[index]['rate'] =
                                          value ?? 'Full Day';
                                    });
                                  },
                                  customHeight: isTab() ? 35 : 40,
                                  customWidth: isCustomAmount ? 200 : 160,
                                  fontSize: isTab() ? 6 : 9,
                                  dropdownBgColor: blackColor,
                                  textColor: whiteColor,
                                ),
                                if (isCustomAmount) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 70,
                                        height: 35,
                                        child: TextField(
                                          controller:
                                              _customAmountControllers[index],
                                          keyboardType: TextInputType.number,
                                          // enabled: !isClient,
                                          style: TextStyle(
                                            color: whiteColor,
                                            fontSize: isTab() ? 6.sp : 9.sp,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: "0",
                                            hintStyle: TextStyle(
                                              color:
                                                  whiteColor.withOpacity(0.5),
                                              fontSize: isTab() ? 6.sp : 9.sp,
                                            ),
                                            prefixText: "\$ ",
                                            prefixStyle: TextStyle(
                                              color: whiteColor,
                                              fontSize: isTab() ? 6.sp : 9.sp,
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 8),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: BorderSide(
                                                  color: whiteColor
                                                      .withOpacity(0.5)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: BorderSide(
                                                  color: whiteColor
                                                      .withOpacity(0.5)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: pinkColor),
                                            ),
                                          ),
                                          onChanged: (value) {
                                            _perDiemRows[index]
                                                ['customAmount'] = value;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      CustomDropdownButton(
                                        items: _customAmountTypes,
                                        selectedValue: row['customAmountType'],
                                        suggestion: 'Select',
                                        onChanged: (value) {
                                          // if (isClient) return;
                                          setState(() {
                                            _perDiemRows[index]
                                                    ['customAmountType'] =
                                                value ?? 'Per Day';
                                          });
                                        },
                                        customHeight: 35,
                                        customWidth: 120,
                                        fontSize: isTab() ? 6 : 9,
                                        dropdownBgColor: blackColor,
                                        textColor: whiteColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Hide "Charges Applied To" cell when isClient is true
                          // if (!isClient)
                          SizedBox(
                            width: 170,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomDropdownButton(
                                  items: _chargesOptions,
                                  selectedValue: row['chargesAppliedTo'],
                                  suggestion: 'Select',
                                  onChanged: (value) {
                                    setState(() {
                                      _perDiemRows[index]['chargesAppliedTo'] =
                                          value ?? 'Contractor Only';
                                    });
                                  },
                                  customHeight: isTab() ? 35 : 40,
                                  customWidth: 160,
                                  fontSize: isTab() ? 6 : 9,
                                  dropdownBgColor: blackColor,
                                  textColor: whiteColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 0.5.h),
        _buildCustomScrollbar(),
        SizedBox(height: 0.5.h),
        const CustomText(
          text: "Scroll right to see more",
          textColor: whiteColor,
          textSize: 10,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRadioOption({
    required String label,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: onChanged,
            activeColor: pinkColor,
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return pinkColor;
              }
              return whiteColor;
            }),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          CustomText(
            text: label,
            textColor: whiteColor,
            textSize: 11,
          ),
        ],
      ),
    );
  }

  Future<void> _saveTravelDay() async {
    // Validation
    if (!_perDiem &&
        _rate == "Custom Amount" &&
        _customAmountController.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter custom amount");
      return;
    }

    // Validation for per diem custom amounts
    if (_perDiem) {
      for (int i = 0; i < _perDiemRows.length; i++) {
        if (_perDiemRows[i]['rate'] == 'Custom Amount' &&
            _customAmountControllers[i].text.isEmpty) {
          CustomWidgets.errorSnackBar(
              content: "Please enter custom amount for row ${i + 1}");
          return;
        }
      }
    }

    // Handle multiple positions
    if (isMultiplePosition &&
        positionIdList != null &&
        positionIdList!.isNotEmpty) {
      if (_perDiem && _travelDayType == 'Both') {
        // Update customAmount values from controllers
        for (int i = 0; i < _perDiemRows.length; i++) {
          _perDiemRows[i]['customAmount'] = _customAmountControllers[i].text;
        }

        await _travelDayController.addTravelDayPerDiemMultiplePositions(
          eventId: eventId,
          travelDayType: _travelDayType,
          numberOfDays: int.parse(_numberOfDays),
          perDiemRows: _perDiemRows,
          positionIdList: positionIdList!,
          originalNumberOfDays: _originalNumberOfDays, // Pass original values
          isEditMode: isEditMode,
        );
      } else {
        List<String> positionIds = positionIdList!
            .map((p) => p.sId as String? ?? '')
            .where((id) => id.isNotEmpty)
            .toList();

        if (positionIds.isEmpty) {
          CustomWidgets.errorSnackBar(content: "No valid positions selected");
          return;
        }

        await _travelDayController.addTravelDayForMultiplePositions(
          eventId: eventId,
          positionIds: positionIds,
          travelDayType: _travelDayType,
          numberOfDays: int.parse(_numberOfDays),
          rate: _rate,
          chargesAppliedTo: _chargesAppliedTo,
          customRateValue: _rate == "Custom Amount"
              ? double.tryParse(_customAmountController.text)
              : null,
          customRateType: _customAmountType,
          positionStartDate: positionStartDate!,
          positionIdList: positionIdList!,
          originalNumberOfDays: _originalNumberOfDays, // Pass original values
          isEditMode: isEditMode,
        );
      }
      return;
    }

    // Original single position logic remains the same...
    if (positionId == null || positionId!.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Position ID is required");
      return;
    }

    if (_perDiem && _travelDayType == 'Both') {
      for (int i = 0; i < _perDiemRows.length; i++) {
        _perDiemRows[i]['customAmount'] = _customAmountControllers[i].text;
      }

      await _travelDayController.addTravelDayPerDiem(
        eventId: eventId,
        positionId: positionId!,
        travelDayType: _travelDayType,
        numberOfDays: int.parse(_numberOfDays),
        note: _noteController.text,
        perDiemRows: _perDiemRows,
        isEditMode: isEditMode,
      );
    } else {
      await _travelDayController.addTravelDay(
        eventId: eventId,
        positionId: positionId!,
        travelDayType: _travelDayType,
        numberOfDays: int.parse(_numberOfDays),
        rate: _rate,
        chargesAppliedTo: _chargesAppliedTo,
        note: _noteController.text,
        customRateValue: _rate == "Custom Amount"
            ? double.tryParse(_customAmountController.text)
            : null,
        customRateType: _customAmountType,
        positionStartDate: positionStartDate!,
        isEditMode: isEditMode,
      );
    }
  }

  Widget _buildCustomScrollbar() {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        setState(() {});
        return true;
      },
      child: Builder(
        builder: (context) {
          double scrollFraction = 0.0;
          double thumbWidthFraction = 0.3;

          if (_tableScrollController.hasClients &&
              _tableScrollController.position.hasContentDimensions &&
              _tableScrollController.position.maxScrollExtent > 0) {
            scrollFraction = _tableScrollController.offset /
                _tableScrollController.position.maxScrollExtent;

            final viewportWidth =
                _tableScrollController.position.viewportDimension;
            final contentWidth =
                _tableScrollController.position.maxScrollExtent + viewportWidth;
            thumbWidthFraction = (viewportWidth / contentWidth).clamp(0.1, 1.0);
          }

          return Container(
            height: 6,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth;
                final thumbWidth = trackWidth * thumbWidthFraction;
                final maxThumbPosition = trackWidth - thumbWidth;
                final thumbPosition = maxThumbPosition * scrollFraction;

                return Stack(
                  children: [
                    Positioned(
                      left: thumbPosition.clamp(0.0, maxThumbPosition),
                      child: GestureDetector(
                        onHorizontalDragUpdate: (details) {
                          if (_tableScrollController.hasClients &&
                              _tableScrollController
                                  .position.hasContentDimensions &&
                              _tableScrollController.position.maxScrollExtent >
                                  0) {
                            final delta = details.delta.dx /
                                maxThumbPosition *
                                _tableScrollController.position.maxScrollExtent;
                            _tableScrollController.jumpTo(
                              (_tableScrollController.offset + delta).clamp(
                                0.0,
                                _tableScrollController.position.maxScrollExtent,
                              ),
                            );
                          }
                        },
                        child: Container(
                          width: thumbWidth,
                          height: 6,
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
