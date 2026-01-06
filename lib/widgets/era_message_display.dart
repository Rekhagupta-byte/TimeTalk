import 'package:flutter/material.dart';
import '../screens/cross_era_screen.dart';
import '../models/era_model.dart';

class EraMessageDisplay extends StatelessWidget {
  final CrossEraMessage message;
  final Era era;
  final bool isSender;
  final bool isMyMessage;

  const EraMessageDisplay({
    Key? key,
    required this.message,
    required this.era,
    required this.isSender,
    required this.isMyMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMyMessage 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        children: [
          if (!isMyMessage) ...[
            _buildAvatar(),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: _buildMessageBubble(),
          ),
          if (isMyMessage) ...[
            const SizedBox(width: 12),
            _buildAvatar(),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final color = _getEraColor(isMyMessage ? message.senderEra.color : message.receiverEra.color);
    final icon = _getEraIcon(isMyMessage ? message.senderEra.icon : message.receiverEra.icon);
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  Widget _buildMessageBubble() {
    final displayText = isSender 
        ? message.senderFormatted 
        : message.receiverFormatted;
    
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      child: _buildEraSpecificBubble(displayText),
    );
  }

  Widget _buildEraSpecificBubble(String text) {
    switch (era.id) {
      case 'telegraph':
        return _buildTelegraphBubble(text);
      case 'telephone':
        return _buildTelephoneBubble(text);
      case 'arpanet':
        return _buildArpanetBubble(text);
      case 'sms':
        return _buildSMSBubble(text);
      case 'instant':
        return _buildModernBubble(text);
      default:
        return _buildModernBubble(text);
    }
  }

  Widget _buildTelegraphBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        border: Border.all(color: Colors.amber.withOpacity(0.5), width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flash_on, size: 16, color: Colors.amber),
              const SizedBox(width: 8),
              const Text(
                'TELEGRAM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(message.timestamp),
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• • • — — — • • •   (START)',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: Colors.amber,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• • • — — — • • •   (END)',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                '${message.transmissionTime}ms transmission',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.attach_money, size: 12, color: Colors.grey),
              Text(
                '${_calculateCost(message.originalText.split(' ').length, 25)}¢',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTelephoneBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        border: Border.all(color: Colors.green.withOpacity(0.5), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.phone, size: 16, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                'TELEPHONE CALL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(message.timestamp),
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🔊 *ring ring* *ring ring*',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Operator: "Connecting..."',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(color: Colors.green),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(color: Colors.green),
                const SizedBox(height: 8),
                Text(
                  '*click* Call ended',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArpanetBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        border: Border.all(color: Colors.blue.withOpacity(0.5), width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.computer, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'ARPANET EMAIL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.greenAccent,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'routed via ${_getRouteHops()} IMPs',
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSMSBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        border: Border.all(color: Colors.purple.withOpacity(0.5), width: 2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.message, size: 14, color: Colors.purple),
              const SizedBox(width: 8),
              Text(
                _formatTime(message.timestamp),
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${text.length}/160',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.check_circle,
                size: 12,
                color: Colors.grey[600],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernBubble(String text) {
    final color = isMyMessage ? Colors.pink : Colors.grey[800];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: isMyMessage ? const Radius.circular(18) : const Radius.circular(4),
          bottomRight: isMyMessage ? const Radius.circular(4) : const Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(message.timestamp),
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[400],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.done_all,
                size: 12,
                color: Colors.blue[300],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.lock,
                size: 10,
                color: Colors.grey[500],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  int _calculateCost(int words, int costPerWord) {
    return words * costPerWord;
  }

  int _getRouteHops() {
    return 3 + (message.transmissionTime ~/ 500);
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