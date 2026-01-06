import 'package:flutter/material.dart';
import '../services/message_service.dart';

class StatsDashboard extends StatelessWidget {
  final MessageService messageService;

  const StatsDashboard({Key? key, required this.messageService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = messageService.stats;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Statistics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildStatRow('Messages Sent', '${stats.totalSent}', Icons.send, Colors.purple),
          _buildStatRow('Avg Latency', '${stats.averageLatency.toStringAsFixed(0)}ms', Icons.speed, Colors.blue),
          _buildStatRow('Total Cost', '\$${(stats.totalCost / 100).toStringAsFixed(2)}', Icons.attach_money, Colors.amber),
          _buildStatRow('Characters', '${stats.totalCharacters}', Icons.text_fields, Colors.pink),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}