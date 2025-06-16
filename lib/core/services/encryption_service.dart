import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:basic_utils/basic_utils.dart';
import 'package:pointycastle/export.dart';

import '../constants/app_preferences.dart';
import '../utilities/globals.dart';

class EncryptionService {
  final _storage = getIt.get<FlutterSecureStorage>();

  /// Retrieves or generates an RSA-2048 key pair, storing it in secure storage.
  Future<AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey>>
  getOrGenerateRSAKeyPair() async {
    final publicPem = await _storage.read(
      key: EncryptedPreferences.rsaPublicKey,
    );
    final privatePem = await _storage.read(
      key: EncryptedPreferences.rsaPrivateKey,
    );

    if (publicPem != null && privatePem != null) {
      final publicKey = CryptoUtils.rsaPublicKeyFromPem(publicPem);
      final privateKey = CryptoUtils.rsaPrivateKeyFromPem(privatePem);
      return AsymmetricKeyPair(publicKey, privateKey);
    }

    // generate new 2048-bit RSA key pair
    final pair = CryptoUtils.generateRSAKeyPair(keySize: 2048);
    final pubPem = CryptoUtils.encodeRSAPublicKeyToPem(
      pair.publicKey as RSAPublicKey,
    );
    final privPem = CryptoUtils.encodeRSAPrivateKeyToPem(
      pair.privateKey as RSAPrivateKey,
    );

    await _storage.write(key: EncryptedPreferences.rsaPublicKey, value: pubPem);
    await _storage.write(
      key: EncryptedPreferences.rsaPrivateKey,
      value: privPem,
    );

    return AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey>(
      pair.publicKey as RSAPublicKey,
      pair.privateKey as RSAPrivateKey,
    );
  }

  /// Decrypts an AES key using the RSA private key.
  Future<String> decryptAESKey(
    String encryptedAESKey,
    RSAPrivateKey privateKey,
  ) async {
    // Use PKCS#1 v1.5 padding
    final cipher = PKCS1Encoding(RSAEngine())
      ..init(false, PrivateKeyParameter<RSAPrivateKey>(privateKey));

    // Strip off the padding, leaving only your AES key bytes
    final decryptedBytes = cipher.process(base64Decode(encryptedAESKey));

    // Now this should be valid UTF‑8
    return utf8.decode(decryptedBytes);
  }

  /// Stores the decrypted AES key in secure storage.
  Future<void> storeAESKey(String aesKey) async {
    await _storage.write(key: EncryptedPreferences.aesKey, value: aesKey);
  }

  /// Retrieves the AES key from secure storage.
  Future<String?> getAESKey() async {
    return await _storage.read(key: EncryptedPreferences.aesKey);
  }

  /// Encrypts plain text using AES-256-CBC with a random IV prepended.
  Future<String> encryptData(String plainText, String aesKey) async {
    // 1) Derive a 32‑byte key:
    final keyBytes = Uint8List.fromList(
      utf8.encode(aesKey.padRight(32, '0')).sublist(0, 32),
    );

    // 2) Generate a 16‑byte random IV:
    final iv = _generateRandomIV();

    // 3) Encrypt with AES‑CBC / PKCS7:
    final cipher = PaddedBlockCipherImpl(
      PKCS7Padding(),
      CBCBlockCipher(AESEngine()),
    );
    cipher.init(
      true,
      PaddedBlockCipherParameters(
        // This IV is used *internally* for the CBC chaining,
        // but not output as part of the cipherText.
        ParametersWithIV<KeyParameter>(KeyParameter(keyBytes), iv),
        null,
      ),
    );
    final cipherText = cipher.process(
      Uint8List.fromList(utf8.encode(plainText)),
    );

    // 4) Concatenate IV + cipherText *bytes*, then Base64‑encode:
    final combined =
        Uint8List(16 + cipherText.length)
          ..setAll(0, iv)
          ..setAll(iv.length, cipherText);
    final payload = base64Encode(combined);
    return payload;
  }

  /// Decrypts AES-encrypted data, extracting the IV from the first 16 bytes.
  Future<String> decryptData(String encryptedData, String aesKey) async {
    // 1) Same key derivation
    final keyBytes = Uint8List.fromList(
      utf8.encode(aesKey.padRight(32, '0')).sublist(0, 32),
    );

    // 2) Decode and split IV + cipherText
    final combined = base64Decode(encryptedData);
    final iv = combined.sublist(0, 16);
    final cipherText = combined.sublist(16);

    // 3) Same padded CBC cipher, but init for decryption
    final cipher = PaddedBlockCipherImpl(
      PKCS7Padding(),
      CBCBlockCipher(AESEngine()),
    );
    cipher.init(
      false,
      PaddedBlockCipherParameters(
        ParametersWithIV<KeyParameter>(KeyParameter(keyBytes), iv),
        null,
      ),
    );

    // 4) Process & return UTF‑8 plaintext
    final decryptedBytes = cipher.process(cipherText);
    return utf8.decode(decryptedBytes);
  }

  /// Generates a random 16-byte IV using a secure random.
  Uint8List _generateRandomIV() {
    final secure = FortunaRandom()..seed(KeyParameter(_seed()));
    return secure.nextBytes(16);
  }

  Uint8List _seed() {
    final rnd = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => rnd.nextInt(256)));
  }
}
