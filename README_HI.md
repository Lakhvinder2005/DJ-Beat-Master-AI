# DJ Beat Master AI — शुरुआती प्रोजेक्ट

यह Flutter starter project Android और Windows दोनों के लिए बनाया गया है।

## अभी क्या काम करता है
- Studio / AI Tools / Projects स्क्रीन
- MP3/WAV फाइल चुनना
- चुनी हुई ऑडियो फाइल का नाम दिखाना
- ऑडियो प्लेबैक (प्लगइन और प्लेटफॉर्म सपोर्ट के अनुसार)
- Beat Matcher, Auto Remix, Stem Extractor आदि के शुरुआती UI

## अभी क्या नहीं जुड़ा है
यह पूरा AI remix engine नहीं है। अभी वास्तविक AI stem separation, reference-song analysis,
BPM/key detection, beat matching, remix generation, multitrack editing और export pipeline
implement नहीं किए गए हैं। इनके लिए अलग audio-processing backend और model integration चाहिए।

## चलाने के लिए
1. Flutter SDK और Android Studio इंस्टॉल करें।
2. Windows build के लिए Windows पर Flutter desktop support और Visual Studio C++ workload इंस्टॉल करें।
3. इस folder में terminal खोलें।
4. चलाएँ:

```bash
flutter create . --platforms=android,windows
flutter pub get
flutter run -d windows
```

Android फोन पर:
```bash
flutter devices
flutter run -d <device-id>
```

Windows release:
```bash
flutter build windows --release
```

Android APK:
```bash
flutter build apk --release
```

## अगला विकास चरण
1. Audio analysis service: BPM, beat grid, key और sections
2. Stem separation service: vocals, drums, bass, other
3. Reference groove extraction और tempo-aware beat matching
4. Loop editor और multitrack timeline
5. Remix arrangement engine और WAV/MP3 export

## Copyright
केवल वही गाने और stems इस्तेमाल करें जिनके उपयोग/रीमिक्स की अनुमति आपके पास हो।
AI द्वारा बनाया गया नया arrangement भी मूल रिकॉर्डिंग या composition के अधिकार अपने-आप नहीं देता।
