import 'package:flutter/material.dart';
import '../services/encryption_service.dart';
import '../models/era_model.dart';

class EncryptionPanel extends StatelessWidget {
  final EncryptionService encryptionService;
  final Era era;

  const EncryptionPanel({
    Key? key,
    required this.encryptionService,
    required this.era,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final steps = encryptionService.getEncryptionSteps();

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: steps.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: steps.length,
                    itemBuilder: (context, index) => _buildStep(steps[index], index),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.amber.withOpacity(0.3))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.lock, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Encryption Layer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  _getEncryptionName(era.encryption),
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(EncryptionStep step, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.amber,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text('${index + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(step.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(step.description, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
          if (step.output.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                step.output,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.amber),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.security, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 16),
          Text('Send a message to see encryption', style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }

  String _getEncryptionName(EncryptionType type) {
    switch (type) {
      case EncryptionType.caesar: return 'Caesar Cipher';
      case EncryptionType.pgp: return 'PGP (RSA + AES)';
      case EncryptionType.a5: return 'A5/1 Stream Cipher';
      case EncryptionType.signalProtocol: return 'Signal Protocol (Double Ratchet)';
      case EncryptionType.none: return 'No Encryption';
    }
  }
}