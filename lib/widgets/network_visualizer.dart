import 'package:flutter/material.dart';
import '../services/network_service.dart';
import '../models/era_model.dart';

class NetworkVisualizer extends StatefulWidget {
  final NetworkService networkService;
  final AnimationController animationController;

  const NetworkVisualizer({
    Key? key,
    required this.networkService,
    required this.animationController,
  }) : super(key: key);

  @override
  State<NetworkVisualizer> createState() => _NetworkVisualizerState();
}

class _NetworkVisualizerState extends State<NetworkVisualizer> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.cyan.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: widget.networkService.currentEra == null
                ? _buildEmptyState()
                : _buildNetworkGraph(),
          ),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.cyan.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.cyan, Colors.blue],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.hub, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Network Topology',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (widget.networkService.currentEra != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.networkService.currentEra!.protocol.name.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNetworkGraph() {
    return StreamBuilder<NetworkEvent>(
      stream: widget.networkService.events,
      builder: (context, snapshot) {
        return CustomPaint(
          painter: NetworkPainter(
            nodes: widget.networkService.currentEra!.networkTopology,
            packets: widget.networkService.activePackets,
            animationValue: widget.animationController.value,
          ),
          child: Container(),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.network_check,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'No network selected',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.cyan.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(Colors.green, 'Sender'),
          _buildLegendItem(Colors.orange, 'Relay/Router'),
          _buildLegendItem(Colors.blue, 'Receiver'),
          _buildLegendItem(Colors.cyan, 'Packet'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[300],
          ),
        ),
      ],
    );
  }
}

class NetworkPainter extends CustomPainter {
  final List<NetworkNode> nodes;
  final List<NetworkPacket> packets;
  final double animationValue;

  NetworkPainter({
    required this.nodes,
    required this.packets,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw connections between nodes
    _drawConnections(canvas, size);
    
    // Draw nodes
    _drawNodes(canvas, size);
    
    // Draw packets
    _drawPackets(canvas, size);
  }

  void _drawConnections(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyan.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < nodes.length - 1; i++) {
      final start = _getNodePosition(nodes[i], size);
      final end = _getNodePosition(nodes[i + 1], size);

      // Draw dashed line
      _drawDashedLine(canvas, start, end, paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    
    final path = Path()
      ..moveTo(start.dx, start.dy);
    
    final distance = (end - start).distance;
    final dx = (end.dx - start.dx) / distance;
    final dy = (end.dy - start.dy) / distance;
    
    double currentDistance = 0;
    bool draw = true;
    
    while (currentDistance < distance) {
      final step = draw ? dashWidth : dashSpace;
      currentDistance += step;
      
      if (currentDistance > distance) {
        currentDistance = distance;
      }
      
      final x = start.dx + dx * currentDistance;
      final y = start.dy + dy * currentDistance;
      
      if (draw) {
        path.lineTo(x, y);
      } else {
        path.moveTo(x, y);
      }
      
      draw = !draw;
    }
    
    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, Size size) {
    for (var node in nodes) {
      final position = _getNodePosition(node, size);
      final color = _getNodeColor(node);
      
      // Outer glow
      if (node.isActive) {
        final glowPaint = Paint()
          ..color = color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
        canvas.drawCircle(position, 25, glowPaint);
      }
      
      // Node circle
      final nodePaint = Paint()
        ..color = node.isActive ? color : color.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(position, 15, nodePaint);
      
      // Node border
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(position, 15, borderPaint);
      
      // Node label
      final textPainter = TextPainter(
        text: TextSpan(
          text: node.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          position.dx - textPainter.width / 2,
          position.dy + 25,
        ),
      );
    }
  }

  void _drawPackets(Canvas canvas, Size size) {
    for (var packet in packets) {
      final progress = packet.getProgress();
      final start = _getNodePosition(packet.from, size);
      final end = _getNodePosition(packet.to, size);
      
      final currentPos = Offset(
        start.dx + (end.dx - start.dx) * progress,
        start.dy + (end.dy - start.dy) * progress,
      );
      
      // Packet with trail
      final trailLength = 5;
      for (int i = 0; i < trailLength; i++) {
        final trailProgress = progress - (i * 0.05);
        if (trailProgress < 0) continue;
        
        final trailPos = Offset(
          start.dx + (end.dx - start.dx) * trailProgress,
          start.dy + (end.dy - start.dy) * trailProgress,
        );
        
        final opacity = 1.0 - (i / trailLength);
        final radius = 6.0 - (i * 0.8); // Gradually decrease from 6.0 to 2.8
        final packetPaint = Paint()
          ..color = Colors.cyan.withOpacity(opacity)
          ..style = PaintingStyle.fill;
        
        canvas.drawCircle(trailPos, radius, packetPaint);
      }
      
      // Main packet glow
      final glowPaint = Paint()
        ..color = Colors.cyan.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(currentPos, 8, glowPaint);
    }
  }

  Offset _getNodePosition(NetworkNode node, Size size) {
    final padding = 60.0;
    return Offset(
      padding + (size.width - padding * 2) * node.x,
      padding + (size.height - padding * 2) * node.y,
    );
  }

  Color _getNodeColor(NetworkNode node) {
    switch (node.type) {
      case NodeType.sender:
        return Colors.green;
      case NodeType.receiver:
        return Colors.blue;
      case NodeType.relay:
      case NodeType.router:
      case NodeType.server:
        return Colors.orange;
    }
  }

  @override
  bool shouldRepaint(NetworkPainter oldDelegate) {
    return true; // Always repaint for animations
  }
}