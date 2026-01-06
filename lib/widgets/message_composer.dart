import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/era_model.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';
import '../services/network_service.dart';
import '../services/encryption_service.dart';
import '../widgets/message_transformer.dart';

class MessageComposer extends StatefulWidget {
  final Era era;
  final MessageService messageService;
  final NetworkService networkService;
  final EncryptionService encryptionService;

  const MessageComposer({
    Key? key,
    required this.era,
    required this.messageService,
    required this.networkService,
    required this.encryptionService,
  }) : super(key: key);

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;
  String _status = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
      _status = 'Encoding message...';
    });

    try {
      final originalText = _controller.text;
      
      // Encode
      await Future.delayed(const Duration(milliseconds: 300));
      setState(() => _status = 'Encrypting...');
      final encodedText = widget.messageService.encodeMessage(
        originalText,
        widget.era,
      );

      // Encrypt
      await Future.delayed(const Duration(milliseconds: 400));
      setState(() => _status = 'Transmitting through network...');
      final encryptedText = widget.encryptionService.encrypt(
        encodedText,
        widget.era.encryption,
      );

      // Simulate network transmission
      final steps = await widget.networkService.simulateTransmission(
        encryptedText,
        widget.era,
      );

      final message = Message(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        originalText: originalText,
        encodedText: encodedText,
        encryptedText: encryptedText,
        era: widget.era,
        timestamp: DateTime.now(),
        transmissionTime: steps.fold(0, (sum, step) => sum + step.latency),
        steps: steps,
        status: MessageStatus.delivered,
        cost: widget.messageService.calculateCost(originalText, widget.era),
        reliability: widget.era.reliability,
      );

      widget.messageService.addMessage(message);

      setState(() => _status = 'Delivered!');
      await Future.delayed(const Duration(seconds: 1));

      _controller.clear();
      setState(() {
        _status = '';
        _isSending = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Failed to send';
        _isSending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purple.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getColor(widget.era.color),
                      _getColor(widget.era.color).withOpacity(0.6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getIcon(widget.era.icon),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.era.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.era.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
              _buildInfoChip(
                'Limit: ${widget.era.charLimit}',
                Icons.text_fields,
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                'Cost: ${widget.era.cost}¢',
                Icons.attach_money,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Compose Message',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_controller.text.length}/${widget.era.charLimit}',
                          style: TextStyle(
                            fontSize: 12,
                            color: _controller.text.length > widget.era.charLimit
                                ? Colors.red
                                : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      maxLength: widget.era.charLimit,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Type your message here...',
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        counterText: '',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isSending ? null : _sendMessage,
                    icon: _isSending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                    label: Text(_isSending ? 'Sending...' : 'Send'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getColor(widget.era.color),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_status.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _status,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Live Preview - Shows how message looks in selected era
          MessageTransformerWidget(
            originalMessage: _controller.text,
            era: widget.era,
            messageService: widget.messageService,
          ),
          
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.era.features
                .map((feature) => Chip(
                      label: Text(
                        feature,
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: Colors.black.withOpacity(0.4),
                      side: BorderSide(
                        color: _getColor(widget.era.color).withOpacity(0.5),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[400]),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Color _getColor(EraColor color) {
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

  IconData _getIcon(EraIcon icon) {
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