# Créer le visage réaliste de Shadya AI

L'application joue 4 courtes vidéos en boucle et passe de l'une à l'autre en fondu selon l'état :
`idle.mp4` (au repos), `listening.mp4` (écoute), `thinking.mp4` (réfléchit), `speaking.mp4` (parle).
Placez-les dans `assets/shadya_ai/face/`.

## Caractéristiques techniques (les 4 vidéos)
- Format vertical PLEIN ÉCRAN 9:16, 720 x 1280 px (la vidéo remplit l'écran du téléphone ; laissez le visage dans la moitié haute et de l'espace en bas pour les icônes), MP4 (H.264), 24 à 30 images/s, 6 à 10 secondes, **sans son**.
- **Boucle parfaite** : la dernière image doit être identique à la première.
- Même personne, même cadrage, même éclairage, même fond (bleu nuit uni) dans les 4 vidéos.
- Tête et épaules, regard vers la caméra, aucun geste de la main. Poids : moins de 3 Mo chacune si possible.

## Contenu de chaque vidéo
- idle : respiration calme, clignements naturels, léger sourire.
- listening : attentive, petit hochement de tête, sourcils légèrement relevés.
- thinking : regard qui se lève ou se détourne un instant, bouche fermée.
- speaking : bouche qui parle naturellement (mouvements sobres, pas exagérés), léger hochement.

## Comment les produire
1. **Avatar IA sous licence** (services d'avatars parlants : HeyGen, Synthesia, D-ID, Hedra…) : on choisit un avatar ou on en crée un à partir d'une comédienne consentante, puis on exporte 4 courtes vidéos.
2. **Visage synthétique + image vers vidéo** : on génère un portrait photoréaliste d'une personne qui n'existe pas, puis on l'anime avec un outil d'image-vers-vidéo, une consigne par vidéo.
   Exemple de consigne (anglais) : « photorealistic portrait of a young Central African woman, head and shoulders, dark navy background,
   soft studio light, looking at camera, subtle natural blinking and breathing, seamless loop, no hand gestures ».

## Règles à respecter
- **N'utilisez jamais le visage d'une vraie personne sans son accord écrit** (droit à l'image), ni celui d'une personnalité.
- Indiquez clairement qu'il s'agit d'une IA : l'écran affiche « Assistant virtuel (IA) ».
- Vérifiez la licence de l'outil (usage commercial autorisé).

## Évolutions possibles
- Phase 2 : vidéos préparées pour les phrases fixes (accueil, « billet suspect »…), avec voix et mouvements des lèvres parfaitement synchronisés, en 3 langues.
- Phase 3 : avatar en direct via un service en ligne payant (la clé reste sur un serveur à vous). Meilleur rendu, mais demande internet et un budget.
