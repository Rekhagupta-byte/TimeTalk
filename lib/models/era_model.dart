class Era {
  final String id;
  final String name;
  final String yearRange;
  final String description;
  final List<String> features;
  final int charLimit;
  final int baseLatency; // milliseconds
  final double reliability; // 0.0 to 1.0
  final int cost; // cents per message
  final EraIcon icon;
  final EraColor color;
  final ProtocolType protocol;
  final EncryptionType encryption;
  final List<NetworkNode> networkTopology;
  final bool hasOperator;
  final bool supportsBinary;
  final bool supportsMultimedia;
  final String soundEffect;

  Era({
    required this.id,
    required this.name,
    required this.yearRange,
    required this.description,
    required this.features,
    required this.charLimit,
    required this.baseLatency,
    required this.reliability,
    required this.cost,
    required this.icon,
    required this.color,
    required this.protocol,
    required this.encryption,
    required this.networkTopology,
    this.hasOperator = false,
    this.supportsBinary = false,
    this.supportsMultimedia = false,
    this.soundEffect = '',
  });

  static List<Era> getAllEras() {
    return [
      Era(
        id: 'telegraph',
        name: 'Telegraph Era',
        yearRange: '1844-1900',
        description: 'Morse code transmission over electrical wires with manual relay stations',
        features: [
          'Morse Code Encoding',
          'Manual Relay Stations',
          'Character Limits',
          'Per-Word Charging',
          'Store-and-Forward',
        ],
        charLimit: 50,
        baseLatency: 3000,
        reliability: 0.85,
        cost: 25,
        icon: EraIcon.telegraph,
        color: EraColor.amber,
        protocol: ProtocolType.storeAndForward,
        encryption: EncryptionType.caesar,
        networkTopology: _getTelegraphTopology(),
        hasOperator: true,
        soundEffect: 'morse_beep',
      ),
      Era(
        id: 'telephone',
        name: 'Telephone Era',
        yearRange: '1876-1950',
        description: 'Voice transmission through switchboard operators and circuit switching',
        features: [
          'Manual Switchboard',
          'Circuit Switching',
          'Voice Encoding',
          'Rotary Dialing',
          'Operator Assistance',
        ],
        charLimit: 100,
        baseLatency: 2000,
        reliability: 0.90,
        cost: 15,
        icon: EraIcon.telephone,
        color: EraColor.green,
        protocol: ProtocolType.circuitSwitching,
        encryption: EncryptionType.none,
        networkTopology: _getTelephoneTopology(),
        hasOperator: true,
        soundEffect: 'rotary_dial',
      ),
      Era(
        id: 'arpanet',
        name: 'ARPANET Era',
        yearRange: '1969-1990',
        description: 'Early packet switching network with email and file transfer',
        features: [
          'Packet Switching',
          'TCP/IP Protocol',
          'Email System',
          'Command Line Interface',
          'Network Routing',
        ],
        charLimit: 200,
        baseLatency: 1500,
        reliability: 0.92,
        cost: 5,
        icon: EraIcon.computer,
        color: EraColor.blue,
        protocol: ProtocolType.packetSwitching,
        encryption: EncryptionType.pgp,
        networkTopology: _getArpanetTopology(),
        supportsBinary: true,
        soundEffect: 'modem_dial',
      ),
      Era(
        id: 'sms',
        name: 'SMS Era',
        yearRange: '1992-2010',
        description: 'Short text messages over cellular networks with GSM encoding',
        features: [
          '160 Character Limit',
          'GSM Encoding',
          'Cellular Towers',
          'T9 Predictive Text',
          'Delivery Reports',
        ],
        charLimit: 160,
        baseLatency: 1000,
        reliability: 0.95,
        cost: 10,
        icon: EraIcon.mobile,
        color: EraColor.purple,
        protocol: ProtocolType.cellularGSM,
        encryption: EncryptionType.a5,
        networkTopology: _getSMSTopology(),
        soundEffect: 'sms_send',
      ),
      Era(
        id: 'instant',
        name: 'Modern Instant',
        yearRange: '2010-Present',
        description: 'Real-time messaging with end-to-end encryption and rich media',
        features: [
          'Instant Delivery',
          'End-to-End Encryption',
          'Read Receipts',
          'Rich Media Support',
          'Cloud Sync',
        ],
        charLimit: 5000,
        baseLatency: 300,
        reliability: 0.99,
        cost: 0,
        icon: EraIcon.smartphone,
        color: EraColor.pink,
        protocol: ProtocolType.websocket,
        encryption: EncryptionType.signalProtocol,
        networkTopology: _getModernTopology(),
        supportsBinary: true,
        supportsMultimedia: true,
        soundEffect: 'notification',
      ),
    ];
  }

  static List<NetworkNode> _getTelegraphTopology() {
    return [
      NetworkNode('Sender Station', NodeType.sender, 0, 0.5),
      NetworkNode('Local Office', NodeType.relay, 0.2, 0.3),
      NetworkNode('Regional Hub', NodeType.relay, 0.5, 0.5),
      NetworkNode('Destination Office', NodeType.relay, 0.8, 0.3),
      NetworkNode('Receiver Station', NodeType.receiver, 1.0, 0.5),
    ];
  }

  static List<NetworkNode> _getTelephoneTopology() {
    return [
      NetworkNode('Caller', NodeType.sender, 0, 0.5),
      NetworkNode('Local Exchange', NodeType.relay, 0.25, 0.3),
      NetworkNode('Switchboard', NodeType.relay, 0.5, 0.5),
      NetworkNode('Trunk Line', NodeType.relay, 0.75, 0.3),
      NetworkNode('Recipient', NodeType.receiver, 1.0, 0.5),
    ];
  }

  static List<NetworkNode> _getArpanetTopology() {
    return [
      NetworkNode('Host A', NodeType.sender, 0, 0.5),
      NetworkNode('IMP 1', NodeType.router, 0.2, 0.3),
      NetworkNode('IMP 2', NodeType.router, 0.4, 0.7),
      NetworkNode('IMP 3', NodeType.router, 0.6, 0.3),
      NetworkNode('IMP 4', NodeType.router, 0.8, 0.7),
      NetworkNode('Host B', NodeType.receiver, 1.0, 0.5),
    ];
  }

  static List<NetworkNode> _getSMSTopology() {
    return [
      NetworkNode('Mobile A', NodeType.sender, 0, 0.5),
      NetworkNode('Cell Tower 1', NodeType.relay, 0.25, 0.3),
      NetworkNode('SMS Center', NodeType.server, 0.5, 0.5),
      NetworkNode('Cell Tower 2', NodeType.relay, 0.75, 0.7),
      NetworkNode('Mobile B', NodeType.receiver, 1.0, 0.5),
    ];
  }

  static List<NetworkNode> _getModernTopology() {
    return [
      NetworkNode('Device A', NodeType.sender, 0, 0.5),
      NetworkNode('CDN Edge', NodeType.server, 0.2, 0.3),
      NetworkNode('Load Balancer', NodeType.router, 0.4, 0.5),
      NetworkNode('Message Server', NodeType.server, 0.6, 0.3),
      NetworkNode('CDN Edge', NodeType.server, 0.8, 0.7),
      NetworkNode('Device B', NodeType.receiver, 1.0, 0.5),
    ];
  }
}

enum EraIcon {
  telegraph,
  telephone,
  computer,
  mobile,
  smartphone,
}

enum EraColor {
  amber,
  green,
  blue,
  purple,
  pink,
}

enum ProtocolType {
  storeAndForward,
  circuitSwitching,
  packetSwitching,
  cellularGSM,
  websocket,
}

enum EncryptionType {
  none,
  caesar,
  pgp,
  a5,
  signalProtocol,
}

class NetworkNode {
  final String name;
  final NodeType type;
  final double x; // 0.0 to 1.0
  final double y; // 0.0 to 1.0
  bool isActive = false;
  bool hasPacket = false;

  NetworkNode(this.name, this.type, this.x, this.y);
}

enum NodeType {
  sender,
  receiver,
  relay,
  router,
  server,
}