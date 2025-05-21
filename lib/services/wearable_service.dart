import 'dart:typed_data';

import 'package:wear/wear.dart' as wear;

class WearableException implements Exception {
  WearableException(this.message);
  final String message;
}

class WearableService {

  static final WearableService _instance = WearableService._internal();

  factory WearableService() {
    return _instance;
  }

  WearableService._internal();
  
 Future<void> sendZikrCountToWearable(int count) async {
    try {
      final nodeId = await _getPreferredNodeId();
      if (nodeId == null) {
        throw WearableException('No wearable device found.');
      }

      final messageClient = wear.MessageClient();
      await messageClient.sendMessage(
        nodeId,
        '/zikr_count',
        Uint8List.fromList(count.toString().codeUnits),
      );
    } catch (e) {
      throw WearableException('Error sending data to wearable: $e');
    }
  }

  Future<String?> _getPreferredNodeId() async {
    final nodeClient = wear.Wear.instance.nodeClient;
    final nodes = await nodeClient.connectedNodes;
    if (nodes.isNotEmpty) {
      return nodes.first.id;
    }
    return null;
  }

}

class MessageClient {
}

