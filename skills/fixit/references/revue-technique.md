# Module TECHNIQUE — code, sécurité, données et exploitation

**Activer** lorsqu'un livrable contient du code, des workflows, une API, une base, des configurations, des tests ou un déploiement. Fixit ne remplace ni les linters, ni les scans de secrets, ni un audit de sécurité spécialisé : utiliser les outils pertinents **déjà accessibles** et rapporter leurs résultats sans les inventer.

## Inventaire et risques

1. Épingler dépôt, branche, commit, fichiers, classe de conséquence (`C0–C3`) et environnement réellement examinés. Lire les instructions du projet (`AGENTS.md`, `LESSONS.md`, `spec.json` si présent) avant toute commande ou modification. Lire tests, schémas, migrations, flux d'entrée et sortie liés à la mission.
2. Contrôler les exigences pertinentes : comportement nominal, erreurs, droits, authentification et autorisation, secrets, validation d'entrées, journalisation, confidentialité, gestion des dépendances, performance, compatibilité, coût d'exploitation et réversibilité. Ne pas tout cocher sans rapport avec le changement.
3. Exiger des **tests ciblés reproductibles et falsifiables (`P3`)** : commande exacte, entrée, sortie, code de retour, commit et environnement. Un test absent vaut **non testé (`P0`)** ; un test réussi ne garantit pas toute la sécurité ni le fonctionnement en production.
4. Traquer les régressions et le **« faux vert »** : mocks isolés qui contournent le code réel, `catch` silencieux qui avale une erreur de syntaxe, CI sur un commit différent, test qui resterait vert même si la règle était cassée. Un contrôle incapable d'échouer est ramené à `P0`. Pour une vulnérabilité, préciser les conditions d'exploitation établies et le niveau de confiance ; ne pas spéculer comme si l'attaque était prouvée.
5. Définir pour chaque défaut : fichier, fonction ou scénario, gravité (`BLOQUANT / IMPORTANT / OPTIONNEL`), preuve (`P1–P3`), impact utilisateur, correction minimale et test d'acceptation.

## Règles de sûreté

- **Aucun secret en clair dans la réponse, un commit, les logs ou les captures.** Ne pas lire/reproduire le contenu de fichiers sensibles au-delà de ce qui est autorisé et nécessaire.
- Ne jamais désactiver des protections uniquement pour faire passer un test. Ne pas supprimer un état utilisateur, forcer un push, appliquer une migration destructive ou déployer sans autorisation.
- Si un test ou un environnement dépend d'une machine inaccessible, proposer le test exact à réaliser mais marquer `P0` (« non exécuté ») ; ne pas le présenter comme une réussite.
- Pour les changements visuels, activer aussi le module VISUEL ; une CI verte ne prouve pas l'expérience PC/mobile.

## Sous-gate technique

Produire un tableau bref : **exigence (ou `AC-xxx`) → preuve (`P0–P3`) → résultat → limite**. Distinguer tests passés, échoués, ignorés et impossibles. Après correction autorisée, refaire les tests de reproduction et les tests connexes pertinents ; comparer la version réellement vérifiée. Revenir au gate commun (`verification-gate.md`).
