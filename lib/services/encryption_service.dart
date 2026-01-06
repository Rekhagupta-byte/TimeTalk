import 'dart:math' as math;
import '../models/era_model.dart';

class EncryptionService {
  Era? currentEra;
  String? currentKey;
  List<EncryptionStep> encryptionSteps = [];

  void setEra(Era era) {
    currentEra = era;
    currentKey = _generateKey(era.encryption);
  }

  String encrypt(String plaintext, EncryptionType type) {
    encryptionSteps.clear();
    
    switch (type) {
      case EncryptionType.caesar:
        return _caesarCipher(plaintext, 3);
      case EncryptionType.pgp:
        return _simulatePGP(plaintext);
      case EncryptionType.a5:
        return _simulateA5(plaintext);
      case EncryptionType.signalProtocol:
        return _simulateSignalProtocol(plaintext);
      case EncryptionType.none:
        return plaintext;
    }
  }

  String decrypt(String ciphertext, EncryptionType type) {
    switch (type) {
      case EncryptionType.caesar:
        return _caesarCipher(ciphertext, -3);
      case EncryptionType.pgp:
        return _simulatePGPDecrypt(ciphertext);
      case EncryptionType.a5:
        return _simulateA5Decrypt(ciphertext);
      case EncryptionType.signalProtocol:
        return _simulateSignalDecrypt(ciphertext);
      case EncryptionType.none:
        return ciphertext;
    }
  }

  String _caesarCipher(String text, int shift) {
    encryptionSteps.add(EncryptionStep(
      name: 'Caesar Cipher',
      description: 'Shifting each letter by $shift positions',
      input: text,
      output: '',
    ));

    final result = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (char.toUpperCase() != char.toLowerCase()) {
        final isUpper = char == char.toUpperCase();
        final base = isUpper ? 65 : 97;
        final shifted = ((char.codeUnitAt(0) - base + shift) % 26 + 26) % 26;
        result.write(String.fromCharCode(base + shifted));
      } else {
        result.write(char);
      }
    }

    final output = result.toString();
    encryptionSteps.last.output = output;
    return output;
  }

  String _simulatePGP(String plaintext) {
    // Simulate PGP encryption with multiple steps
    encryptionSteps.add(EncryptionStep(
      name: 'Session Key Generation',
      description: 'Generate random symmetric key',
      input: '',
      output: 'AES-256: ${_generateRandomHex(32)}',
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'Data Compression',
      description: 'ZIP compression before encryption',
      input: plaintext,
      output: '[COMPRESSED] ${plaintext.length} → ${(plaintext.length * 0.7).round()} bytes',
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'Symmetric Encryption',
      description: 'Encrypt data with session key (AES-256)',
      input: plaintext,
      output: _toBase64Like(plaintext),
    ));

    final publicKeyEnc = _generateRandomHex(256);
    encryptionSteps.add(EncryptionStep(
      name: 'Public Key Encryption',
      description: 'Encrypt session key with recipient public key (RSA-2048)',
      input: 'Session key',
      output: publicKeyEnc,
    ));

    return 'PGP:${_toBase64Like(plaintext)}:$publicKeyEnc';
  }

  String _simulatePGPDecrypt(String ciphertext) {
    if (ciphertext.startsWith('PGP:')) {
      final parts = ciphertext.split(':');
      return _fromBase64Like(parts[1]);
    }
    return ciphertext;
  }

  String _simulateA5(String plaintext) {
    // Simulate A5/1 stream cipher
    encryptionSteps.add(EncryptionStep(
      name: 'LFSR Initialization',
      description: 'Initialize 3 Linear Feedback Shift Registers',
      input: '',
      output: 'R1[19]: ${_generateRandomBinary(19)}\nR2[22]: ${_generateRandomBinary(22)}\nR3[23]: ${_generateRandomBinary(23)}',
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'Keystream Generation',
      description: 'Generate keystream from LFSR output',
      input: '',
      output: _generateRandomBinary(plaintext.length * 8),
    ));

    final encrypted = _toHex(plaintext);
    encryptionSteps.add(EncryptionStep(
      name: 'XOR Operation',
      description: 'XOR plaintext with keystream',
      input: plaintext,
      output: encrypted,
    ));

    return 'A5:$encrypted';
  }

  String _simulateA5Decrypt(String ciphertext) {
    if (ciphertext.startsWith('A5:')) {
      return _fromHex(ciphertext.substring(3));
    }
    return ciphertext;
  }

  String _simulateSignalProtocol(String plaintext) {
    // Simulate Signal Protocol (Double Ratchet)
    encryptionSteps.add(EncryptionStep(
      name: 'X3DH Key Agreement',
      description: 'Extended Triple Diffie-Hellman key exchange',
      input: '',
      output: 'Identity Key: ${_generateRandomHex(32)}\nSigned PreKey: ${_generateRandomHex(32)}\nOne-time PreKey: ${_generateRandomHex(32)}',
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'Double Ratchet',
      description: 'Initialize sending and receiving chains',
      input: '',
      output: 'Root Key: ${_generateRandomHex(32)}\nChain Key: ${_generateRandomHex(32)}',
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'Message Key Derivation',
      description: 'Derive message key from chain key (HKDF)',
      input: 'Chain Key',
      output: _generateRandomHex(32),
    ));

    final encrypted = _toBase64Like(plaintext);
    encryptionSteps.add(EncryptionStep(
      name: 'AES-256-CBC Encryption',
      description: 'Encrypt message with derived key',
      input: plaintext,
      output: encrypted,
    ));

    encryptionSteps.add(EncryptionStep(
      name: 'HMAC-SHA256',
      description: 'Add authentication tag',
      input: encrypted,
      output: '${encrypted.substring(0, 20)}...${_generateRandomHex(32)}',
    ));

    return 'SIGNAL:$encrypted:${_generateRandomHex(32)}';
  }

  String _simulateSignalDecrypt(String ciphertext) {
    if (ciphertext.startsWith('SIGNAL:')) {
      final parts = ciphertext.split(':');
      return _fromBase64Like(parts[1]);
    }
    return ciphertext;
  }

  String _generateKey(EncryptionType type) {
    switch (type) {
      case EncryptionType.caesar:
        return 'Shift: 3';
      case EncryptionType.pgp:
        return 'RSA-2048 Public Key';
      case EncryptionType.a5:
        return 'Session Key: 64-bit';
      case EncryptionType.signalProtocol:
        return 'X3DH + Double Ratchet';
      case EncryptionType.none:
        return 'No encryption';
    }
  }

  String _toBase64Like(String text) {
    final bytes = text.codeUnits;
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join('').toUpperCase();
  }

  String _fromBase64Like(String hex) {
    final result = StringBuffer();
    for (int i = 0; i < hex.length; i += 2) {
      if (i + 1 < hex.length) {
        result.write(String.fromCharCode(int.parse(hex.substring(i, i + 2), radix: 16)));
      }
    }
    return result.toString();
  }

  String _toHex(String text) {
    return text.codeUnits.map((c) => c.toRadixString(16).padLeft(2, '0')).join('');
  }

  String _fromHex(String hex) {
    final result = StringBuffer();
    for (int i = 0; i < hex.length; i += 2) {
      if (i + 1 < hex.length) {
        result.write(String.fromCharCode(int.parse(hex.substring(i, i + 2), radix: 16)));
      }
    }
    return result.toString();
  }

  String _generateRandomHex(int length) {
    final random = math.Random();
    return List.generate(length, (_) => random.nextInt(16).toRadixString(16)).join('').toUpperCase();
  }

  String _generateRandomBinary(int length) {
    final random = math.Random();
    return List.generate(length, (_) => random.nextInt(2)).join('');
  }

  List<EncryptionStep> getEncryptionSteps() {
    return encryptionSteps;
  }
}

class EncryptionStep {
  final String name;
  final String description;
  final String input;
  String output;

  EncryptionStep({
    required this.name,
    required this.description,
    required this.input,
    required this.output,
  });
}