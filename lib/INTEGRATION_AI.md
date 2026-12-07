# Nouvelle interface Shadya AI

Remplace entièrement l'ancien écran (visage, bouton « modèle vocal », bouton « TEST DIAGNOSTIC »).
Plus aucun fichier à télécharger : la voix utilise la reconnaissance et la synthèse vocales d'Android.

## 1. Copier
`lib/shadya_ai/shadya_ai_screen.dart` -> dans `lib/` de Shadya.

## 2. pubspec.yaml (sans doublon)
```
  speech_to_text: ^7.0.0
  flutter_tts: ^4.0.2
  shared_preferences: ^2.2.0
  video_player: ^2.8.0
```
Et dans `flutter:` > `assets:` :
```
    - assets/shadya_ai/face/
```
(Les 4 vidéos du visage : voir FACE_GUIDE.md. Tant qu'elles sont absentes, un orbe lumineux est affiché.)

## 3. AndroidManifest.xml
Dans `<manifest>` (avant `<application`) :
```
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
<queries>
  <intent><action android:name="android.speech.RecognitionService"/></intent>
</queries>
```

## 4. Ouvrir l'écran (remplace l'ancien appel)
```dart
import 'package:NOM_DU_PAQUET/shadya_ai/shadya_ai_screen.dart';

Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShadyaAiScreen(
  actions: {
    'scan': () => /* ouvrir X-ScanEx : xsOpen(context, const XsScanFlow()) */ null,
    'diploma': () => null,
    'history': () => null,
  },
  // brain: (text, lang) async => reponseDeVotreServiceIA,  // facultatif
)));
```
Les commandes (scanner, diplôme, historique, aide) marchent sans internet. Les autres questions sont envoyées à `brain` si vous en branchez un.
