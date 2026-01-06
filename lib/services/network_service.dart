import 'dart:async';
import 'dart:math' as math;
import '../models/era_model.dart';
import '../models/message_model.dart';

class NetworkService {
  Era? currentEra;
  List<NetworkPacket> activePackets = [];
  final StreamController<NetworkEvent> _eventController = StreamController.broadcast();
  Stream<NetworkEvent> get events => _eventController.stream;

  void setEra(Era era) {
    currentEra = era;
    activePackets.clear();
  }

  Future<List<TransmissionStep>> simulateTransmission(
    String message,
    Era era,
  ) async {
    final steps = <TransmissionStep>[];
    final nodes = era.networkTopology;
    final random = math.Random();

    for (int i = 0; i < nodes.length - 1; i++) {
      final currentNode = nodes[i];
      final nextNode = nodes[i + 1];

      // Mark current node as active
      currentNode.isActive = true;
      _eventController.add(NetworkEvent(
        type: NetworkEventType.nodeActive,
        nodeName: currentNode.name,
      ));

      // Calculate latency based on protocol
      int latency = _calculateLatency(era, random);

      // Simulate transmission based on protocol
      switch (era.protocol) {
        case ProtocolType.storeAndForward:
          await _simulateStoreAndForward(currentNode, nextNode, message, latency, steps);
          break;
        case ProtocolType.circuitSwitching:
          await _simulateCircuitSwitching(currentNode, nextNode, latency, steps);
          break;
        case ProtocolType.packetSwitching:
          await _simulatePacketSwitching(currentNode, nextNode, message, latency, steps);
          break;
        case ProtocolType.cellularGSM:
          await _simulateCellularGSM(currentNode, nextNode, latency, steps);
          break;
        case ProtocolType.websocket:
          await _simulateWebSocket(currentNode, nextNode, latency, steps);
          break;
      }

      // Add random failures based on reliability
      if (random.nextDouble() > era.reliability) {
        steps.add(TransmissionStep(
          nodeName: currentNode.name,
          timestamp: DateTime.now(),
          latency: latency,
          type: StepType.transmission,
          description: 'Transmission failed - retrying',
          success: false,
        ));
        // Retry
        await Future.delayed(Duration(milliseconds: latency));
      }

      currentNode.isActive = false;
      await Future.delayed(Duration(milliseconds: latency));
    }

    // Final delivery
    final lastNode = nodes.last;
    lastNode.isActive = true;
    steps.add(TransmissionStep(
      nodeName: lastNode.name,
      timestamp: DateTime.now(),
      latency: 0,
      type: StepType.delivery,
      description: 'Message delivered successfully',
    ));

    _eventController.add(NetworkEvent(
      type: NetworkEventType.delivered,
      nodeName: lastNode.name,
    ));

    return steps;
  }

  int _calculateLatency(Era era, math.Random random) {
    // Add random jitter (±30%)
    final jitter = era.baseLatency * 0.3;
    return (era.baseLatency + (random.nextDouble() * jitter * 2 - jitter)).round();
  }

  Future<void> _simulateStoreAndForward(
    NetworkNode from,
    NetworkNode to,
    String message,
    int latency,
    List<TransmissionStep> steps,
  ) async {
    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.relay,
      description: 'Store message: "${message.substring(0, math.min(20, message.length))}..."',
    ));

    await Future.delayed(Duration(milliseconds: latency ~/ 2));

    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.transmission,
      description: 'Forward to ${to.name}',
    ));

    _createPacket(from, to, latency);
  }

  Future<void> _simulateCircuitSwitching(
    NetworkNode from,
    NetworkNode to,
    int latency,
    List<TransmissionStep> steps,
  ) async {
    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.routing,
      description: 'Establish circuit to ${to.name}',
    ));

    await Future.delayed(Duration(milliseconds: latency));

    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: 0,
      type: StepType.transmission,
      description: 'Voice data streaming',
    ));

    _createPacket(from, to, latency);
  }

  Future<void> _simulatePacketSwitching(
    NetworkNode from,
    NetworkNode to,
    String message,
    int latency,
    List<TransmissionStep> steps,
  ) async {
    // Split into packets
    final packetCount = (message.length / 64).ceil();
    
    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.routing,
      description: 'Split into $packetCount packets, routing to ${to.name}',
    ));

    for (int i = 0; i < packetCount; i++) {
      await Future.delayed(Duration(milliseconds: latency ~/ packetCount));
      _createPacket(from, to, latency, packetId: i);
    }

    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.transmission,
      description: 'All packets transmitted',
    ));
  }

  Future<void> _simulateCellularGSM(
    NetworkNode from,
    NetworkNode to,
    int latency,
    List<TransmissionStep> steps,
  ) async {
    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.routing,
      description: 'GSM handshake with ${to.name}',
    ));

    await Future.delayed(Duration(milliseconds: latency ~/ 3));

    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.transmission,
      description: 'SMS PDU encoding and transmission',
    ));

    _createPacket(from, to, latency);
  }

  Future<void> _simulateWebSocket(
    NetworkNode from,
    NetworkNode to,
    int latency,
    List<TransmissionStep> steps,
  ) async {
    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.routing,
      description: 'WebSocket frame to ${to.name}',
    ));

    steps.add(TransmissionStep(
      nodeName: from.name,
      timestamp: DateTime.now(),
      latency: latency,
      type: StepType.transmission,
      description: 'Binary frame with TLS 1.3',
    ));

    _createPacket(from, to, latency);
  }

  void _createPacket(NetworkNode from, NetworkNode to, int latency, {int? packetId}) {
    final packet = NetworkPacket(
      from: from,
      to: to,
      startTime: DateTime.now(),
      duration: latency,
      packetId: packetId,
    );
    activePackets.add(packet);
    
    _eventController.add(NetworkEvent(
      type: NetworkEventType.packetSent,
      nodeName: from.name,
      packet: packet,
    ));

    // Remove packet after duration
    Future.delayed(Duration(milliseconds: latency), () {
      activePackets.remove(packet);
      _eventController.add(NetworkEvent(
        type: NetworkEventType.packetReceived,
        nodeName: to.name,
        packet: packet,
      ));
    });
  }

  void dispose() {
    _eventController.close();
  }
}

class NetworkPacket {
  final NetworkNode from;
  final NetworkNode to;
  final DateTime startTime;
  final int duration;
  final int? packetId;

  NetworkPacket({
    required this.from,
    required this.to,
    required this.startTime,
    required this.duration,
    this.packetId,
  });

  double getProgress() {
    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    return (elapsed / duration).clamp(0.0, 1.0);
  }
}

class NetworkEvent {
  final NetworkEventType type;
  final String nodeName;
  final NetworkPacket? packet;

  NetworkEvent({
    required this.type,
    required this.nodeName,
    this.packet,
  });
}

enum NetworkEventType {
  nodeActive,
  packetSent,
  packetReceived,
  delivered,
  failed,
}