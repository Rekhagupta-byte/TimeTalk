import 'dart:async';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Simulated audio playback
  Future<void> playSoundEffect(String soundId) async {
    print('🔊 Playing sound: $soundId');
    // In a real implementation, this would use audioplayers package
    // For web, we'd use HTML5 audio
    await Future.delayed(const Duration(milliseconds: 100));
  }

  void playMorseBeep(String morseChar) {
    // Simulate morse code beeping
    if (morseChar == '.') {
      playSoundEffect('short_beep');
    } else if (morseChar == '-') {
      playSoundEffect('long_beep');
    }
  }

  Future<void> playRotaryDial(String number) async {
    // Simulate rotary phone dialing
    for (var digit in number.split('')) {
      await Future.delayed(Duration(milliseconds: int.tryParse(digit) ?? 0 * 100));
      await playSoundEffect('rotary_click');
    }
  }

  Future<void> playModemDialUp() async {
    // Classic modem connection sounds
    await playSoundEffect('modem_dial_tone');
    await Future.delayed(const Duration(seconds: 1));
    await playSoundEffect('modem_handshake');
  }

  void playSMSSent() {
    playSoundEffect('sms_whoosh');
  }

  void playNotification() {
    playSoundEffect('modern_ping');
  }

  void playTypingSound() {
    playSoundEffect('keyboard_click');
  }
}