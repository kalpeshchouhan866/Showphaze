import 'dart:async';
import 'dart:developer';
import 'dart:isolate';

import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_positions_model.dart';

// Define the result class used by the isolate
class ParsedSessionResult {
  final List<SessionPositionsNewModel> sessionsWithoutPositions;
  final Map<String, List<PositionsDetails>> sessionPositionsMap;

  ParsedSessionResult({
    required this.sessionsWithoutPositions,
    required this.sessionPositionsMap,
  });
}

// New implementation of the isolate
void sessionProcessingIsolate(SendPort sendPort) async {
  final ReceivePort receivePort = ReceivePort();
  sendPort.send(receivePort.sendPort);

  await for (var message in receivePort) {
    final Map<String, dynamic> data = message['data'];
    final SendPort replyPort = message['sendPort'];

    try {
      // Debug the incoming data structure
      final dataType = data is Map
          ? 'Map'
          : (data is List ? 'List' : data.runtimeType.toString());
      log('Data type received in isolate: $dataType');

      // Safe parsing of response
      var singleResponse = ListResponse<SessionPositionsNewModel>.fromJson(
        data,
        (json) {
          try {
            return SessionPositionsNewModel.fromJson(json);
          } catch (e) {
            log('Error parsing session model: $e');
            return SessionPositionsNewModel(); // Return empty model on error
          }
        },
      );

      List<SessionPositionsNewModel> sessionsWithoutPositions = [];
      Map<String, List<PositionsDetails>> positionsMap = {};

      if (singleResponse.success ?? false) {
        List<SessionPositionsNewModel> sessions = singleResponse.data ?? [];
        log('Received ${sessions.length} sessions');

        for (var session in sessions) {
          final sessionId = session.sId ?? '';
          if (sessionId.isEmpty) {
            log('Warning: Session with empty ID found');
            continue;
          }

          // Store positions safely
          final positions = session.positionDataUniqe ?? [];
          log('Processing session $sessionId with ${positions.length} positions');

          if (positions.isNotEmpty) {
            positionsMap[sessionId] = List<PositionsDetails>.from(positions);
          } else {
            log('Warning: No positions found for session $sessionId');
            positionsMap[sessionId] = [];
          }

          // Create a deep copy of the session without positions
          Map<String, dynamic> sessionJson = session.toJson();
          sessionJson['positionDataUniqe'] =
              []; // Clear positions to save memory

          try {
            sessionsWithoutPositions
                .add(SessionPositionsNewModel.fromJson(sessionJson));
          } catch (e) {
            log('Error creating session copy: $e');
          }
        }
      } else {
        log('Response not successful or missing data');
      }

      final result = ParsedSessionResult(
        sessionsWithoutPositions: sessionsWithoutPositions,
        sessionPositionsMap: positionsMap,
      );

      log('Sending result with ${sessionsWithoutPositions.length} sessions and ${positionsMap.length} session position maps');
      replyPort.send(result);
    } catch (e, stack) {
      log('Error in sessionProcessingIsolate: $e\n$stack');
      replyPort.send(ParsedSessionResult(
        sessionsWithoutPositions: [],
        sessionPositionsMap: {},
      ));
    }
  }
}

// Updated function to run the isolate
Future<ParsedSessionResult> runSessionParsingInIsolate(
    dynamic responseData) async {
  final ReceivePort receivePort = ReceivePort();

  // Start isolate
  final Isolate isolate = await Isolate.spawn(
    sessionProcessingIsolate,
    receivePort.sendPort,
  );

  // Get the SendPort of the isolate
  final SendPort isolateSendPort = await receivePort.first;

  final responsePort = ReceivePort();

  // Send data to isolate
  isolateSendPort
      .send({'data': responseData, 'sendPort': responsePort.sendPort});

  // Wait for result from isolate
  final ParsedSessionResult result = await responsePort.first;

  // Cleanup
  receivePort.close();
  responsePort.close();
  isolate.kill(priority: Isolate.immediate); // Kill the isolate immediately

  return result;
}
