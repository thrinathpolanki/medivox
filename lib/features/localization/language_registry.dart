enum Capability { available, unverified, unavailable }

/// Scripts the on-device OCR engine (Google ML Kit) can read.
enum OcrScript { latin, devanagari }

class LanguageInfo {
  const LanguageInfo(
    this.code,
    this.englishName,
    this.nativeName,
    this.bcp47, {
    this.rtl = false,
    this.ui = Capability.unavailable,
    this.ocrScript,
  });
  final String code;
  final String englishName;
  final String nativeName;

  /// Locale requested from the phone's text-to-speech engine. Whether a voice
  /// exists is checked on the device at run time, never assumed.
  final String bcp47;
  final bool rtl;
  final Capability ui;

  /// Non-Latin script ML Kit can read for this language (Latin is always read).
  final OcrScript? ocrScript;

  Capability get font => Capability.unverified;
  Capability get ocr => ocrScript != null || code == 'en' ? Capability.unverified : Capability.unavailable;
  Capability get tts => Capability.unverified;
  Capability get speechRecognition => Capability.unverified;
  Capability get offline => Capability.unverified;

  /// Scripts to run OCR with for this language. Latin is always included
  /// because medicine packaging is usually printed in English.
  Set<OcrScript> get ocrScripts => {OcrScript.latin, if (ocrScript != null) ocrScript!};
}

const supportedLanguages = <LanguageInfo>[
  LanguageInfo('en', 'English', 'English', 'en-IN', ui: Capability.available),
  LanguageInfo('as', 'Assamese', 'অসমীয়া', 'as-IN', ui: Capability.unverified),
  LanguageInfo('bn', 'Bengali', 'বাংলা', 'bn-IN', ui: Capability.unverified),
  LanguageInfo('brx', 'Bodo', 'बड़ो', 'brx-IN', ocrScript: OcrScript.devanagari),
  LanguageInfo('doi', 'Dogri', 'डोगरी', 'doi-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('gu', 'Gujarati', 'ગુજરાતી', 'gu-IN', ui: Capability.unverified),
  LanguageInfo('hi', 'Hindi', 'हिन्दी', 'hi-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('kn', 'Kannada', 'ಕನ್ನಡ', 'kn-IN', ui: Capability.unverified),
  LanguageInfo('ks', 'Kashmiri', 'کٲشُر', 'ks-IN', rtl: true),
  LanguageInfo('kok', 'Konkani', 'कोंकणी', 'kok-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('mai', 'Maithili', 'मैथिली', 'mai-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('ml', 'Malayalam', 'മലയാളം', 'ml-IN', ui: Capability.unverified),
  LanguageInfo('mni', 'Manipuri (Meitei)', 'ꯃꯤꯇꯩꯂꯣꯟ', 'mni-IN'),
  LanguageInfo('mr', 'Marathi', 'मराठी', 'mr-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('ne', 'Nepali', 'नेपाली', 'ne-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('or', 'Odia', 'ଓଡ଼ିଆ', 'or-IN', ui: Capability.unverified),
  LanguageInfo('pa', 'Punjabi', 'ਪੰਜਾਬੀ', 'pa-IN', ui: Capability.unverified),
  LanguageInfo('sa', 'Sanskrit', 'संस्कृतम्', 'sa-IN', ui: Capability.unverified, ocrScript: OcrScript.devanagari),
  LanguageInfo('sat', 'Santali', 'ᱥᱟᱱᱛᱟᱲᱤ', 'sat-IN'),
  LanguageInfo('sd', 'Sindhi', 'سنڌي', 'sd-IN', ui: Capability.unverified, rtl: true),
  LanguageInfo('ta', 'Tamil', 'தமிழ்', 'ta-IN', ui: Capability.unverified),
  LanguageInfo('te', 'Telugu', 'తెలుగు', 'te-IN', ui: Capability.unverified),
  LanguageInfo('ur', 'Urdu', 'اردو', 'ur-IN', ui: Capability.unverified, rtl: true),
];

/// Locale for the phone's text-to-speech. Languages without a translation use
/// English text, so they are read with an English voice (never a mismatched one).
String speechLocaleFor(LanguageInfo lang) => lang.ui == Capability.unavailable ? 'en-IN' : lang.bcp47;

LanguageInfo? languageByCode(String? code) {
  for (final l in supportedLanguages) {
    if (l.code == code) return l;
  }
  return null;
}
