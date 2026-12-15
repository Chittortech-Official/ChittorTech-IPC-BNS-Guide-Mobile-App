import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:chittortech_police_legal_assistant/core/security/manifest_signature_verifier.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/bookmark_models.dart';
import 'package:chittortech_police_legal_assistant/data/models/legal_section.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/data/remote/supabase_sync_service.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/bookmark_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/situation_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late String legalDbPath;
  late Database legalDb;
  late Database userDb;
  late LegalRepository legalRepo;
  late BookmarkRepository bookmarkRepo;
  late SituationRepository situationRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_test_');
    legalDbPath = '${tempDir.path}/legal_ref.db';
    final userDbPath = '${tempDir.path}/user_local.db';

    // Copy bundled SQLite DB into temp directory
    final bundled = File('assets/db/chittortech_legal.db');
    expect(await bundled.exists(), isTrue, reason: 'Bundled SQLite DB must exist');
    await bundled.copy(legalDbPath);

    legalDb = await openDatabase(legalDbPath, readOnly: true);
    userDb = await openDatabase(
      userDbPath,
      version: 1,
      onCreate: (db, _) => DatabaseHelper.createUserLocalSchema(db),
    );

    await DatabaseHelper.instance.initializeForTesting(
      legalDatabase: legalDb,
      userDatabase: userDb,
      legalDbPath: legalDbPath,
    );

    legalRepo = LegalRepository(legalDb: legalDb);
    bookmarkRepo = BookmarkRepository(userDb: userDb);
    situationRepo = SituationRepository(legalDb: legalDb);
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('IPC to BNS and reverse BNS to IPC lookup works offline', () async {
    final ipc302Results = await legalRepo.searchSections('IPC 302');
    expect(ipc302Results.any((s) => s.id == 'IPC_1860_302'), isTrue);

    final corrs = await legalRepo.getCorrespondencesForSection('IPC_1860_302');
    expect(corrs.any((c) => c.targetSectionId == 'BNS_2023_103_1'), isTrue);
    expect(corrs.first.mappingType, MappingType.oneToMany);

    // Reverse lookup from BNS 103(1) -> IPC 302
    final reverseCorrs = await legalRepo.getCorrespondencesForSection('BNS_2023_103_1');
    expect(reverseCorrs.any((c) => c.sourceSectionId == 'IPC_1860_302'), isTrue);
  });

  test('Supports partial, one-to-many, and new standalone provisions', () async {
    final theftCorrs = await legalRepo.getCorrespondencesForSection('IPC_1860_379');
    expect(theftCorrs.first.mappingType, MappingType.partial);

    final snatchingCorrs = await legalRepo.getCorrespondencesForSection('BNS_2023_304');
    expect(snatchingCorrs.first.mappingType, MappingType.newProvision);
    expect(snatchingCorrs.first.sourceSectionId, isNull);
  });

  test('Unverified comparisons and sections are never falsely marked verified', () async {
    final sec = await legalRepo.getSectionById('IPC_1860_302');
    expect(sec, isNotNull);
    expect(sec!.verificationStatus, isNot(VerificationStatus.verified));

    final corrs = await legalRepo.getCorrespondencesForSection('IPC_1860_302');
    expect(corrs, isNotEmpty);
    expect(corrs.first.reviewStatus, isNot(VerificationStatus.verified));
  });

  test('English keyword and section-number search both return matching provisions', () async {
    final en = await legalRepo.searchSections('Theft');
    expect(en.any((s) => s.id == 'BNS_2023_303_2' || s.id == 'BNS_2023_303'), isTrue);

    final byNum = await legalRepo.searchSections('IPC 302');
    expect(byNum.any((s) => s.id == 'IPC_1860_302'), isTrue);
  });

  test('Situation Finder returns curated deterministic references', () async {
    final situations = await situationRepo.searchSituations('Theft');
    expect(situations.isNotEmpty, isTrue);

    final detail = await situationRepo.getSituationDetail(situations.first.id);
    expect(detail, isNotNull);
    expect(detail!.references.any((r) => r.sectionId == 'BNS_2023_303_2'), isTrue);
  });

  test('Bookmarks, folders, notes, and pins are preserved across atomic DB updates & rollbacks', () async {
    final folder = await bookmarkRepo.createFolder('Beat Duty');
    final now = DateTime.now().toIso8601String();
    await bookmarkRepo.saveBookmark(
      BookmarkItem(
        sectionId: 'BNS_2023_303_2',
        folderId: folder.id,
        personalNote: 'Check snatching vs theft elements',
        isPinned: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 1. Failed update (bad checksum) rolls back cleanly
    final badBytes = Uint8List.fromList([1, 2, 3, 4]);
    final failed = await DatabaseHelper.instance.applyAtomicLegalUpdate(
      newDbBytes: badBytes,
      expectedSha256: '0000000000000000000000000000000000000000000000000000000000000000',
    );
    expect(failed, isFalse);

    // 2. Valid atomic update succeeds
    final validBytes = await File(legalDbPath).readAsBytes();
    final validHash = sha256.convert(validBytes).toString();
    final updated = await DatabaseHelper.instance.applyAtomicLegalUpdate(
      newDbBytes: validBytes,
      expectedSha256: validHash,
    );
    expect(updated, isTrue);

    // 3. Verify user's private bookmarks, folders, and notes are untouched
    final savedBookmarks = await bookmarkRepo.getBookmarks();
    expect(savedBookmarks.length, 1);
    expect(savedBookmarks.first.personalNote, 'Check snatching vs theft elements');
    expect(savedBookmarks.first.isPinned, isTrue);
    expect(savedBookmarks.first.folderId, folder.id);
  });

  test('Supabase outage or unconfigured state never crashes or blocks', () async {
    final mockClient = MockClient((_) async => throw const SocketException('No internet'));
    final sync = SupabaseSyncService(client: mockClient);
    final res = await sync.checkForUpdates(currentVersion: '2026.12.1-prelim');
    expect(
      res.status,
      anyOf(UpdateCheckStatus.notConfigured, UpdateCheckStatus.offline),
    );
  });

  test('OTA update blocks unsigned/forged manifests and applies valid RSA-2048 signed bundle',
      () async {
    // Test-only RSA-2048 keypair (never embedded in production app).
    const testN =
        '9b4b7d74c662463076a491ecb075c065f3ab240324f5e7134a3a7398260ef4de9d3279bdeb6f4669deeddff45005dca5129bdd8bb9bc26aca3ec9bcea4e04a64189728a7f9a21e96b10a740ff901b06d961b0a1d180353a58afbd313f71828e5e5c52cc2316443ececda8c686d3c73fb21e20e39c67f2d86a370f2d9bde9bf9e17d4ecf3efe839a7350cca6773874568acea11d5e69d5447e67c1ceae2231eaf5a0583fb224f5274f4e7d0ab9deab2860c07f99e8e2e83b6fa6594a4a169ead260170f73e50ba3f03259164cc9350a9a27a31560cb7660e56ec0580110add283d79dd0fe4d243114e4119a607efcf6171cffe87cd5b3e39d49dd7d1a157f62d5';
    const testE = '010001';
    const testD =
        '39704286de999abc72258c93aef0dea8d6e785fa63c15026a25ddc437a502de1e8e2b284bc7ffbdb4cc94efc5e5cccaf81a284df1963ae2a4cb74729b771fe11e7c681132012069e55fd37d070995f58291cf730aba10f5f3b78c929a94b16557216ebe727bd9e2213b90215ddd16e5484c3c7df36bbf36ac9290da9dbc4894aaca696208bc197bcdb65ec80e7dbee83b617c2a71548fba71ba4366ef38184165911e7e9da15d5bdcf5ba3983e11fbe0f6484595d92513f77826896e3f7530bbe62b943f1bd380cd9dd93a73f610bb2f8751dd73619fc461d5ba05ee107ca25356eb8cb6c0968bc094656a30c1fad2a35c2b5a99fe62dec60522de57c321ba41';

    String signPayload(String payload) {
      final digest = sha256.convert(utf8.encode(payload)).bytes;
      const prefix = [
        0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
        0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, 0x05,
        0x00, 0x04, 0x20,
      ];
      const k = 256;
      const psLen = k - 19 - 32 - 3;
      final em = Uint8List(k);
      em[0] = 0x00;
      em[1] = 0x01;
      for (var i = 0; i < psLen; i++) {
        em[2 + i] = 0xFF;
      }
      em[2 + psLen] = 0x00;
      em.setRange(3 + psLen, 3 + psLen + 19, prefix);
      em.setRange(3 + psLen + 19, k, digest);

      var m = BigInt.zero;
      for (final b in em) {
        m = (m << 8) | BigInt.from(b);
      }
      final s = m.modPow(BigInt.parse(testD, radix: 16), BigInt.parse(testN, radix: 16));
      final sig = Uint8List(k);
      var v = s;
      for (var i = k - 1; i >= 0; i--) {
        sig[i] = (v & BigInt.from(0xFF)).toInt();
        v = v >> 8;
      }
      return base64Encode(sig);
    }

    final validBytes = await File(legalDbPath).readAsBytes();
    final validHash = sha256.convert(validBytes).toString();
    final mockClient = MockClient((req) async => http.Response.bytes(validBytes, 200));

    // 1. Default unprovisioned key blocks even non-empty signatures
    final defaultSync = SupabaseSyncService(client: mockClient);
    final blockedDefault = await defaultSync.downloadAndApplyUpdate(
      DatasetManifest(
        versionCode: '2026.12.2',
        minAppVersion: '1.0.0',
        sha256Checksum: validHash,
        byteSize: validBytes.length,
        sqliteBundleUrl: 'https://example.invalid/legal.db',
        signature: 'Zm9yZ2Vk',
      ),
    );
    expect(blockedDefault, UpdateApplyStatus.unsignedBlocked);

    // 2. Pinned public key blocks forged signature
    final verifier = ManifestSignatureVerifier(
      publicKey: const PinnedRsaPublicKey(modulusHex: testN, exponentHex: testE),
    );
    final verifiedSync = SupabaseSyncService(
      client: mockClient,
      signatureVerifier: verifier,
    );
    final blockedForged = await verifiedSync.downloadAndApplyUpdate(
      DatasetManifest(
        versionCode: '2026.12.2',
        minAppVersion: '1.0.0',
        sha256Checksum: validHash,
        byteSize: validBytes.length,
        sqliteBundleUrl: 'https://example.invalid/legal.db',
        signature: base64Encode(Uint8List(256)),
      ),
    );
    expect(blockedForged, UpdateApplyStatus.unsignedBlocked);

    // 3. Valid RSA-2048 signature + valid SHA-256 + valid SQLite applies atomically
    final payload = ManifestSignatureVerifier.canonicalPayload(
      versionCode: '2026.12.2',
      minAppVersion: '1.0.0',
      sha256Checksum: validHash,
      byteSize: validBytes.length,
    );
    final applied = await verifiedSync.downloadAndApplyUpdate(
      DatasetManifest(
        versionCode: '2026.12.2',
        minAppVersion: '1.0.0',
        sha256Checksum: validHash,
        byteSize: validBytes.length,
        sqliteBundleUrl: 'https://example.invalid/legal.db',
        signature: signPayload(payload),
      ),
    );
    expect(applied, UpdateApplyStatus.applied);
  });
}

