# Module UX / Design Critique : parcours et décisions d'interface

**Activer uniquement** lorsqu'un livrable est une interface interactive, un écran à parcourir, une maquette d'app ou un flux utilisateur. Ce module complète `revue-visuelle.md`, qui contrôle le rendu et sa finition. Il n'est pas une copie d'un skill tiers ni un substitut aux tests fonctionnels.

## Origine et frontière

Principes adaptés du skill public Anthropic **design-critique** : https://github.com/anthropics/knowledge-work-plugins/tree/main/design/skills/design-critique (consulté le 1er novembre 2026). L'apport spécialisé est une critique de l'intention, des parcours et de la découvrabilité ; Fixit conserve l'échelle de preuve (`P0–P3`), le gate et les verdicts. Un outil de finition CSS automatique (ex. UxFix/Impeccable) peut corriger des règles mécaniques, mais un score de détecteur ne valide jamais un parcours ni une règle métier.

## Protocole spécifique

1. **Périmètre** : consigner produit, version/commit, parcours, public, support, contraintes, décisions de design scellées et état (maquette vs code vs appareil réel). Ne pas faire passer un prototype interactif pour l'application réelle.
2. **Preuves visuelles** : si possible capturer des écrans consécutifs du parcours depuis le rendu effectivement lancé, avec dimensions, états (vide/chargement/erreur), clavier, police agrandie, clair/sombre, navigation et animations. Si aucune capture fiable n'est disponible, écrire exactement **« vérification visuelle non effectuée »** ; faire une revue de structure/code étiquetée `P1`, sans prétendre juger le rendu.
3. **Première impression en 2 secondes** : identifier ce qui attire l'œil, la tâche principale, l'action primaire, les informations secondaires et les distractions. Dire ce qu'un novice comprend ou ne comprend pas, avec observation concrète.
4. **Utilisabilité** : pour chaque parcours numéroter les étapes et demander : où agir, que se passe-t-il, comment revenir, que faire en erreur/refus/absence de données, peut-on annuler une action risquée ? Repérer les gestes cachés et fonctions en doublon. Les tâches critiques doivent rester découvrables sans geste secret.
5. **Hiérarchie visuelle** : évaluer ordre de lecture, poids du titre, densité, contraste, espaces, regroupement, longueur des libellés, comportement sous clavier et police à 200 %. Comparer uniquement ce qui a été observé.
6. **Cohérence** : confronter les composants et rôles sémantiques du thème, les boutons et les retours d'état aux autres écrans, thèmes, langues et modes clair/sombre. Ne jamais « corriger » une palette approuvée pour suivre une mode.
7. **Accessibilité** : mesurer les couples texte/fond réellement utilisés si les valeurs sont disponibles (`[MESURÉ]`) ; indiquer explicitement si c'est un calcul de tokens seulement (`P1`). Examiner cibles tactiles, lecteurs d'écran (VoiceOver/TalkBack/NVDA), libellés, focus clavier, taille de texte, alternatives aux couleurs ; les résultats supposés restent « à tester (`P0`) ».
8. **Vérité fonctionnelle et sécurité** : les mots et pictogrammes doivent exprimer exactement les preuves métier (ex. *envoyé ≠ livré ≠ lu*, *brouillon local ≠ sauvegardé serveur*, *accès protégé ≠ chiffrement complet*). Les incidents de confidentialité ou coûts involontaires remontent au module technique. Ne pas effacer un avertissement utile pour simplifier l'écran.
9. **Contradiction** : expliciter au moins une force constatée, la friction principale, ses alternatives et le compromis ; distinguer défaut reproductible, risque étayé et préférence esthétique.
10. **Priorisation** : classer **BLOQUANT / IMPORTANT / OPTIONNEL** selon `verification-gate.md`. Pour chaque constat fournir : écran/étape, preuve (`P1–P3`), utilisateur lésé, cause probable, correction minimale sans changement d'identité, scénario et preuve attendue après correction.
11. **Réinspection** : après modifications autorisées seulement, rejouer les mêmes étapes, tailles, thèmes et paramètres. Ne pas annoncer `VALIDÉ` si l'appareil/rendu requis manque.

## Contrôles terrain supplémentaires (sur activation pertinente)

- **Contraintes matériel, réseau et coût** : réseau intermittent ou lent, appareil modeste/petit écran, libellés longs ou multilingues, clavier compact, transparence des coûts avant action irréversible (ex. frais, consommation, envoi multi-destinataires ou multi-SIM sur mobile). Ce sont des scénarios concrets à tester, pas des hypothèses génériques.
- **Vie privée et données sensibles** : codes/secrets ou contenus privés exposés en listes/notifications, fonctions protégées accessibles sans geste invisible, droit au refus des permissions sans blocage abusif, absence de fuite dans les captures et journaux.
- **Parcours complets** : première utilisation, recherche, création/édition, erreur, annulation, sortie et retour ; pas de validation par un seul écran d'accueil.

## Sortie attendue

Utiliser le **modèle unique de `verification-gate.md`** (avec gravités `BLOQUANT / IMPORTANT / OPTIONNEL`), en veillant à y faire apparaître : source visuelle (ou absence), étapes parcourues, ce qui fonctionne, constats UX prouvés, risques d'accessibilité, tests restant à réaliser et verdict canonique Fixit.

Ne jamais annoncer une conformité WCAG complète à partir de tokens (`P1`), ni une validation mobile native à partir d'une maquette web. Ne pas ajouter de fonctionnalité spéculative, copier le code d'une app tierce ou changer un choix produit figé sans arbitrage.
