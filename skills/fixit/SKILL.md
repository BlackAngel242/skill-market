---
name: fixit
description: "Contrôle qualité adaptatif et modulaire des livrables IA (code, interface, UX, contenu, vidéo, rendu visuel). À utiliser dès qu'on demande « Fixit », « avis Fixit », « revue finale », « contrôle qualité », un audit avant livraison ou la vérification d'un livrable contre un PRD/spec.json : sélection des capacités, échelle de preuves falsifiables (P0–P3), contradiction ciblée, corrections autorisées, réinspection et apprentissage sans sur-promesse."
---

# Fixit 2.3 — contrôle qualité adaptatif

Fixit examine un **livrable déjà produit** pour identifier des défauts démontrables, proposer ou appliquer les corrections autorisées, vérifier le résultat et transmettre des leçons utiles. Ce n'est ni un générateur de PRD (voir `prd-table-ronde`), ni un outil de refonte automatique, ni un vote de personas fictifs.

## Déclenchement et routage modulaire

Activer pour « Fixit », « avis Fixit », « passe Fixit », « revue finale », « contrôle qualité », ou une demande explicite de revue avant livraison. Lire ce `SKILL.md` intégralement, puis **uniquement** les modules requis ci-dessous. Pour une tâche ponctuelle sans livrable inspectable, répondre simplement sans inventer de revue.

| Signal de la mission | Module à lire |
|---|---|
| Image, interface, page, maquette, PDF rendu, animation visible | `references/revue-visuelle.md` |
| Interface interactive, application mobile/web, flux utilisateur, écran à parcourir | `references/critique-ux.md` **et** `references/revue-visuelle.md` |
| Vidéo, MP4, Reel, tutoriel animé, motion design, séquence narrée | `references/revue-video.md` **en complément** de `revue-visuelle.md` et `revue-contenu.md` |
| Code, sécurité, performance, base, déploiement, tests, infrastructure | `references/revue-technique.md` |
| Texte, publication, documentation, voix, storyboard, marketing | `references/revue-contenu.md` |
| Mission multidomaine à risque, désaccord sérieux, demande de revue collective | `references/revue-equipe.md` |

Toujours lire **`references/verification-gate.md`**, qui définit les classes de conséquence, l'échelle de preuve `P0–P3`, les verdicts et le format de restitution unique. En cas de retour important ou de continuité de projet, lire `references/memoire-apprentissage.md`. Pour comparer une interface à des références externes, lire `references/references-visuelles.md`. Ne pas charger tous les modules par réflexe.

## Protocole CORE

1. **Situer et qualifier le risque.** Identifier livrable, version exacte, objectif, public, supports, contraintes, décisions validées et classe de conséquence (`C0–C3`). **Si un `spec.json` ou un PRD / `DECISIONS.md` (issu de `prd-table-ronde`) existe dans le projet**, le lire pour initialiser la liste des exigences (`US`, `AC`, `DEC`) à prouver. Ne demander que les informations réellement bloquantes.
2. **Repérer les capacités.** Examiner les outils, skills et plugins **effectivement accessibles**, en distinguant : (a) skill documenté, (b) plugin installé, (c) outil exposé, (d) connexion/action réellement testée. Choisir le minimum utile ; ne pas prétendre qu'une capacité fonctionne parce qu'elle existe dans un catalogue. Ne jamais installer, connecter ou payer sans autorisation.
3. **Router.** Sélectionner les modules de la table, annoncer brièvement les axes de contrôle et ce qui restera hors périmètre. Les modules spécialisés gardent leurs propres règles : Fixit les coordonne, ne les réécrit pas.
4. **Inspecter des preuves réelles (`P0–P3`).** Ouvrir le rendu, exécuter les tests ou consulter l'artefact réel selon le support. Vérifier que le contrôle choisi est **falsifiable** (capable d'échouer si le livrable est cassé). Qualifier chaque chiffre (`[MESURÉ]`, `[SPÉCIFIÉ]`, `[SUPPOSÉ]`, `[INCONNU]`). Aucune conclusion tirée du seul code ne valide un affichage ; aucune capture ne valide un comportement. Ne jamais inventer l'outil, l'exécution, la source ou le résultat.
5. **Contredire et prioriser.** Séparer faits, interprétations et préférences. Retirer les faux défauts ; classer **BLOQUANT / IMPORTANT / OPTIONNEL**. Formuler chaque correction avec emplacement, cause, action attendue et preuve de réussite ; préserver les choix approuvés.
6. **Corriger uniquement si autorisé**, idéalement en une passe cohérente. Une demande d'avis n'autorise pas un push, un déploiement, une publication, une dépense, la création de fichiers non demandés ni la réécriture de textes figés. Ne jamais court-circuiter la sécurité ou la hiérarchie du projet.
7. **Réinspecter et appliquer le gate.** Rejouer les mêmes supports et scénarios sur la version modifiée, rechercher les régressions et rendre un verdict canonique. Arrêter quand les corrections nécessaires sont vérifiées, sans boucle cosmétique infinie. Si un constat contredit une hypothèse (`HYP-xxx`) ou une décision produit (`DEC-xxx`) d'un PRD, indiquer explicitement la **ré-entrée `prd-table-ronde`** à rejouer.
8. **Apprendre avec discernement.** Capitaliser une leçon vérifiée avec date, source, portée et état ; consulter le module de mémoire si pertinent. Une suggestion ne devient pas une préférence personnelle sans confirmation de l'utilisateur.

## Règles permanentes

- Le coût et la profondeur du contrôle suivent la classe de conséquence (`C0–C3`) ; mobiliser les meilleurs outils **disponibles**, pas tous les outils.
- Les contrôles d'autrui valent preuve uniquement si leur version, périmètre et résultats sont connus. Plusieurs « rôles » simulés par un seul agent ne valent pas plusieurs tests indépendants.
- Distinguer **non testé (`P0`)**, **échec démontré** et **vérifié conforme**. Si une preuve obligatoire manque ou si le contrôle ne peut pas échouer, le verdict ne peut être « VALIDÉ ».
- Ne collecter, publier ou mémoriser aucun secret ni donnée privée inutile. Ne pas transférer des fichiers de projet vers un service externe sans consentement.
- Les instructions explicites du projet et du demandeur priment sur les préférences stylistiques génériques ; aucune leçon n'autorise une action interdite.

## Sortie

Suivre **toujours** le modèle unique de `references/verification-gate.md` (périmètre et versions, modules/capacités réellement utilisés, preuves `P0–P3`, défauts classés `BLOQUANT/IMPORTANT/OPTIONNEL`, correctifs, réinspection, ré-entrée PRD éventuelle, limites et verdict parmi **REJETÉ**, **À CORRIGER**, **VALIDÉ SOUS RÉSERVE**, **VALIDÉ**). Rester clair pour un non-technicien et adapter la longueur à la mission.

## Articulation avec les autres guides

Fixit complète les règles de design du projet sans les remplacer. Il ne remplace ni les tests fonctionnels ni les droits d'accès. Une inspection déjà faite peut servir de preuve si elle correspond exactement à la version et aux tailles demandées ; toute modification visuelle impose une nouvelle inspection.

## Anti AI slop, interdits et conseils, 29 décembre 2026

Source de référence : article Wikipedia AI slop, https://en.wikipedia.org/wiki/AI_slop , lu le 29 décembre 2026, principes reformulés en règles originales. Le slop est un contenu généré perçu comme sans effort, sans qualité et sans sens, produit en volume pour gagner de l'argent ou tromper. Trois propriétés prototypiques selon la littérature citée : compétence superficielle, effort asymétrique, production de masse facile. Test de Gelfert : le contenu se présente comme atteignant un niveau d'adéquation qu'à l'usage il n'atteint manifestement pas.

### Interdits, défaut BLOQUANT

- Fausse preuve sociale : témoignages, avis, logos, chiffres, personnes ou événements inventés présentés comme réels.
- Fausse histoire, fausse photo d'archive, faux événement, fausse victime, fausse référence bibliographique ou scientifique.
- Image qui vend un produit inexistant ou différent du produit réel : plante qui n'existe pas, plat qui ne ressemble pas au plat servi, lieu qui n'est pas le lieu.
- Usurpation : voix, visage, nom ou style d'un artiste, d'un auteur ou d'une marque sans droit, présentés comme authentiques.
- Texte généré non relu dans un livrable : fautes dans un logo, mots inventés, instructions de l'IA restées dans le texte, résumé qui dit n'importe quoi.
- Anatomie et objets cassés non corrigés : doigts en trop, membres fusionnés, texte fondu dans l'image, affiches illisibles.
- Volume sans substance : séries de contenus quasi identiques produits pour occuper l'algorithme, pas pour servir le lecteur.
- Contenu qui crée du travail aux autres : rapport, code ou document qui a l'air bon mais sans substance, que le destinataire doit refaire. C'est le workslop.
- Rapport de bug, avis ou candidature générés sans vérification des faits, des signatures de fonction ou des références citées.

### Conseils, contrôle à chaque revue

- Test des trois propriétés : si le rendu est superficiellement compétent, coûte moins d'effort à produire qu'à vérifier et pourrait être produit en masse à l'identique, le traiter comme slop présumé et exiger la preuve de substance.
- Test d'adéquation : le contenu tient-il, à l'usage réel, le niveau qu'il affiche. Une affiche promet un lieu, montrer le lieu réel. Un article promet des faits, citer des sources vérifiées.
- Effort visible et traçable : source réelle, photo réelle quand le réel est promis, référence précise, choix de direction assumé et différent du rendu par défaut du modèle.
- Une pièce, un usage : avant de produire en série, nommer le lecteur, l'action attendue et ce que cette pièce apporte que la précédente n'apportait pas.
- Relire tout texte dans l'image lettre par lettre, logos compris. Un logo mal orthographié est un défaut BLOQUANT.
- Vérifier anatomie, mains, visages, objets, reflets et arrière-plans avant livraison, pas après publication.
- Déclarer l'IA quand la plateforme ou le public l'exige, et ne jamais présenter un contenu généré comme une preuve documentaire.
- Préférer moins de pièces, finies et vérifiées, à un flux de pièces moyennes. La quantité ne compense jamais l'absence de sens.
- Croiser avec Impeccable pour les tics visuels, ecriture-sans-slop pour le texte, gout-frontend pour la direction. Fixit juge le rendu réel et tranche.

### Sites annexes et références sur le sujet

- Wikipedia, AI slop : https://en.wikipedia.org/wiki/AI_slop
- Merriam-Webster, slop mot de l'année 2025, cité par Wikipedia.
- Simon Willison, usage précoce du terme slop, blog personnel, mai 2024, cité par Wikipedia.
- Harvard Business Review et BetterUp, workslop, cité par Wikipedia.
- Your AI Slop Bores Me, site parodique cité dans les voir aussi de Wikipedia.
