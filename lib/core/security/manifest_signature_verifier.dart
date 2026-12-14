import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Pinned RSA public key (modulus N and public exponent E) for verifying
/// signed legal dataset update manifests. Never store private keys in the app.
class PinnedRsaPublicKey {
  const PinnedRsaPublicKey({
    required this.modulusHex,
    required this.exponentHex,
    this.isConfigured = true,
  });

  /// Hex-encoded big-endian RSA modulus (e.g., 2048-bit / 512 hex chars).
  final String modulusHex;

  /// Hex-encoded RSA public exponent (typically '010001' for 65537).
  final String exponentHex;

  /// False when using an unprovisioned placeholder key (rejects all signatures).
  final bool isConfigured;
}

/// Pure-Dart RSASSA-PKCS1-v1_5 (SHA-256) signature verifier for OTA dataset manifests.
class ManifestSignatureVerifier {
  ManifestSignatureVerifier({PinnedRsaPublicKey? publicKey})
      : _publicKey = publicKey ?? unprovisionedPlaceholderKey;

  /// Default unprovisioned key until ChittorTech's offline signing public key is pinned.
  /// Rejects all signatures so unsigned or forged manifests can never auto-apply.
  static const PinnedRsaPublicKey unprovisionedPlaceholderKey = PinnedRsaPublicKey(
    modulusHex: '',
    exponentHex: '010001',
    isConfigured: false,
  );

  final PinnedRsaPublicKey _publicKey;

  bool get isKeyConfigured =>
      _publicKey.isConfigured &&
      _publicKey.modulusHex.isNotEmpty &&
      _publicKey.exponentHex.isNotEmpty;

  /// Canonical payload string signed by the offline release pipeline.
  static String canonicalPayload({
    required String versionCode,
    required String minAppVersion,
    required String sha256Checksum,
    required int byteSize,
  }) {
    return '$versionCode|$minAppVersion|${sha256Checksum.toLowerCase()}|$byteSize';
  }

  /// Verifies a Base64-encoded RSASSA-PKCS1-v1_5 SHA-256 signature.
  bool verifyManifestSignature({
    required String versionCode,
    required String minAppVersion,
    required String sha256Checksum,
    required int byteSize,
    required String? signatureBase64,
  }) {
    if (!isKeyConfigured || signatureBase64 == null || signatureBase64.trim().isEmpty) {
      return false;
    }

    try {
      final n = BigInt.parse(_publicKey.modulusHex, radix: 16);
      final e = BigInt.parse(_publicKey.exponentHex, radix: 16);
      final k = (n.bitLength + 7) ~/ 8;
      if (k < 128) return false; // Enforce >= 1024-bit (2048-bit recommended)

      final sigBytes = base64Decode(signatureBase64.trim());
      if (sigBytes.length != k) return false;

      final s = _bytesToBigInt(sigBytes);
      if (s <= BigInt.zero || s >= n) return false;

      final m = s.modPow(e, n);
      final emActual = _bigIntToBytes(m, k);

      final payload = canonicalPayload(
        versionCode: versionCode,
        minAppVersion: minAppVersion,
        sha256Checksum: sha256Checksum,
        byteSize: byteSize,
      );
      final digest = sha256.convert(utf8.encode(payload)).bytes;
      final emExpected = _buildPkcs1v15Sha256Em(digest, k);
      if (emExpected == null) return false;

      return _constantTimeEquals(emActual, emExpected);
    } catch (_) {
      return false;
    }
  }

  static const List<int> _sha256DigestInfoPrefix = [
    0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
    0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, 0x05,
    0x00, 0x04, 0x20,
  ];

  static Uint8List? _buildPkcs1v15Sha256Em(List<int> digest, int k) {
    final tLen = _sha256DigestInfoPrefix.length + digest.length;
    if (k < tLen + 11) return null;
    final psLen = k - tLen - 3;
    final em = Uint8List(k);
    em[0] = 0x00;
    em[1] = 0x01;
    for (var i = 0; i < psLen; i++) {
      em[2 + i] = 0xFF;
    }
    em[2 + psLen] = 0x00;
    em.setRange(3 + psLen, 3 + psLen + _sha256DigestInfoPrefix.length, _sha256DigestInfoPrefix);
    em.setRange(3 + psLen + _sha256DigestInfoPrefix.length, k, digest);
    return em;
  }

  static BigInt _bytesToBigInt(Uint8List bytes) {
    var result = BigInt.zero;
    for (final b in bytes) {
      result = (result << 8) | BigInt.from(b);
    }
    return result;
  }

  static Uint8List _bigIntToBytes(BigInt value, int length) {
    final out = Uint8List(length);
    var v = value;
    for (var i = length - 1; i >= 0; i--) {
      out[i] = (v & BigInt.from(0xFF)).toInt();
      v = v >> 8;
    }
    return out;
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

