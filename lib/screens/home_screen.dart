import 'package:flutter/material.dart';
import '../models/era_model.dart';
import '../widgets/era_selector.dart';
import '../widgets/message_composer.dart';
import '../widgets/network_visualizer.dart';
import '../widgets/encryption_panel.dart';
import '../widgets/history_panel.dart';
import '../widgets/stats_dashboard.dart';
import '../services/message_service.dart';
import '../services/network_service.dart';
import '../services/encryption_service.dart';
import 'cross_era_screen.dart';
import 'challenge_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Era? selectedEra;
  final MessageService messageService = MessageService();
  final NetworkService networkService = NetworkService();
  final EncryptionService encryptionService = EncryptionService();
  
  late AnimationController _networkAnimationController;
  bool showNetworkView = false;
  bool showEncryptionView = false;
  bool showHistoryView = true;

  @override
  void initState() {
    super.initState();
    _networkAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _networkAnimationController.dispose();
    super.dispose();
  }

  void _onEraSelected(Era era) {
    setState(() {
      selectedEra = era;
      networkService.setEra(era);
      encryptionService.setEra(era);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0F0F1E),
              const Color(0xFF1A0E2E),
              const Color(0xFF0F0F1E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  children: [
                    // Left Panel - Era Selection & Controls
                    Container(
                      width: 280,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          EraSelector(
                            selectedEra: selectedEra,
                            onEraSelected: _onEraSelected,
                          ),
                          const SizedBox(height: 20),
                          _buildViewToggles(),
                          const SizedBox(height: 20),
                          if (selectedEra != null)
                            Expanded(
                              child: StatsDashboard(
                                messageService: messageService,
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    // Main Content Area
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        child: selectedEra == null
                            ? _buildWelcomeScreen()
                            : SingleChildScrollView(
                                child: Column(
                                  children: [
                                    // Message Composer
                                    MessageComposer(
                                      era: selectedEra!,
                                      messageService: messageService,
                                      networkService: networkService,
                                      encryptionService: encryptionService,
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Dynamic Views with fixed height
                                    SizedBox(
                                      height: 600, // Fixed height for visualization panels
                                      child: Row(
                                        children: [
                                          if (showNetworkView)
                                            Expanded(
                                              flex: 2,
                                              child: NetworkVisualizer(
                                                networkService: networkService,
                                                animationController: _networkAnimationController,
                                              ),
                                            ),
                                          if (showNetworkView && showEncryptionView)
                                            const SizedBox(width: 16),
                                          if (showEncryptionView)
                                            Expanded(
                                              child: EncryptionPanel(
                                                encryptionService: encryptionService,
                                                era: selectedEra!,
                                              ),
                                            ),
                                          if (!showNetworkView && !showEncryptionView && showHistoryView)
                                            Expanded(
                                              child: HistoryPanel(
                                                messageService: messageService,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
            width: 1,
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
            child: const Icon(Icons.history, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Communication Evolution Simulator',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Advanced Protocol & Network Simulation',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildHeaderButton(
            icon: Icons.swap_horiz,
            label: 'Cross-Era Chat',
            color: Colors.pink,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CrossEraCommunicationScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildHeaderButton(
            icon: Icons.emoji_events,
            label: 'Challenge Mode',
            color: Colors.amber,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChallengeScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildHeaderButton(
            icon: Icons.info_outline,
            label: 'Historical Context',
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggles() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.purple.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'View Options',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          _buildToggle(
            'Network Topology',
            showNetworkView,
            Icons.hub,
            (value) => setState(() => showNetworkView = value),
          ),
          _buildToggle(
            'Encryption Layer',
            showEncryptionView,
            Icons.lock,
            (value) => setState(() => showEncryptionView = value),
          ),
          _buildToggle(
            'Message History',
            showHistoryView,
            Icons.history,
            (value) => setState(() => showHistoryView = value),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(
    String label,
    bool value,
    IconData icon,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[300],
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.purple.withOpacity(0.3),
                    Colors.pink.withOpacity(0.3),
                  ],
                ),
              ),
              child: const Icon(
                Icons.send,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Select a Communication Era',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Experience how technology transformed human connection',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildFeatureCard(
                  'Real Network Protocols',
                  Icons.router,
                  'Simulate actual routing, latency, and packet switching',
                ),
                _buildFeatureCard(
                  'Encryption Evolution',
                  Icons.security,
                  'From Caesar cipher to modern end-to-end encryption',
                ),
                _buildFeatureCard(
                  'Historical Accuracy',
                  Icons.history_edu,
                  'Authentic Morse code, rotary dialing, and more',
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, String description) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purple.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.purple, Colors.pink],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[400],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}