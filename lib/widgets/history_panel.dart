import 'package:flutter/material.dart';
import '../services/message_service.dart';
import '../models/message_model.dart';
import '../models/era_model.dart';

class HistoryPanel extends StatelessWidget {
  final MessageService messageService;

  const HistoryPanel({Key? key, required this.messageService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildMessageList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.green.withOpacity(0.3))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.green, Colors.teal]),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.history, size: 20),
          ),
          const SizedBox(width: 12),
          const Text('Message History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return StreamBuilder<Message>(
      stream: messageService.messageStream,
      builder: (context, snapshot) {
        final messages = messageService.messageHistory;
        
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, size: 64, color: Colors.grey[600]),
                const SizedBox(height: 16),
                Text('No messages yet', style: TextStyle(color: Colors.grey[400])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) => _buildMessageCard(messages[index]),
        );
      },
    );
  }

  Widget _buildMessageCard(Message message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message.era.name,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ),
              const Spacer(),
              Text(
                '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Show original message
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Original:',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(message.originalText, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          // Show encoded/formatted message
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getEraColor(message.era).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _getEraColor(message.era).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'As ${message.era.name}:',
                  style: TextStyle(
                    fontSize: 10,
                    color: _getEraColor(message.era),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.encodedText,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: message.era.id == 'telegraph' || message.era.id == 'arpanet' 
                        ? 'monospace' 
                        : null,
                    color: Colors.white,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStat(Icons.timer, '${message.transmissionTime}ms'),
              const SizedBox(width: 16),
              _buildStat(Icons.attach_money, '${message.cost}¢'),
              const SizedBox(width: 16),
              _buildStat(Icons.check_circle, '${(message.reliability * 100).toInt()}%'),
            ],
          ),
        ],
      ),
    );
  }

  Color _getEraColor(Era era) {
    switch (era.color) {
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

  Widget _buildStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
      ],
    );
  }
}