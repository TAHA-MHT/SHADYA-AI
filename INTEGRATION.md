# Intégrer X-ScanEx dans l'application Shadya

X-ScanEx est un **module autonome** : il n'a pas de `main()`, pas de thème imposé, et tous ses noms sont préfixés `Xs` / `xs_`
pour ne jamais entrer en conflit avec le code de Shadya.

## 1. Copier les fichiers
- Dossier `lib/xscanex/`  ->  dans le dossier `lib/` de Shadya
- Dossier `assets/xscanex/` -> dans le dossier `assets/` de Shadya (créez `assets/` s'il n'existe pas)

## 2. pubspec.yaml de Shadya
Sous `dependencies:` ajoutez (sans doublon) :
```
  camera: ^0.11.0
  flutter_tts: ^4.0.2
  shared_preferences: ^2.2.0
```
Sous `flutter:` > `assets:` ajoutez :
```
    - assets/xscanex/
    - assets/xscanex/i18n/
```

## 3. Autorisation de la caméra (android/app/src/main/AndroidManifest.xml)
Dans la balise `<manifest ...>`, avant `<application`, ajoutez si elle n'existe pas déjà :
```
<uses-permission android:name="android.permission.CAMERA"/>
```

## 4. Ajouter le bouton qui ouvre X-ScanEx
```dart
import 'package:NOM_DU_PAQUET/xscanex/xscanex_home.dart';   // NOM_DU_PAQUET = "name:" dans pubspec.yaml

// dans un bouton, une carte ou un menu :
onPressed: () => Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const XScanExHome()),
),
```

## 5. Construire comme d'habitude (Codemagic)
Aucun autre changement. Si le build affiche une erreur, envoyez la ligne en rouge.

## Remarques
- Le module garde sa propre langue (fr / en / ar) et sa propre voix ; ses réglages sont enregistrés sous des clés `xs_...`.
- L'analyse IA des photos UV sera branchée dans `xs_scan.dart` (écran caméra) après l'entraînement.
