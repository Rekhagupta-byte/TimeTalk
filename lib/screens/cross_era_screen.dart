import 'package:flutter/material.dart';
import '../models/era_model.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';
import '../services/network_service.dart';
import '../services/encryption_service.dart';
import '../widgets/era_message_display.dart';

class CrossEraCommunicationScreen extends StatefulWidget {
  const CrossEraCommunicationScreen({Key? key}) : super(key: key);

  @override
  State<CrossEraCommunicationScreen> createState() => _CrossEraCommunicationScreenState();
}

class _CrossEraCommunicationScreenState extends State<CrossEraCommunicationScreen> {
  Era? senderEra;
  Era? receiverEra;
  
  final TextEditingController _messageController = TextEditingController();
  final MessageService messageService = MessageService();
  final NetworkService networkService = NetworkService();
  final EncryptionService encryptionService = EncryptionService();
  
  final List<CrossEraMessage> _conversation = [];
  bool _isSending = false;
  String _activeUser = 'sender'; // 'sender' or 'receiver'

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty || _isSending) return;
    
    final sender = _activeUser == 'sender' ? senderEra : receiverEra;
    final receiver = _activeUser == 'sender' ? receiverEra : senderEra;
    
    if (sender == null || receiver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both eras first!')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final originalText = _messageController.text;
      
      // Encode in sender's era format
      final encodedText = messageService.encodeMessage(originalText, sender);
      
      // Encrypt using sender's encryption
      encryptionService.setEra(sender);
      final encryptedText = encryptionService.encrypt(encodedText, sender.encryption);
      
      // Simulate network transmission through both eras
      networkService.setEra(sender);
      final steps = await networkService.simulateTransmission(encryptedText, sender);
      
      // Decrypt using receiver's decryption
      final decrypted = encryptionService.decrypt(encryptedText, sender.encryption);
      
      // Decode to receiver's era format
      final receiverFormatted = _convertToReceiverFormat(originalText, receiver);
      
      final crossEraMessage = CrossEraMessage(
        originalText: originalText,
        senderEra: sender,
        receiverEra: receiver,
        senderFormatted: encodedText,
        receiverFormatted: receiverFormatted,
        timestamp: DateTime.now(),
        transmissionTime: steps.fold(0, (sum, step) => sum + step.latency),
        fromSender: _activeUser == 'sender',
      );

      setState(() {
        _conversation.add(crossEraMessage);
        _messageController.clear();
        _isSending = false;
      });
    } catch (e) {
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  String _convertToReceiverFormat(String text, Era era) {
    // Convert message to look authentic in receiver's era
    switch (era.id) {
      case 'telegraph':
        // Uppercase, Morse code format
        return messageService.encodeMessage(text, era);
      
      case 'telephone':
        // Voice call format with operator
        return '📞 INCOMING CALL\n\n"${text.toUpperCase()}"\n\n*END TRANSMISSION*';
      
      case 'arpanet':
        // Email format
        return '''╔═══ ARPANET MESSAGE ═══╗
│ FROM: remote.user@net
│ TIME: ${DateTime.now().toString().substring(0, 19)}
│ SUBJ: Cross-Era Message
╚═══════════════════════╝

$text

[END OF MESSAGE]''';
      
      case 'sms':
        // SMS format with character count
        final truncated = text.length > 160 ? '${text.substring(0, 157)}...' : text;
        return '📱 NEW MESSAGE\n\n$truncated\n\n(${truncated.length}/160 chars)';
      
      case 'instant':
        // Modern chat format
        return text;
      
      default:
        return text;
    }
  }

  void _switchUser() {
    setState(() {
      _activeUser = _activeUser == 'sender' ? 'receiver' : 'sender';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F1E),
              Color(0xFF1A0E2E),
              Color(0xFF0F0F1E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Row(
                  children: [
                    // Sender Panel
                    Expanded(
                      child: _buildUserPanel(
                        'SENDER',
                        senderEra,
                        (era) => setState(() => senderEra = era),
                        _activeUser == 'sender',
                        true,
                      ),
                    ),
                    
                    // Middle divider
                    Container(
                      width: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.purple.withOpacity(0.3),
                            Colors.pink.withOpacity(0.3),
                            Colors.purple.withOpacity(0.3),
                          ],
                        ),
                      ),
                    ),
                    
                    // Receiver Panel
                    Expanded(
                      child: _buildUserPanel(
                        'RECEIVER',
                        receiverEra,
                        (era) => setState(() => receiverEra = era),
                        _activeUser == 'receiver',
                        false,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Message composer
              if (senderEra != null && receiverEra != null)
                _buildMessageComposer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.2),
            Colors.pink.withOpacity(0.1),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Colors.purple.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.purple, Colors.pink],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.swap_horiz, size: 28),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cross-Era Communication',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Experience how messages transform across different eras',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back to single era mode',
          ),
        ],
      ),
    );
  }

  Widget _buildUserPanel(
    String title,
    Era? selectedEra,
    Function(Era) onEraSelected,
    bool isActive,
    bool isSender,
  ) {
    return Container(
      color: isActive 
          ? Colors.purple.withOpacity(0.05)
          : Colors.transparent,
      child: Column(
        children: [
          // User header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isActive 
                  ? Colors.purple.withOpacity(0.2)
                  : Colors.black.withOpacity(0.2),
              border: Border(
                bottom: BorderSide(
                  color: isActive ? Colors.purple : Colors.grey.withOpacity(0.3),
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSender ? Icons.person : Icons.person_outline,
                  color: isActive ? Colors.purple : Colors.grey,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : Colors.grey,
                  ),
                ),
                const Spacer(),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'ACTIVE',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          
          // Era selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildEraSelector(selectedEra, onEraSelected),
          ),
          
          // Conversation view
          Expanded(
            child: selectedEra == null
                ? _buildEmptyConversation()
                : _buildConversationList(selectedEra, isSender),
          ),
        ],
      ),
    );
  }

  Widget _buildEraSelector(Era? selectedEra, Function(Era) onEraSelected) {
    final eras = Era.getAllEras();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELECT ERA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          ...eras.map((era) => _buildEraOption(era, selectedEra, onEraSelected)),
        ],
      ),
    );
  }

  Widget _buildEraOption(Era era, Era? selectedEra, Function(Era) onEraSelected) {
    final isSelected = selectedEra?.id == era.id;
    final color = _getEraColor(era.color);
    
    return GestureDetector(
      onTap: () => onEraSelected(era),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected 
              ? color.withOpacity(0.2)
              : Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _getEraIcon(era.icon),
              size: 16,
              color: isSelected ? color : Colors.grey,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                era.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.grey,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, size: 16, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyConversation() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            'Select an era to start',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationList(Era era, bool isSender) {
    final userMessages = _conversation.where((msg) {
      return isSender ? msg.fromSender : !msg.fromSender;
    }).toList();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _conversation.length,
      itemBuilder: (context, index) {
        final message = _conversation[index];
        final isMyMessage = isSender ? message.fromSender : !message.fromSender;
        
        return EraMessageDisplay(
          message: message,
          era: era,
          isSender: isSender,
          isMyMessage: isMyMessage,
        );
      },
    );
  }

  Widget _buildMessageComposer() {
    final activeEra = _activeUser == 'sender' ? senderEra : receiverEra;
    final color = _getEraColor(activeEra!.color);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          top: BorderSide(color: Colors.purple.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          // Switch user button
          IconButton(
            icon: Icon(
              _activeUser == 'sender' ? Icons.person : Icons.person_outline,
              color: color,
            ),
            onPressed: _switchUser,
            tooltip: 'Switch to ${_activeUser == 'sender' ? 'Receiver' : 'Sender'}',
          ),
          const SizedBox(width: 12),
          
          // Active user indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _activeUser.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  activeEra.name,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          
          // Message input
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLength: activeEra.charLimit,
              decoration: InputDecoration(
                hintText: 'Type message as ${_activeUser}...',
                filled: true,
                fillColor: Colors.black.withOpacity(0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                counterText: '',
                suffixText: '${_messageController.text.length}/${activeEra.charLimit}',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          
          // Send button
          ElevatedButton.icon(
            onPressed: _isSending ? null : _sendMessage,
            icon: _isSending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.send),
            label: Text(_isSending ? 'Sending...' : 'Send'),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getEraColor(EraColor color) {
    switch (color) {
      case EraColor.amber: return Colors.amber;
      case EraColor.green: return Colors.green;
      case EraColor.blue: return Colors.blue;
      case EraColor.purple: return Colors.purple;
      case EraColor.pink: return Colors.pink;
    }
  }

  IconData _getEraIcon(EraIcon icon) {
    switch (icon) {
      case EraIcon.telegraph: return Icons.flash_on;
      case EraIcon.telephone: return Icons.phone;
      case EraIcon.computer: return Icons.computer;
      case EraIcon.mobile: return Icons.message;
      case EraIcon.smartphone: return Icons.smartphone;
    }
  }
}

class CrossEraMessage {
  final String originalText;
  final Era senderEra;
  final Era receiverEra;
  final String senderFormatted;
  final String receiverFormatted;
  final DateTime timestamp;
  final int transmissionTime;
  final bool fromSender;

  CrossEraMessage({
    required this.originalText,
    required this.senderEra,
    required this.receiverEra,
    required this.senderFormatted,
    required this.receiverFormatted,
    required this.timestamp,
    required this.transmissionTime,
    required this.fromSender,
  });
}