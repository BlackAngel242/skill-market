# Gate de vérification — commun à toute revue Fixit

**Obligatoire pour toutes les missions Fixit.** Le rapport se fonde sur des preuves datées, falsifiables et liées à une version exacte — jamais sur le nombre de perspectives ni la quantité d'outils cités.

## Classes de conséquence (proportionnalité)

| Classe | Impact d'une erreur | Preuve minimale exigée avant `VALIDÉ` |
|---|---|---|
| **C0** | Cosmétique ou éditorial sans enjeu métier, réversible immédiatement | `P2` (artefact ou rendu inspecté) |
| **C1** | Friction d'usage, défaut de compréhension ou dégradation partielle | `P2` sur les supports clés + `P3` sur le flux principal si interactif |
| **C2** | Défaut fonctionnel, erreur de données récupérable ou régression métier | `P3` sur les chemins critiques et la non-régression |
| **C3** | Sécurité, paiement, perte irréversible, vie privée ou obligation légale | `P3` systématique sur nominal **et** cas d'abus/erreur ; aucune impasse tolérée |

## Échelle de force de preuve (`P0–P3`)

- **`P0` — Non observé** : aucun artefact ouvert, test absent, ou contrôle qui ne peut pas échouer (mock silencieux, `catch {}` vide, assertion triviale).
- **`P1` — Statique / déclaratif** : lecture de code, calcul de tokens CSS, relecture de script ou déclaration d'un tiers sans sortie observable. Ne valide ni un affichage ni un comportement.
- **`P2` — Artefact ponctuel** : capture d'écran, page PDF rendue, extrait vidéo ou sortie ponctuelle sur la version exacte. Prouve l'état capturé, pas le parcours ni la non-régression.
- **`P3` — Scénario reproduit et falsifiable** : exécution réelle sur la version exacte (commande, parcours interactif, lecture audio/vidéo complète) avec un contrôle **capable d'échouer** si le défaut est présent, et résultat observé consigné.

## Qualification des chiffres

Tout chiffre ou métrique cité dans la revue porte sa provenance :
- `[MESURÉ]` : observé directement sur la version examinée (ex. temps, taille, ratio de contraste, sortie de test).
- `[SPÉCIFIÉ]` : cible ou contrainte fixée par le brief ou le PRD.
- `[SUPPOSÉ]` : ordre de grandeur estimé sans mesure directe.
- `[INCONNU]` : valeur non disponible (ne jamais l'inventer).

## Niveaux de défaut

| Gravité | Critère |
|---|---|
| **BLOQUANT** | Objectif principal impossible, comportement ou contenu critique faux, fuite/risque critique démontré, ou défaut de lecture empêchant l'usage. |
| **IMPORTANT** | Dégradation sensible de fiabilité, compréhension, sécurité, accessibilité ou maintenabilité dans le périmètre demandé. |
| **OPTIONNEL** | Finition ou amélioration non nécessaire à la livraison, explicitement distinguée d'une erreur. |

Un problème sans preuve suffisante reste une **hypothèse à vérifier**, pas un défaut avéré. Un test manquant reste **non vérifié (`P0`)**, pas automatiquement « échoué ».

## Gate en six conditions

1. La **version exacte**, la classe de conséquence (`C0–C3`) et les supports examinés sont connus.
2. Chaque exigence **critique** du périmètre (y compris `US` / `AC` d'un `spec.json` si présent) possède une preuve au niveau requis ou une réserve explicite.
3. Les défauts BLOQUANTS et IMPORTANTS sont résolus, ou signalés comme restant.
4. Toute correction autorisée est **réinspectée** sur le même support/scénario ; les régressions pertinentes sont contrôlées.
5. La portée des contrôles est honnête : `P1`, `P2` et `P3` ne se remplacent pas mutuellement ; tout contrôle incapable d'échouer est ramené à `P0`.
6. La communication finale distingue clairement **vérifié / non vérifié / hors périmètre** ; aucune validation de ce qui n'a pas été observé.

## Verdicts

- **REJETÉ** : échec majeur observé de l'objectif, contradiction directe d'une hypothèse produit critique ou nécessité d'une reprise structurelle.
- **À CORRIGER** : au moins un défaut BLOQUANT ou IMPORTANT reste, ou **preuve indispensable manquante**. Ne pas masquer un manque de test obligatoire sous « réserve mineure ».
- **VALIDÉ SOUS RÉSERVE** : aucun défaut majeur dans le périmètre réellement vérifié ; réserves **mineures** seulement ou limites clairement non critiques.
- **VALIDÉ** : toutes les exigences critiques du périmètre ont été contrôlées au niveau de preuve exigé, sans défaut majeur restant ; les corrections ont été réinspectées. La validation s'arrête **aux versions et environnements observés**.

Si aucun artefact n'a été inspecté, écrire « vérification non effectuée », expliquer ce qui manque et **ne pas délivrer un verdict de validation**. Si le module VISUEL était requis sans rendu accessible, écrire **« vérification visuelle non effectuée »**.

## Pont avec `prd-table-ronde`

- **Entrée :** si `spec.json` (ou `DECISIONS.md` / PRD) existe, lister les IDs vérifiés (`AC-xxx`, `DEC-xxx`, `LOT-x`) dans la section Preuves.
- **Sortie (ré-entrée) :** si une revue `REJETÉ` ou un défaut terrain contredit une hypothèse (`HYP-xxx`), une décision (`DEC-xxx`) ou révèle un risque majeur non cadré, ajouter une ligne **Ré-entrée PRD** indiquant l'ID touché et les phases `prd-table-ronde` à rejouer (voir `arbitrage-gates-hypotheses.md` de `prd-table-ronde`).

## Modèle de restitution unique (à compacter selon le cas)

- **Livrable :** version / commit / date / écran ou fichier ; objectif ; classe `C0–C3` ; source PRD (`spec.json` / `AC` si présent).
- **Modules et outils :** ce qui a été réellement chargé et exécuté ; capacité inaccessible ou non testée.
- **Preuves (`P0–P3`) :** observations, dimensions PC/mobile, commandes et sorties pertinentes ; chiffres qualifiés ; limites explicites.
- **Constats prioritaires :** gravité (`BLOQUANT` / `IMPORTANT` / `OPTIONNEL`) → lieu/scénario → preuve → impact → action ciblée.
- **Modifications :** appliquées avec autorisation, ou seulement recommandées.
- **Réinspection :** mêmes versions/scénarios après correction, non-régression, ce qui reste non vérifié.
- **Verdict :** un des quatre verdicts canoniques, assorti du périmètre exact (et **Ré-entrée PRD** si applicable).
- **Leçon :** seulement si une règle vérifiée et transférable est apparue, avec sa portée.

### Micro-exemple de restitution (`À CORRIGER`)

```markdown
- **Livrable :** page Checkout v1.4 (`commit a3f91c2`, 2026-11-06) · classe C3 · cible `AC-012`, `AC-015` (`spec.json`).
- **Modules et outils :** `revue-visuelle.md`, `critique-ux.md`, `revue-technique.md` · Playwright local + `pytest` · passerelle paiement prod non testée (`P0`).
- **Preuves :**
  - `AC-012` (mobile 390×844) : `P2` capture réelle → bouton « Payer » masqué sous le clavier virtuel.
  - `AC-015` (validation montant) : `P3` `pytest tests/test_checkout.py` → `14 passed [MESURÉ]`, test négatif `amount=-1` vérifié échouant sans garde.
- **Constats prioritaires :**
  1. **BLOQUANT** · Checkout mobile 390 px (`P2`) → bouton primaire hors écran clavier ouvert → paiement impossible → rendre le résumé scrollable avec barre d'action collante ; preuve attendue : capture 390 px clavier ouvert.
  2. **IMPORTANT** · API `/pay` (`P0` prod) → preuve d'idempotence non testée en staging → exécuter le test de double clic avant mise en prod.
- **Modifications :** aucune appliquée (demande d'avis seule).
- **Verdict :** **À CORRIGER** (défaut bloquant mobile + preuve obligatoire C3 manquante sur l'idempotence).
```

Éviter les scores artificiels et le jargon qui cachent une absence de preuve. Quand un test ne peut pas être réalisé, indiquer comment le reproduire, sans annoncer qu'il a réussi.
