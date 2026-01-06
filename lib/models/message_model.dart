import 'package:timetalk/models/era_model.dart';

class Message {
  final String id;
  final String originalText;
  final String encodedText;
  final String encryptedText;
  final Era era;
  final DateTime timestamp;
  final int transmissionTime; // milliseconds
  final List<TransmissionStep> steps;
  final MessageStatus status;
  final int cost;
  final double reliability;

  Message({
    required this.id,
    required this.originalText,
    required this.encodedText,
    required this.encryptedText,
    required this.era,
    required this.timestamp,
    required this.transmissionTime,
    required this.steps,
    this.status = MessageStatus.pending,
    required this.cost,
    required this.reliability,
  });

  Message copyWith({
    MessageStatus? status,
    List<TransmissionStep>? steps,
  }) {
    return Message(
      id: id,
      originalText: originalText,
      encodedText: encodedText,
      encryptedText: encryptedText,
      era: era,
      timestamp: timestamp,
      transmissionTime: transmissionTime,
      steps: steps ?? this.steps,
      status: status ?? this.status,
      cost: cost,
      reliability: reliability,
    );
  }
}

class TransmissionStep {
  final String nodeName;
  final DateTime timestamp;
  final int latency;
  final StepType type;
  final String description;
  final bool success;

  TransmissionStep({
    required this.nodeName,
    required this.timestamp,
    required this.latency,
    required this.type,
    required this.description,
    this.success = true,
  });
}

enum StepType {
  encoding,
  encryption,
  routing,
  transmission,
  relay,
  decryption,
  decoding,
  delivery,
}

enum MessageStatus {
  pending,
  encoding,
  encrypting,
  transmitting,
  delivered,
  failed,
  queued,
}

class MessageStats {
  int totalSent = 0;
  int totalFailed = 0;
  int totalCharacters = 0;
  double averageLatency = 0.0;
  int totalCost = 0;
  Map<String, int> messagesByEra = {};
  
  void recordMessage(Message message) {
    totalSent++;
    totalCharacters += message.originalText.length;
    totalCost += message.cost;
    
    // Update average latency
    averageLatency = (averageLatency * (totalSent - 1) + message.transmissionTime) / totalSent;
    
    // Track by era
    messagesByEra[message.era.id] = (messagesByEra[message.era.id] ?? 0) + 1;
  }
  
  void recordFailure() {
    totalFailed++;
  }
}