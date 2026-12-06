# Revue vidéo Fixit — module spécialisé

Ce module complète `revue-visuelle.md` et `revue-contenu.md` pour un MP4, un extrait animé ou une séquence avec voix. Fixit ne se substitue pas au réalisateur, au storyboard ni aux tests réellement exécutés.

## Protocole de preuve

1. Identifier le brief, la version exacte, le statut d'approbation du scénario, les sources, les plateformes, la classe de conséquence (`C0–C3`) et la durée cible (`[SPÉCIFIÉ]`).
2. Inspecter **le fichier rendu** : début, milieu, fin de chaque scène et transitions intermédiaires (`P2` pour des frames, `P3` uniquement si la séquence animée et ses transitions ont été réellement visionnées). Échantillonner aussi les zones à risque (titres, chiffres, interfaces, logos, sous-titres).
3. Vérifier les propriétés du fichier avec un outil disponible (ex. `ffprobe`) : durée `[MESURÉ]`, orientation, dimensions, fréquence d'images, codec, piste audio. Si l'outil manque, marquer `P0` (« non testé »).
4. Visionner la progression : mouvement réellement interne, cadrage, rythme, continuité, absence d'effet gratuit, cohérence du décor, fidélité des produits et logos.
5. Évaluer la narration et l'audio : voix présente et intelligible, synchronisation des événements affichés, niveaux sonores ; distinguer métriques techniques (présence de piste, dB `[MESURÉ]`) et écoute réelle.
6. Contrôler sur petit écran et sans son : hiérarchie, contraste, texte tronqué, sous-titres, zones sûres et compréhension.
7. Vérifier les assertions, sources, droits de réutilisation et tout élément inventé présenté comme réel.
8. Localiser chaque défaut par scène et timecode, avec gravité **BLOQUANT / IMPORTANT / OPTIONNEL**, niveau de preuve, action corrective et critère de réussite.
9. Réinspecter le nouveau rendu après correction ; ne pas valider sur la base du seul code, du storyboard ou d'images fixes.

## Défauts bloquants typiques

- Vidéo promise avec voix mais livrée muette (ou piste audio corrompue).
- Diaporama d'images fixes annoncé comme motion design sans animation narrative réelle.
- Logo, produit ou interface inventé présenté comme authentique.
- Allégation factuelle ou résultat d'outil fabriqué.
- Sous-titres illisibles ou coupés sur le format de diffusion prioritaire.

## Sortie

Restituer dans le **format canonique de `verification-gate.md`** (avec scènes et timecodes dans les constats). N'écrire un fichier séparé (ex. `fixit-video-report.md`) **que si demandé ou explicitement autorisé**. Ne jamais écrire « vérifié » si seul le scénario a été relu (`P1`).
