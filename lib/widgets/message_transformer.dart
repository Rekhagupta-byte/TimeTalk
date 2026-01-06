import 'package:flutter/material.dart';
import '../models/era_model.dart';
import '../services/message_service.dart';

class MessageTransformerWidget extends StatelessWidget {
  final String originalMessage;
  final Era era;
  final MessageService messageService;

  const MessageTransformerWidget({
    Key? key,
    required this.originalMessage,
    required this.era,
    required this.messageService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (originalMessage.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Center(
          child: Text(
            'Type a message to see how it looks in ${era.name}',
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
        ),
      );
    }

    final encodedMessage = messageService.encodeMessage(originalMessage, era);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getEraColor(era.color).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getEraIcon(era.icon),
                color: _getEraColor(era.color),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Preview in ${era.name}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: _getEraColor(era.color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildEraSpecificDisplay(encodedMessage),
        ],
      ),
    );
  }

  Widget _buildEraSpecificDisplay(String encoded) {
    switch (era.id) {
      case 'telegraph':
        return _buildTelegraphDisplay(encoded);
      case 'telephone':
        return _buildTelephoneDisplay(encoded);
      case 'arpanet':
        return _buildArpanetDisplay(encoded);
      case 'sms':
        return _buildSMSDisplay(encoded);
      case 'instant':
        return _buildModernDisplay(encoded);
      default:
        return Text(encoded);
    }
  }

  Widget _buildTelegraphDisplay(String morse) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• • • — — — • • •   (START TRANSMISSION)',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Colors.amber.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            morse,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: Colors.amber,
              height: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '• • • — — — • • •   (END TRANSMISSION)',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Colors.amber.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '⚡ Transmitted via relay stations • 3000ms delay • 25¢/word',
              style: const TextStyle(fontSize: 10, color: Colors.amber),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelephoneDisplay(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔊 *ring ring* *ring ring*',
            style: TextStyle(
              fontSize: 11,
              color: Colors.green.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Operator: "Please hold, connecting your call..."',
            style: TextStyle(
              fontSize: 11,
              color: Colors.green.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '"${originalMessage.toUpperCase()}"',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '*click* Call ended',
            style: TextStyle(
              fontSize: 11,
              color: Colors.green.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '📞 Manual switchboard • Circuit switching • 2000ms setup',
              style: TextStyle(fontSize: 10, color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArpanetDisplay(String email) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            email,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Colors.greenAccent,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '💻 Packet switching • TCP/IP • Command-line interface',
              style: TextStyle(fontSize: 10, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSMSDisplay(String sms) {
    final displayText = originalMessage.length > 160 
        ? '${originalMessage.substring(0, 160)}...' 
        : originalMessage;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            displayText,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${displayText.length}/160 characters',
                style: TextStyle(
                  fontSize: 11,
                  color: displayText.length > 160 ? Colors.red : Colors.purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (displayText.length <= 160)
                const Icon(Icons.check_circle, size: 14, color: Colors.green)
              else
                const Icon(Icons.error, size: 14, color: Colors.red),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '📱 GSM cellular • 160 char limit • 10¢ per message',
              style: TextStyle(fontSize: 10, color: Colors.purple),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernDisplay(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.pink.withOpacity(0.2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            originalMessage,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                DateTime.now().toString().substring(11, 16),
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[400],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.done_all, size: 12, color: Colors.blue[300]),
              const SizedBox(width: 4),
              Icon(Icons.lock, size: 10, color: Colors.grey[500]),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '⚡ Instant delivery • End-to-end encrypted • FREE',
              style: TextStyle(fontSize: 10, color: Colors.pink),
            ),
          ),
        ],
      ),
    );
  }

  Color _getEraColor(EraColor color) {
    switch (color) {
      case EraColor.amber:
        return Colors.amber;
      case EraColor.green:
        return Colors.green;
      case EraColor.blue:
        return Colors.blue;
      case EraColor.purple:
        return Colors.purple;
      case EraColor.pink:
        return Colors.pink;
    }
  }

  IconData _getEraIcon(EraIcon icon) {
    switch (icon) {
      case EraIcon.telegraph:
        return Icons.flash_on;
      case EraIcon.telephone:
        return Icons.phone;
      case EraIcon.computer:
        return Icons.computer;
      case EraIcon.mobile:
        return Icons.message;
      case EraIcon.smartphone:
        return Icons.smartphone;
    }
  }
}