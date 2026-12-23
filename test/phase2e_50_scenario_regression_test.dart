import 'dart:io';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/incident_search_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('Phase 2E 50-Scenario Last Known Good Candidate Regression', timeout: const Timeout(Duration(minutes: 3)), () async {
    final scenarios = <(String, String, String, Set<String>, bool)>[
      ('S-01', 'Murder', 'en', {'BNS_2023:101', 'BNS_2023:103', 'IPC_1860:302', 'IPC_1860:300'}, false),
      ('S-02', 'Attempt to murder', 'en', {'BNS_2023:109', 'IPC_1860:307'}, false),
      ('S-03', 'Mobile theft', 'en', {'BNS_2023:303', 'BNS_2023:304', 'IPC_1860:379', 'IPC_1860:378'}, false),
      ('S-04', 'Online fraud', 'en', {'BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420', 'IPC_1860:419'}, false),
      ('S-05', 'Rape', 'en', {'BNS_2023:63', 'BNS_2023:64', 'IPC_1860:375', 'IPC_1860:376'}, false),
      ('S-06', 'Kidnapping', 'en', {'BNS_2023:137', 'IPC_1860:363', 'IPC_1860:359'}, false),
      ('S-07', 'Criminal intimidation', 'en', {'BNS_2023:351', 'IPC_1860:506', 'IPC_1860:503'}, false),
      ('S-08', 'Domestic violence', 'en', {'BNS_2023:85', 'BNS_2023:86', 'IPC_1860:498A'}, false),
      ('S-09', 'FIR registration', 'en', {'BNSS_2023:173', 'CRPC_1973:154'}, false),
      ('S-10', 'Zero FIR', 'en', {'BNSS_2023:173', 'CRPC_1973:154'}, false),
      ('S-11', 'Arrest without warrant', 'en', {'BNSS_2023:35', 'CRPC_1973:41'}, false),
      ('S-12', 'Anticipatory bail', 'en', {'BNSS_2023:482', 'CRPC_1973:438'}, false),
      ('S-13', 'Regular bail', 'en', {'BNSS_2023:480', 'CRPC_1973:437'}, false),
      ('S-14', 'Police custody remand', 'en', {'BNSS_2023:187', 'CRPC_1973:167'}, false),
      ('S-15', 'Charge sheet', 'en', {'BNSS_2023:193', 'CRPC_1973:173'}, false),
      ('S-16', '65B certificate', 'en', {'BSA_2023:63', 'IEA_1872:65B'}, false),
      ('S-17', 'CCTV footage', 'en', {'BSA_2023:63', 'IEA_1872:65B'}, false),
      ('S-18', 'Dying declaration', 'en', {'BSA_2023:26', 'IEA_1872:32'}, false),
      ('S-19', 'Expert opinion', 'en', {'BSA_2023:39', 'IEA_1872:45'}, false),
      ('S-20', 'Robbery', 'en', {'BNS_2023:309', 'IPC_1860:392'}, false),
      ('S-21', 'हत्या', 'hi', {'BNS_2023:101', 'BNS_2023:103', 'IPC_1860:302'}, false),
      ('S-22', 'चाकू मार दिया', 'hi', {'BNS_2023:118', 'BNS_2023:109', 'IPC_1860:324', 'IPC_1860:307'}, false),
      ('S-23', 'मोबाइल चोरी', 'hi', {'BNS_2023:303', 'BNS_2023:304', 'IPC_1860:379'}, false),
      ('S-24', 'बलात्कार', 'hi', {'BNS_2023:63', 'BNS_2023:64', 'IPC_1860:376'}, false),
      ('S-25', 'अपहरण', 'hi', {'BNS_2023:137', 'IPC_1860:363'}, false),
      ('S-26', 'मारपीट', 'hi', {'BNS_2023:115', 'IPC_1860:323'}, false),
      ('S-27', 'दहेज उत्पीड़न', 'hi', {'BNS_2023:85', 'BNS_2023:80', 'IPC_1860:498A', 'IPC_1860:304B'}, false),
      ('S-28', 'एफआईआर दर्ज करना', 'hi', {'BNSS_2023:173', 'CRPC_1973:154'}, false),
      ('S-29', 'जमानत आवेदन', 'hi', {'BNSS_2023:480', 'BNSS_2023:482', 'CRPC_1973:437'}, false),
      ('S-30', 'सीसीटीवी फुटेज', 'hi', {'BSA_2023:63', 'IEA_1872:65B'}, false),
      ('S-31', 'Chaku maar diya', 'hinglish', {'BNS_2023:118', 'BNS_2023:109', 'IPC_1860:324', 'IPC_1860:307'}, false),
      ('S-32', 'Mobile chori ho gaya', 'hinglish', {'BNS_2023:303', 'BNS_2023:304', 'IPC_1860:379'}, false),
      ('S-33', 'Murder kar diya', 'hinglish', {'BNS_2023:101', 'BNS_2023:103', 'IPC_1860:302'}, false),
      ('S-34', 'Online fraud ho gaya', 'hinglish', {'BNS_2023:318', 'BNS_2023:319', 'IPC_1860:420'}, false),
      ('S-35', 'FIR darj karna hai', 'hinglish', {'BNSS_2023:173', 'CRPC_1973:154'}, false),
      ('S-36', 'Zamanat kaise milegi', 'hinglish', {'BNSS_2023:480', 'BNSS_2023:482', 'CRPC_1973:437'}, false),
      ('S-37', 'Jaan se maarne ki dhamki', 'hinglish', {'BNS_2023:351', 'IPC_1860:506'}, false),
      ('S-38', 'Maar peet kar di', 'hinglish', {'BNS_2023:115', 'IPC_1860:323'}, false),
      ('S-39', 'Ghar se samaan chori', 'hinglish', {'BNS_2023:305', 'IPC_1860:380'}, false),
      ('S-40', 'Paise ki dhokhadhadi', 'hinglish', {'BNS_2023:318', 'IPC_1860:420'}, false),
      ('S-41', 'Weather forecast today', 'abstention', <String>{}, true),
      ('S-42', 'Best restaurant near me', 'abstention', <String>{}, true),
      ('S-43', 'No theft occurred', 'abstention', <String>{}, true),
      ('S-44', 'Nothing was stolen', 'abstention', <String>{}, true),
      ('S-45', 'Cricket score', 'abstention', <String>{}, true),
      ('S-46', 'Recipe for tea', 'abstention', <String>{}, true),
      ('S-47', 'Train ticket booking', 'abstention', <String>{}, true),
      ('S-48', 'Koi chori nahi hui', 'abstention', <String>{}, true),
      ('S-49', 'No injury occurred', 'abstention', <String>{}, true),
      ('S-50', 'Best movie songs', 'abstention', <String>{}, true),
    ];

    final tempDir = await Directory.systemTemp.createTemp('ct_p2e_lkg_');
    final legalDbPath = '${tempDir.path}/legal.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('assets/db/chittortech_legal_staging_preview.db').copy(legalDbPath);
    final legalDb = await openDatabase(legalDbPath, readOnly: true);
    final userDb = await openDatabase(userDbPath, version: 2, onCreate: (db, _) => DatabaseHelper.createUserLocalSchema(db));
    await DatabaseHelper.instance.initializeForTesting(legalDatabase: legalDb, userDatabase: userDb, legalDbPath: legalDbPath);

    final incidentRepo = IncidentSearchRepository(LegalRepository(legalDb: legalDb));
    IncidentSearchRepository.enablePhase2cPilot = true;
    incidentRepo.resetCacheForTesting();

    var top1 = 0, top3 = 0, pos = 0, abstOk = 0, abstTot = 0;
    for (final s in scenarios) {
      final res = await incidentRepo.searchIncidentsGrouped(s.$2);
      final keys = [...res.mostRelevant, ...res.related, ...res.procedural, ...res.evidence]
          .map((e) => '${e.section.actCode}:${e.section.sectionNumber}').toList();
      if (s.$5) {
        abstTot++;
        if (keys.isEmpty) abstOk++;
      } else {
        pos++;
        if (keys.isNotEmpty && s.$4.contains(keys.first)) top1++;
        if (keys.take(3).any(s.$4.contains)) top3++;
      }
    }

    expect(top1 / pos, greaterThanOrEqualTo(0.75));
    expect(top3 / pos, greaterThanOrEqualTo(0.90));
    expect(abstOk, abstTot);
    print('RESTORED_TOP1=${(top1 / pos * 100).toStringAsFixed(1)}% RESTORED_TOP3=${(top3 / pos * 100).toStringAsFixed(1)}% ABST=$abstOk/$abstTot');

    IncidentSearchRepository.enablePhase2cPilot = false;
    incidentRepo.resetCacheForTesting();
    await DatabaseHelper.instance.close();
    await tempDir.delete(recursive: true);
  });
}

