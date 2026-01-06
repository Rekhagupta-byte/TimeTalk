import 'dart:async';
import '../models/era_model.dart';
import '../models/message_model.dart';

class MessageService {
  final List<Message> _messageHistory = [];
  final MessageStats stats = MessageStats();
  final StreamController<Message> _messageController = StreamController.broadcast();
  
  Stream<Message> get messageStream => _messageController.stream;
  List<Message> get messageHistory => List.unmodifiable(_messageHistory);

  String encodeMessage(String text, Era era) {
    switch (era.id) {
      case 'telegraph':
        return _encodeToMorse(text);
      case 'telephone':
        return _encodeToVoice(text);
      case 'arpanet':
        return _encodeToEmail(text);
      case 'sms':
        return _encodeToGSM(text);
      case 'instant':
        return text; // No encoding needed
      default:
        return text;
    }
  }

  String _encodeToMorse(String text) {
    const morseCode = {
      'A': '.-', 'B': '-...', 'C': '-.-.', 'D': '-..', 'E': '.',
      'F': '..-.', 'G': '--.', 'H': '....', 'I': '..', 'J': '.---',
      'K': '-.-', 'L': '.-..', 'M': '--', 'N': '-.', 'O': '---',
      'P': '.--.', 'Q': '--.-', 'R': '.-.', 'S': '...', 'T': '-',
      'U': '..-', 'V': '...-', 'W': '.--', 'X': '-..-', 'Y': '-.--',
      'Z': '--..', '0': '-----', '1': '.----', '2': '..---',
      '3': '...--', '4': '....-', '5': '.....', '6': '-....',
      '7': '--...', '8': '---..', '9': '----.', ' ': '/',
    };

    return text.toUpperCase().split('').map((char) {
      return morseCode[char] ?? char;
    }).join(' ');
  }

  String _encodeToVoice(String text) {
    return '*ring ring* Operator: Connecting... *click* "$text" *end call*';
  }

  String _encodeToEmail(String text) {
    return '''MAIL FROM:<sender@arpanet.mil>
RCPT TO:<recipient@arpanet.mil>
DATA
Date: ${DateTime.now().toString()}
From: sender@arpanet.mil
To: recipient@arpanet.mil
Subject: Message

$text

.
QUIT''';
  }

  String _encodeToGSM(String text) {
    // Simulate GSM 7-bit encoding
    final encoded = text.length > 160 ? '${text.substring(0, 160)}...' : text;
    return 'GSM-7: $encoded (${encoded.length}/160 chars)';
  }

  void addMessage(Message message) {
    _messageHistory.insert(0, message);
    if (_messageHistory.length > 100) {
      _messageHistory.removeLast();
    }
    stats.recordMessage(message);
    _messageController.add(message);
  }

  int calculateCost(String text, Era era) {
    switch (era.id) {
      case 'telegraph':
        // Per-word charging
        return text.split(' ').length * era.cost;
      case 'telephone':
        // Per-minute charging (estimate 1 minute per 100 chars)
        return ((text.length / 100).ceil()) * era.cost;
      case 'sms':
        // Per-message charging
        return ((text.length / 160).ceil()) * era.cost;
      default:
        return era.cost;
    }
  }

  String generateHistoricalContext(Era era) {
    switch (era.id) {
      case 'telegraph':
        return '''📜 Historical Context:
• First message: "What hath God wrought" (1844)
• Revolutionized long-distance communication
• Used during American Civil War
• Atlantic cable connected continents (1866)
• Operators required Morse code training''';
      
      case 'telephone':
        return '''📜 Historical Context:
• Bell's first words: "Mr. Watson, come here" (1876)
• Manual switchboard operators
• Party lines shared by multiple households
• Long-distance calls were expensive
• "Number please?" era''';
      
      case 'arpanet':
        return '''📜 Historical Context:
• First ARPANET message: "LO" (system crashed)
• Connected 4 universities initially
• Birth of email (1971)
• TCP/IP standardized (1983)
• Foundation of modern internet''';
      
      case 'sms':
        return '''📜 Historical Context:
• First SMS: "Merry Christmas" (1992)
• Originally for network testing
• T9 predictive text revolutionized typing
• 160 character limit due to signaling
• Peak: 9.8 trillion messages (2012)''';
      
      case 'instant':
        return '''📜 Historical Context:
• WhatsApp founded (2009)
• Signal Protocol introduced (2013)
• End-to-end encryption standard
• Rich media and voice calls
• Over 2 billion users worldwide''';
      
      default:
        return '';
    }
  }

  List<ChallengeMode> getChallenges(Era era) {
    return [
      ChallengeMode(
        name: 'Speed Challenge',
        description: 'Send 10 messages as fast as possible',
        targetCount: 10,
        timeLimit: 60,
      ),
      ChallengeMode(
        name: 'Efficiency Challenge',
        description: 'Send message with minimal cost',
        targetCost: era.cost,
        timeLimit: 30,
      ),
      ChallengeMode(
        name: 'Decode Challenge',
        description: 'Decode intercepted message',
        targetCount: 1,
        timeLimit: 45,
      ),
    ];
  }

  void dispose() {
    _messageController.close();
  }
}

class ChallengeMode {
  final String name;
  final String description;
  final int targetCount;
  final int targetCost;
  final int timeLimit;

  ChallengeMode({
    required this.name,
    required this.description,
    this.targetCount = 0,
    this.targetCost = 0,
    required this.timeLimit,
  });
}