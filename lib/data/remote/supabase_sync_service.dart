import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/security/manifest_signature_verifier.dart';
import '../local/database_helper.dart';

enum UpdateCheckStatus {
  upToDate,
  updateAvailable,
  offline,
  notConfigured,
  error,
}

enum UpdateApplyStatus {
  applied,
  unsignedBlocked,
  checksumMismatch,
  integrityFailed,
  downloadFailed,
}

class DatasetManifest {
  const DatasetManifest({
    required this.versionCode,
    required this.minAppVersion,
    required this.sha256Checksum,
    required this.byteSize,
    this.sqliteBundleUrl,
    this.signature,
  });

  final String versionCode;
  final String minAppVersion;
  final String sha256Checksum;
  final int byteSize;
  final String? sqliteBundleUrl;
  final String? signature;

  bool get hasCryptographicSignature => signature != null && signature!.trim().isNotEmpty;

  factory DatasetManifest.fromJson(Map<String, dynamic> json) {
    return DatasetManifest(
      versionCode: json['version_code'] as String,
      minAppVersion: json['min_app_version'] as String,
      sha256Checksum: json['sha256_checksum'] as String,
      byteSize: (json['byte_size'] as num).toInt(),
      sqliteBundleUrl: json['sqlite_bundle_url'] as String?,
      signature: json['signature'] as String?,
    );
  }
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    this.manifest,
    this.message,
  });

  final UpdateCheckStatus status;
  final DatasetManifest? manifest;
  final String? message;
}

/// Optional read-only Supabase client for checking and safely applying legal dataset updates.
/// Uses ONLY the public anon key with RLS read-only access.
/// Refuses unauthenticated/unsigned automatic bundle installation.
class SupabaseSyncService {
  SupabaseSyncService({
    http.Client? client,
    ManifestSignatureVerifier? signatureVerifier,
  })  : _client = client ?? http.Client(),
        _verifier = signatureVerifier ?? ManifestSignatureVerifier();

  final http.Client _client;
  final ManifestSignatureVerifier _verifier;

  bool get isConfigured =>
      AppConstants.supabaseUrl.isNotEmpty && AppConstants.supabaseAnonKey.isNotEmpty;

  Future<UpdateCheckResult> checkForUpdates({
    required String currentVersion,
  }) async {
    if (!isConfigured) {
      return const UpdateCheckResult(status: UpdateCheckStatus.notConfigured);
    }

    try {
      final uri = Uri.parse(
        '${AppConstants.supabaseUrl}/rest/v1/legal_update_manifests?is_latest=eq.true&select=*',
      );
      final response = await _client.get(
        uri,
        headers: {
          'apikey': AppConstants.supabaseAnonKey,
          'Authorization': 'Bearer ${AppConstants.supabaseAnonKey}',
          'Accept-Profile': AppConstants.supabaseSchema,
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.error,
          message: 'HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.isEmpty) {
        return const UpdateCheckResult(status: UpdateCheckStatus.upToDate);
      }

      final manifest = DatasetManifest.fromJson(decoded.first as Map<String, dynamic>);
      if (manifest.versionCode == currentVersion) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.upToDate,
          manifest: manifest,
        );
      }

      return UpdateCheckResult(
        status: UpdateCheckStatus.updateAvailable,
        manifest: manifest,
      );
    } on SocketException {
      return const UpdateCheckResult(status: UpdateCheckStatus.offline);
    } on HttpException {
      return const UpdateCheckResult(status: UpdateCheckStatus.offline);
    } catch (e) {
      return UpdateCheckResult(
        status: UpdateCheckStatus.error,
        message: e.toString(),
      );
    }
  }

  /// Downloads and atomically applies a dataset update only when cryptographically
  /// signed by the pinned trusted public key and SHA-256 verified.
  /// Never trusts an unsigned or forged manifest checksum.
  Future<UpdateApplyStatus> downloadAndApplyUpdate(DatasetManifest manifest) async {
    final signatureValid = _verifier.verifyManifestSignature(
      versionCode: manifest.versionCode,
      minAppVersion: manifest.minAppVersion,
      sha256Checksum: manifest.sha256Checksum,
      byteSize: manifest.byteSize,
      signatureBase64: manifest.signature,
    );
    if (!signatureValid) {
      return UpdateApplyStatus.unsignedBlocked;
    }
    final url = manifest.sqliteBundleUrl;
    if (url == null || url.isEmpty) {
      return UpdateApplyStatus.downloadFailed;
    }

    try {
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        return UpdateApplyStatus.downloadFailed;
      }
      final Uint8List bytes = response.bodyBytes;
      final ok = await DatabaseHelper.instance.applyAtomicLegalUpdate(
        newDbBytes: bytes,
        expectedSha256: manifest.sha256Checksum,
      );
      return ok ? UpdateApplyStatus.applied : UpdateApplyStatus.integrityFailed;
    } catch (_) {
      return UpdateApplyStatus.downloadFailed;
    }
  }
}
