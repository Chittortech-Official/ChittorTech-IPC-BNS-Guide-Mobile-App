import '../../core/l10n/app_strings.dart';

/// Officer entry sourced strictly from `site/app/acknowledgements/acknowledgements-client.jsx`.
class GratitudeOfficerEntry {
  const GratitudeOfficerEntry({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.roleEn,
    required this.roleHi,
    required this.taglineEn,
    required this.taglineHi,
    required this.parasEn,
    required this.parasHi,
  });

  final String id;
  final String nameEn;
  final String nameHi;
  final String roleEn;
  final String roleHi;
  final String taglineEn;
  final String taglineHi;
  final List<String> parasEn;
  final List<String> parasHi;

  String name(AppLanguage lang) => lang == AppLanguage.hi ? nameHi : nameEn;
  String role(AppLanguage lang) => lang == AppLanguage.hi ? roleHi : roleEn;
  String tagline(AppLanguage lang) =>
      lang == AppLanguage.hi ? taglineHi : taglineEn;
  List<String> paragraphs(AppLanguage lang) =>
      lang == AppLanguage.hi ? parasHi : parasEn;
}

const List<GratitudeOfficerEntry> gratitudeSeniorOfficers = [
  GratitudeOfficerEntry(
    id: 'dharmendra-singh-yadav',
    nameEn: 'Shri Dharmendra Singh Yadav, IPS',
    nameHi: 'श्री धर्मेन्द्र सिंह यादव, आईपीएस (IPS)',
    roleEn: 'Superintendent of Police, Chittorgarh',
    roleHi: 'पुलिस अधीक्षक, चित्तौड़गढ़',
    taglineEn: 'Strength in leadership. Vision in innovation.',
    taglineHi: 'नेतृत्व में दृढ़ता। नवाचार में दूरदर्शिता।',
    parasEn: [
      'ChittorTech expresses its deepest respect and sincere gratitude to Shri Dharmendra Singh Yadav, IPS, for his courageous leadership, decisive approach to policing, and commitment to public welfare.',
      'His uncompromising commitment to law and order, combined with his progressive approach towards technology-driven public services, reflects a remarkable balance of administrative strength and forward-looking leadership.',
      'Having had the privilege of working with him on previous technology initiatives, ChittorTech has experienced firsthand the encouragement and confidence he extends to young innovators working towards the betterment of Chittorgarh.',
      'His vision for a safer, more accessible, and digitally empowered district continues to inspire our efforts.',
      'For ChittorTech, working under his guidance has been both a privilege and a meaningful opportunity to contribute to our hometown.',
    ],
    parasHi: [
      'श्री धर्मेन्द्र सिंह यादव, आईपीएस के निर्भीक नेतृत्व, दृढ़ निर्णय क्षमता, अनुशासन एवं जनहित के प्रति उनकी अटूट प्रतिबद्धता के लिए चित्तौड़टेक हृदय से सम्मान एवं आभार व्यक्त करता है।',
      'कानून-व्यवस्था के प्रति उनकी दृढ़ता तथा तकनीकी नवाचारों के प्रति उनका दूरदर्शी दृष्टिकोण सशक्त और आधुनिक पुलिस नेतृत्व का प्रेरणादायी उदाहरण है।',
      'पूर्व में भी उनके साथ विभिन्न तकनीकी परियोजनाओं पर कार्य करने का अवसर चित्तौड़टेक के लिए अत्यंत गौरवपूर्ण रहा है। स्थानीय युवा नवप्रवर्तकों को उनके द्वारा दिया गया प्रोत्साहन एवं विश्वास हमें अपने गृह जिले के लिए निरंतर बेहतर कार्य करने की प्रेरणा देता है।',
      'एक सुरक्षित, सशक्त एवं डिजिटल रूप से सक्षम चित्तौड़गढ़ की दिशा में उनके प्रयास हमारे लिए विशेष प्रेरणास्रोत हैं।',
      'उनके मार्गदर्शन में कार्य करना हमारे लिए अपने गृह जिले की सेवा करने का अत्यंत गौरवपूर्ण अनुभव रहा है।',
    ],
  ),
  GratitudeOfficerEntry(
    id: 'gajendra-singh-jodha',
    nameEn: 'Shri Gajendra Singh Jodha, RPS',
    nameHi: 'श्री गजेन्द्र सिंह जोधा, आरपीएस (RPS)',
    roleEn: 'Additional Superintendent of Police, Chittorgarh',
    roleHi: 'अतिरिक्त पुलिस अधीक्षक, चित्तौड़गढ़',
    taglineEn: 'Humility in character. Excellence in service.',
    taglineHi: 'व्यक्तित्व में विनम्रता। सेवा में उत्कृष्टता।',
    parasEn: [
      'ChittorTech extends its heartfelt appreciation to Shri Gajendra Singh Jodha, RPS, whose humility, approachable personality, administrative experience, and thoughtful leadership leave a lasting impression.',
      'His ability to combine administrative responsibility with genuine sensitivity towards people reflects the true spirit of public service.',
      'In our interactions, his simplicity, constructive guidance, and willingness to encourage young talent have been particularly inspiring.',
      'Chittorgarh is fortunate to have an officer whose leadership brings together professional excellence, compassion, and a deep understanding of public needs.',
      'We remain sincerely grateful for his valuable guidance and encouragement towards meaningful technological innovation.',
    ],
    parasHi: [
      'श्री गजेन्द्र सिंह जोधा, आरपीएस के विनम्र व्यक्तित्व, सहज व्यवहार, प्रशासनिक दक्षता एवं संवेदनशील नेतृत्व के प्रति चित्तौड़टेक हार्दिक सम्मान और आभार व्यक्त करता है।',
      'प्रशासनिक दायित्वों के साथ मानवीय संवेदनशीलता का उनका सुंदर समन्वय लोकसेवा की वास्तविक भावना को प्रतिबिंबित करता है।',
      'उनकी सरलता, सकारात्मक मार्गदर्शन एवं युवा प्रतिभाओं को प्रोत्साहित करने की भावना हमारे लिए विशेष रूप से प्रेरणादायी रही है।',
      'चित्तौड़गढ़ जैसे ऐतिहासिक एवं महत्वपूर्ण जिले को जिस संवेदनशील, अनुभवी और जनहितैषी नेतृत्व की आवश्यकता है, उसकी सुंदर झलक उनके व्यक्तित्व एवं कार्यशैली में दिखाई देती है।',
      'सार्थक तकनीकी नवाचारों की दिशा में उनके सहयोग, विश्वास एवं मार्गदर्शन के लिए हम हृदय से कृतज्ञ हैं।',
    ],
  ),
  GratitudeOfficerEntry(
    id: 'kartikeya-verma',
    nameEn: 'Shri Kartikeya Verma, IPS',
    nameHi: 'श्री कार्तिकेय वर्मा, आईपीएस (IPS)',
    roleEn: 'IPS Probationer',
    roleHi: 'प्रशिक्षु आईपीएस अधिकारी',
    taglineEn: 'Fresh perspectives. Meaningful innovation.',
    taglineHi: 'नवीन दृष्टिकोण। सार्थक नवाचार।',
    parasEn: [
      'ChittorTech expresses its special gratitude to Shri Kartikeya Verma, IPS, for his contemporary outlook, innovative thinking, and ability to connect meaningfully with the aspirations of a new generation.',
      'His understanding of Generation Z, emerging technologies, and the changing expectations of society brings a refreshing perspective to modern policing.',
      "His ideas and constructive discussions played an important role in shaping the fundamental vision and purpose behind Nyaya Setu, making legal information simpler, more accessible, and relevant to today's digital generation.",
      'For us, his contribution represents the meaningful intersection of young leadership, technology, and public service.',
      'We remain deeply grateful for his intellectual contribution, valuable time, and encouragement throughout this journey.',
    ],
    parasHi: [
      'श्री कार्तिकेय वर्मा, आईपीएस के आधुनिक दृष्टिकोण, नवोन्मेषी विचारों एवं नई पीढ़ी की आकांक्षाओं को समझने की उनकी विशेष क्षमता के लिए चित्तौड़टेक हृदय से आभार व्यक्त करता है।',
      'Generation Z, उभरती तकनीकों एवं समाज की बदलती अपेक्षाओं के प्रति उनकी समझ आधुनिक पुलिसिंग को एक नवीन दृष्टिकोण प्रदान करती है।',
      'न्याय सेतु की मूल परिकल्पना, इसके उद्देश्य तथा विधिक जानकारी को सरल, सुलभ एवं डिजिटल पीढ़ी के अनुरूप बनाने की दिशा में उनके विचारों और रचनात्मक संवाद का महत्वपूर्ण योगदान रहा है।',
      'हमारे लिए उनका योगदान युवा नेतृत्व, तकनीकी नवाचार और जनसेवा के सार्थक समन्वय का प्रतीक है।',
      'इस यात्रा में उनके वैचारिक योगदान, बहुमूल्य समय एवं प्रोत्साहन के लिए हम विशेष रूप से कृतज्ञ हैं।',
    ],
  ),
];

