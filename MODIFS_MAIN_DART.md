# Nouvelle interface Shadya AI : 4 modifications dans main.dart

Fichiers à ajouter au projet :
- `lib/shadya_ui.dart`  (nouvelle interface)
- `assets/shadya_ai/face/README.txt`  (le dossier du visage ; vos 4 vidéos iront ici)

Toute la logique de main.dart (voix, IA, domotique, appels, météo, Facebook…) reste IDENTIQUE.
On change seulement l'écran, et on supprime le téléchargement manuel du modèle vocal.

---------------------------------------------------------------------
## 1. En haut du fichier, avec les autres `import`
Ajoutez :
```dart
import 'shadya_ui.dart';
```
(Vous pouvez supprimer la ligne `import 'shadya_avatar.dart';` : l'ancien visage dessiné n'est plus utilisé.)

---------------------------------------------------------------------
## 2. Un champ à ajouter
Juste sous la ligne `String? _tfliteTestResult;` ajoutez :
```dart
  double? _telechargementProgres;
```

---------------------------------------------------------------------
## 3. Remplacer toute la fonction `_initSherpa()` par ces trois fonctions
(`_initSherpa` commence par `Future<void> _initSherpa() async {` ; remplacez-la entièrement.)
```dart
  Future<void> _initSherpa() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      setState(() => _sherpaStatus = "Permission micro refusée.");
      return;
    }
    final modelPathExistant = await _cheminModeleSiPresent();
    if (modelPathExistant != null) {
      await _chargerModeleSherpa(modelPathExistant);
    } else {
      await _telechargerModeleVocal();
    }
  }

  // Télécharge le modèle vocal une seule fois, tout seul. Plus aucun fichier à choisir à la main.
  Future<void> _telechargerModeleVocal() async {
    if (!await _estConnecte()) {
      setState(() => _sherpaStatus = "Connexion requise une première fois pour la voix hors ligne.");
      return;
    }
    try {
      setState(() {
        _sherpaEnCours = true;
        _telechargementProgres = 0;
      });
      final appDir = await getApplicationSupportDirectory();
      final zipFile = File('${appDir.path}/$_sherpaModelDirName.zip');
      final client = http.Client();
      final req = http.Request('GET', Uri.parse('https://alphacephei.com/vosk/models/$_sherpaModelDirName.zip'));
      final resp = await client.send(req).timeout(const Duration(seconds: 30));
      if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
      final total = resp.contentLength ?? 0;
      var recu = 0;
      final sink = zipFile.openWrite();
      await for (final morceau in resp.stream) {
        sink.add(morceau);
        recu += morceau.length;
        if (total > 0 && mounted) setState(() => _telechargementProgres = recu / total);
      }
      await sink.close();
      client.close();
      if (mounted) setState(() => _telechargementProgres = null);
      await compute(_extraireArchiveIsolate, <String>[zipFile.path, appDir.path]);
      await zipFile.delete();
      final chemin = await _cheminModeleSiPresent();
      if (chemin == null) throw Exception('modèle introuvable après extraction');
      await _chargerModeleSherpa(chemin);
    } catch (e, stack) {
      await _ecrireCrashLog('Erreur téléchargement modèle vocal: $e\n$stack');
      if (mounted) {
        setState(() {
          _sherpaEnCours = false;
          _telechargementProgres = null;
          _sherpaStatus = "La voix hors ligne n'a pas pu être préparée.";
        });
      }
    }
  }

  Future<void> _guider(String message) async {
    setState(() => _recognizedText = "Shadya : $message");
    await _speak(message);
  }
```

---------------------------------------------------------------------
## 4. Remplacer toute la fonction `build` (la dernière du fichier) par :
(Elle commence par `@override Widget build(BuildContext context) {` et va jusqu'à la fin du fichier.
Supprimez tout depuis cette ligne jusqu'à la fin, puis collez ceci.)
```dart
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final texte = _recognizedText;
    final estReponse = texte.startsWith('Shadya : ');
    final mood = _isSpeaking
        ? ShadyaMood.parle
        : (_isListening
            ? ShadyaMood.ecoute
            : (texte == 'Shadya réfléchit...' ? ShadyaMood.reflechit : ShadyaMood.repos));

    return ShadyaHomeView(
      mood: mood,
      listening: _isListening,
      caption: _isListening ? loc.listeningPrompt : (estReponse ? '' : (texte.isEmpty ? loc.tapToSpeak : texte)),
      answer: estReponse ? texte.substring(9) : null,
      onMic: _toggleListening,
      prepLabel: (_sherpaEnCours || _telechargementProgres != null) ? 'Préparation de la voix hors ligne…' : null,
      prepProgress: _telechargementProgres,
      tiles: [
        ShadyaTile(Icons.wb_sunny_outlined, 'Météo', () => _analyserEtRepondre('quelle est la météo')),
        ShadyaTile(Icons.schedule, 'Heure', () => _analyserEtRepondre('quelle heure est-il')),
        ShadyaTile(Icons.phone_in_talk_outlined, 'Appeler', () => _guider('Dis : appelle, puis le nom de la personne.')),
        ShadyaTile(Icons.lightbulb_outline, 'Maison', () => _guider('Dis par exemple : allume la lumière.')),
        ShadyaTile(Icons.timer_outlined, 'Minuteur', () => _guider('Dis par exemple : minuteur de cinq minutes.')),
        ShadyaTile(Icons.calculate_outlined, 'Calcul', () => _guider('Dis par exemple : combien font sept fois huit.')),
        ShadyaTile(Icons.chat_bubble_outline, 'WhatsApp', () => _analyserEtRepondre('ouvre whatsapp')),
        ShadyaTile(Icons.play_circle_outline, 'YouTube', () => _analyserEtRepondre('ouvre youtube')),
        ShadyaTile(Icons.search, 'Recherche', () => _guider('Dis : cherche, puis ta question.')),
      ],
    );
  }
}
```
(La dernière accolade `}` ferme la classe : elle doit rester la dernière ligne du fichier.)

---------------------------------------------------------------------
## Ce qui disparaît de l'écran
Le visage dessiné, le message « Télécharge le modèle vocal via Chrome », les boutons « Sélectionner le fichier du modèle vocal »,
« Charger le modèle vocal » et « TEST DIAGNOSTIC », la barre d'application, et le panneau de diagnostic.
Les anciennes fonctions `_choisirEtExtraireModele` et `_testerTflite` ne servent plus ; vous pouvez les laisser ou les supprimer.

## Recommandations de sécurité (3 lignes à corriger plus tard)
1. `FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.debug)` : le mode « debug » n'est pas fait pour l'application publiée.
   S'il est actif côté Firebase, il peut faire échouer l'IA en ligne (« Erreur de connexion au service en ligne »).
   Utilisez `AndroidProvider.playIntegrity` pour la version finale.
2. Dans `catch (e)` de l'appel à Gemini (message « Erreur de connexion au service en ligne »), ajoutez avant le message :
   `await _ecrireCrashLog('Erreur Gemini: $e');` pour connaître la vraie cause.
3. `_ecrireCrashLog('DEBUG - Texte reconnu: ...')` enregistre dans un fichier tout ce que l'utilisateur dit (numéros de téléphone compris).
   Supprimez cette ligne avant de diffuser l'application.
