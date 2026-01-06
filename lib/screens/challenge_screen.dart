import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/era_model.dart';
import '../services/message_service.dart';
import '../services/encryption_service.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({Key? key}) : super(key: key);

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  ChallengeType? selectedChallenge;
  bool isPlaying = false;
  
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
                child: selectedChallenge == null
                    ? _buildChallengeSelector()
                    : _buildChallengeGame(),
              ),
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
            Colors.amber.withOpacity(0.2),
            Colors.orange.withOpacity(0.1),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: Colors.amber.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.amber, Colors.orange],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.emoji_events, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Challenge Mode',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                selectedChallenge == null 
                    ? 'Select a challenge to begin'
                    : _getChallengeName(selectedChallenge!),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const Spacer(),
          if (selectedChallenge != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                selectedChallenge = null;
                isPlaying = false;
              }),
              tooltip: 'Exit challenge',
            ),
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back to main',
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeSelector() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildChallengeCard(
              type: ChallengeType.speed,
              icon: Icons.speed,
              title: 'Speed Challenge',
              description: 'Send 10 messages as fast as possible',
              difficulty: 'Medium',
              reward: '⭐ 100 points',
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            _buildChallengeCard(
              type: ChallengeType.cost,
              icon: Icons.savings,
              title: 'Cost Optimization',
              description: 'Find the cheapest way to send your message',
              difficulty: 'Easy',
              reward: '⭐ 50 points',
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            _buildChallengeCard(
              type: ChallengeType.decode,
              icon: Icons.lock_open,
              title: 'Decode Challenge',
              description: 'Decrypt an intercepted message',
              difficulty: 'Hard',
              reward: '⭐ 200 points',
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeCard({
    required ChallengeType type,
    required IconData icon,
    required String title,
    required String description,
    required String difficulty,
    required String reward,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () => setState(() => selectedChallenge = type),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildBadge('Difficulty', difficulty, Colors.orange),
                const SizedBox(width: 12),
                _buildBadge('Reward', reward, Colors.amber),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'START',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[400],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeGame() {
    switch (selectedChallenge!) {
      case ChallengeType.speed:
        return SpeedChallenge(
          onComplete: (score) => _showResults('Speed Challenge', score),
        );
      case ChallengeType.cost:
        return CostChallenge(
          onComplete: (score) => _showResults('Cost Optimization', score),
        );
      case ChallengeType.decode:
        return DecodeChallenge(
          onComplete: (score) => _showResults('Decode Challenge', score),
        );
    }
  }

  void _showResults(String challengeName, int score) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0E2E),
        title: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            const SizedBox(width: 12),
            Text(
              'Challenge Complete!',
              style: TextStyle(color: Colors.amber),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              challengeName,
              style: const TextStyle(fontSize: 20, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              'Score: $score',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _getRankMessage(score),
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => selectedChallenge = null);
            },
            child: const Text('Back to Challenges'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                isPlaying = false;
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  String _getChallengeName(ChallengeType type) {
    switch (type) {
      case ChallengeType.speed:
        return 'Speed Challenge';
      case ChallengeType.cost:
        return 'Cost Optimization';
      case ChallengeType.decode:
        return 'Decode Challenge';
    }
  }

  String _getRankMessage(int score) {
    if (score >= 180) return '🏆 Master! Incredible!';
    if (score >= 150) return '⭐ Excellent work!';
    if (score >= 100) return '👍 Good job!';
    return '💪 Keep practicing!';
  }
}

// ============ SPEED CHALLENGE ============
class SpeedChallenge extends StatefulWidget {
  final Function(int) onComplete;

  const SpeedChallenge({Key? key, required this.onComplete}) : super(key: key);

  @override
  State<SpeedChallenge> createState() => _SpeedChallengeState();
}

class _SpeedChallengeState extends State<SpeedChallenge> {
  final TextEditingController _controller = TextEditingController();
  final MessageService _messageService = MessageService();
  
  int messagesSent = 0;
  int targetMessages = 10;
  int timeLimit = 60;
  int timeRemaining = 60;
  bool isActive = false;
  Timer? _timer;
  Era? selectedEra;
  List<String> sentMessages = [];

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startChallenge() {
    setState(() {
      isActive = true;
      messagesSent = 0;
      timeRemaining = timeLimit;
      sentMessages.clear();
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        timeRemaining--;
        if (timeRemaining <= 0) {
          _endChallenge();
        }
      });
    });
  }

  void _sendMessage() {
    if (_controller.text.isEmpty || selectedEra == null) return;
    
    setState(() {
      messagesSent++;
      sentMessages.add(_controller.text);
      _controller.clear();
      
      if (messagesSent >= targetMessages) {
        _endChallenge();
      }
    });
  }

  void _endChallenge() {
    _timer?.cancel();
    setState(() => isActive = false);
    
    // Calculate score based on speed
    final timeTaken = timeLimit - timeRemaining;
    final score = ((messagesSent / timeTaken) * 100).round();
    widget.onComplete(score);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStat('Messages', '$messagesSent/$targetMessages', Colors.blue),
              _buildStat('Time', '${timeRemaining}s', Colors.red),
              _buildStat(
                'Speed',
                messagesSent > 0
                    ? '${(messagesSent / (timeLimit - timeRemaining)).toStringAsFixed(1)}/s'
                    : '0.0/s',
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Era selector
          if (!isActive) ...[
            const Text(
              'Choose Your Era',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: Era.getAllEras().map((era) {
                final isSelected = selectedEra?.id == era.id;
                return GestureDetector(
                  onTap: () => setState(() => selectedEra = era),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.amber.withOpacity(0.3)
                          : Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.amber : Colors.grey,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      era.name,
                      style: TextStyle(
                        color: isSelected ? Colors.amber : Colors.white,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: selectedEra != null ? _startChallenge : null,
              icon: const Icon(Icons.play_arrow),
              label: const Text('START CHALLENGE'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 20,
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          
          // Message input (active)
          if (isActive) ...[
            TextField(
              controller: _controller,
              autofocus: true,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Type message and press Enter...',
                filled: true,
                fillColor: Colors.black.withOpacity(0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.amber),
                  onPressed: _sendMessage,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Sent messages
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  itemCount: sentMessages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              sentMessages[index],
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          const Icon(Icons.check, color: Colors.green),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[400]),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ============ COST CHALLENGE ============
class CostChallenge extends StatefulWidget {
  final Function(int) onComplete;

  const CostChallenge({Key? key, required this.onComplete}) : super(key: key);

  @override
  State<CostChallenge> createState() => _CostChallengeState();
}

class _CostChallengeState extends State<CostChallenge> {
  final TextEditingController _controller = TextEditingController();
  final MessageService _messageService = MessageService();
  
  String targetMessage = "HELLO WORLD FROM THE FUTURE";
  Era? selectedEra;
  int currentCost = 0;
  bool hasSubmitted = false;

  void _calculateCost() {
    if (selectedEra == null) return;
    setState(() {
      currentCost = _messageService.calculateCost(_controller.text, selectedEra!);
    });
  }

  void _submit() {
    if (selectedEra == null || _controller.text.isEmpty) return;
    
    setState(() => hasSubmitted = true);
    
    // Score based on cost efficiency (lower is better)
    // Best possible: ~20 (Modern era, free)
    // Worst: ~625 (Telegraph, 25 words * 25¢)
    final maxCost = 625;
    final score = ((1 - (currentCost / maxCost)) * 200).round();
    
    Future.delayed(const Duration(seconds: 2), () {
      widget.onComplete(score);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎯 Your Mission:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Send this message: "$targetMessage"',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Text(
                  'Find the cheapest era to minimize cost!',
                  style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Era costs comparison
          const Text(
            'Era Costs:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...Era.getAllEras().map((era) {
            final isSelected = selectedEra?.id == era.id;
            final estimatedCost = _messageService.calculateCost(targetMessage, era);
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedEra = era;
                  _calculateCost();
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.green.withOpacity(0.2)
                      : Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.green : Colors.grey.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        era.name,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      '$estimatedCost¢',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: estimatedCost == 0 ? Colors.green : Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          
          if (selectedEra != null) ...[
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.attach_money, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Total Cost: $currentCost¢',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getCostExplanation(selectedEra!),
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            if (!hasSubmitted)
              Center(
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check),
                  label: const Text('SUBMIT ANSWER'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 20,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            
            if (hasSubmitted)
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: Colors.green),
                    const SizedBox(height: 16),
                    const Text('Calculating your score...'),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _getCostExplanation(Era era) {
    switch (era.id) {
      case 'telegraph':
        return 'Charged per word (${era.cost}¢/word)';
      case 'telephone':
        return 'Charged per minute estimated (${era.cost}¢/min)';
      case 'sms':
        return 'Charged per message (${era.cost}¢/message)';
      case 'instant':
        return 'FREE! Modern messaging is cost-free';
      default:
        return 'Flat rate (${era.cost}¢)';
    }
  }
}

// ============ DECODE CHALLENGE ============
class DecodeChallenge extends StatefulWidget {
  final Function(int) onComplete;

  const DecodeChallenge({Key? key, required this.onComplete}) : super(key: key);

  @override
  State<DecodeChallenge> createState() => _DecodeChallengeState();
}

class _DecodeChallengeState extends State<DecodeChallenge> {
  final TextEditingController _controller = TextEditingController();
  final EncryptionService _encryptionService = EncryptionService();
  
  String? encryptedMessage;
  String? actualMessage;
  int timeLimit = 45;
  int timeRemaining = 45;
  bool isActive = false;
  Timer? _timer;
  EncryptionType? encryptionType;
  
  final List<String> possibleMessages = [
    'HELLO WORLD',
    'SECRET MESSAGE',
    'DECODE THIS',
    'COMMUNICATION EVOLUTION',
    'CHALLENGE ACCEPTED',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startChallenge() {
    final random = math.Random();
    actualMessage = possibleMessages[random.nextInt(possibleMessages.length)];
    
    // Random encryption type (but not Signal Protocol for simplicity)
    final types = [
      EncryptionType.caesar,
      EncryptionType.a5,
    ];
    encryptionType = types[random.nextInt(types.length)];
    
    encryptedMessage = _encryptionService.encrypt(actualMessage!, encryptionType!);
    
    setState(() {
      isActive = true;
      timeRemaining = timeLimit;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        timeRemaining--;
        if (timeRemaining <= 0) {
          _endChallenge(false);
        }
      });
    });
  }

  void _checkAnswer() {
    final userAnswer = _controller.text.toUpperCase().trim();
    final isCorrect = userAnswer == actualMessage;
    _endChallenge(isCorrect);
  }

  void _endChallenge(bool success) {
    _timer?.cancel();
    setState(() => isActive = false);
    
    // Score based on time and correctness
    final score = success 
        ? (timeRemaining * 4).clamp(0, 200) 
        : 0;
    
    widget.onComplete(score);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          if (!isActive) ...[
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.purple.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.lock, size: 80, color: Colors.purple),
                  const SizedBox(height: 24),
                  const Text(
                    'Decode Challenge',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Decrypt an intercepted message within 45 seconds!',
                    style: TextStyle(fontSize: 16, color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _startChallenge,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('START CHALLENGE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 20,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
          
          if (isActive) ...[
            // Timer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: timeRemaining < 10
                    ? Colors.red.withOpacity(0.2)
                    : Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: timeRemaining < 10 ? Colors.red : Colors.purple,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer,
                    size: 32,
                    color: timeRemaining < 10 ? Colors.red : Colors.purple,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$timeRemaining seconds',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: timeRemaining < 10 ? Colors.red : Colors.purple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Encrypted message
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock, color: Colors.purple),
                      const SizedBox(width: 12),
                      Text(
                        'Encrypted Message (${encryptionType?.name.toUpperCase()})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    encryptedMessage ?? '',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 16,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Answer input
            TextField(
              controller: _controller,
              autofocus: true,
              onSubmitted: (_) => _checkAnswer(),
              decoration: InputDecoration(
                labelText: 'Your Answer',
                hintText: 'Type the decoded message...',
                filled: true,
                fillColor: Colors.black.withOpacity(0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check, color: Colors.purple),
                  onPressed: _checkAnswer,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Hint
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getHint(encryptionType!),
                      style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getHint(EncryptionType type) {
    switch (type) {
      case EncryptionType.caesar:
        return 'Hint: Caesar cipher shifts each letter by 3 positions. A→D, B→E, etc.';
      case EncryptionType.a5:
        return 'Hint: Think about common words. The message is in plain English.';
      default:
        return 'Hint: Look for patterns in the encrypted text.';
    }
  }
}

enum ChallengeType {
  speed,
  cost,
  decode,
}