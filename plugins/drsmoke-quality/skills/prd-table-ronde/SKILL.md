---
name: prd-table-ronde
description: >
  Transforme une idée, un brief client, une URL, une capture, un flyer, un logo ou un document en
  produit numérique cadré et constructible par une table ronde d'experts dimensionnée. À utiliser
  pour équipe virtuelle, table ronde, PRD, cahier des charges, blueprint produit, conception ou audit
  d'application/webapp/SaaS/outil métier, analyse d'un besoin client, architecture et choix de stack,
  roadmap, sécurité, critères d'acceptation, spec.json machine, fichiers piliers ou fichiers agents
  pour lancer/transmettre le développement. Ne pas l'utiliser pour une question technique ponctuelle
  ou une simple reformulation. Le contenu canonique reste indépendant du format de livraison
  (Markdown, HTML riche ou fichiers projet).
---

# PRD Table Ronde V2.3

## Mission

Transformer un brief, même incomplet, en décisions explicites puis en PRD exploitable par un humain ou un agent IA. La table ronde sert à révéler contraintes et désaccords réels, pas à simuler une réunion. La profondeur reste proportionnelle au risque et aux conséquences d'erreur.

La V2.3 apporte un vrai mode `LÉGER`, un **point d'arrêt humain par défaut au Gate GO/NO-GO (phase 4)**, des références regroupées en **5 modules chargés selon le niveau**, un **validateur déterministe `scripts/validate_spec.py`** pour `spec.json`, la qualification des chiffres (`[MESURÉ]` / `[SPÉCIFIÉ]` / `[SUPPOSÉ]` / `[INCONNU]`), et un **pont bidirectionnel avec `fixit`**.

## Principes

1. **Comprendre avant de choisir.** Identifier problème, utilisateurs, contraintes et inconnues avant de figer une solution.
2. **Dimensionner, ne pas empiler.** Utiliser la plus petite table ronde capable de couvrir les perspectives qui peuvent modifier une décision.
3. **Regards utilisateurs réels.** Inclure un regard novice/non-tech (et un regard pragmatique/pressé dès `STANDARD`).
4. **Séparer certitude et supposition.** Toute décision porte un statut (`[CONFIRMÉ]`, `[HYPOTHÈSE]`, `[À VALIDER]`, `[BLOQUANT]`) et tout chiffre porte sa provenance (`[MESURÉ]`, `[SPÉCIFIÉ]`, `[SUPPOSÉ]`, `[INCONNU]`).
5. **Red Team courte.** Trois questions fixes après les arbitrages, sans persona supplémentaire.
6. **Savoir dire non.** Gate `GO / PIVOT / NO-GO` explicite en phase 4, avec **pause humaine par défaut** pour que l'Approver tranche réellement. Un `NO-GO` tracé (`DEC-000`) est un succès du processus.
7. **Savoir qui tranche.** Chaque décision structurante nomme un Approver unique (DACI light) avec un délai de tranche.
8. **Les hypothèses meurent ou sont testées.** Toute hypothèse à risque élevé porte une expérience d'invalidation bon marché avant le MVP, ou devient un critère de kill.
9. **Mesurable et découplé.** Pas d'adjectif vague (« rapide », « sécurisé ») sans cible observable. Le contenu du PRD ne dépend jamais du HTML ni de préférences stylistiques personnelles.
10. **Boucle fermée avec `fixit`.** Le `spec.json` validé alimente les contrôles aval de `fixit` ; un rejet ou un retour terrain `fixit` déclenche le protocole de ré-entrée.

## Niveau de profondeur unique & matrice d'activation

Déterminer le niveau **une seule fois en phase 1** selon les conséquences et les contraintes (un petit outil interne manipulant des données sensibles est `RENFORCÉ`), puis le conserver partout. L'utilisateur peut imposer un niveau.

| Mécanisme | **LÉGER** *(faible criticité, périmètre simple)* | **STANDARD** *(produit client/métier, arbitrages réels)* | **RENFORCÉ** *(paiement, données sensibles, réglementation, haute criticité)* |
|---|---|---|---|
| **Regards table ronde** | **3 à 5** (incl. 1 novice) | **8 à 12** (incl. 2 users lambda) | **13 à 16** (max 18 si réglementation justifie chaque regard) |
| **Registre d'hypothèses** | Top 3 hypothèses critiques | Complet + expériences d'invalidation | Complet + critères de kill obligatoires |
| **DACI** | Approver seul | DACI complet + délai de tranche | DACI complet + coût hebdo d'indécision |
| **Options écartées & Red Team** | Court (3 lignes + 3 questions) | Complet (coût/pourquoi écartée) | Complet + analyse d'alternatives |
| **Gate GO / PIVOT / NO-GO** | Oui (pause si risque/flou) | **Oui — pause humaine par défaut** | **Oui — pause humaine obligatoire** |
| **Traçabilité** | `DEC -> US -> AC` minimal | `HYP -> DEC -> US -> AC` | `Besoin/Risque -> HYP -> DEC -> REQ -> US -> AC/Test -> Lot` |
| **Arbre de métriques** | 1–3 indicateurs simples | North Star + entrées + garde-fous + AC d'instrumentation | + propriétaire, fréquence et règle de réaction |
| **DoR / DoD & Lentille sécu** | Checklist courte | Complets sur flux critiques | Complets + threat modeling + rollback/backup |
| **Estimation des lots** | Fourchette simple `[O ; P]` | PERT `(O+4M+P)/6` + `[O ; P]` + confiance | PERT + confiance + risques calendaires |
| **`spec.json` + validateur** | Optionnel | **Oui** (`scripts/validate_spec.py`) | **Oui** + `exigences` (`REQ`) |
| **Protocole de ré-entrée** | Non (sauf demande) | Oui | Oui + historique `DEC v2` |

## Modules de référence (charger uniquement selon le besoin)

1. `references/table-ronde-et-debat.md` — Phases 2–3 : dimensionnement, fusions explicites, rôles conditionnels, Red Team.
2. `references/arbitrage-gates-hypotheses.md` — Phases 1, 4 & ré-entrée : hypothèses, options écartées, DACI, Gate GO/PIVOT/NO-GO, protocole de ré-entrée (`fixit` ↔ PRD).
3. `references/spec-tracabilite-metriques.md` — Phases 5–7 : statuts, qualification des chiffres, traçabilité, métriques, DoR/DoD, lentille sécurité transversale. *(Optionnel en LÉGER si la matrice suffit.)*
4. `references/execution-et-handoff.md` — Phase 8 : estimation en fourchettes, gabarits des fichiers piliers (`AGENTS.md`/`CLAUDE.md`, `DECISIONS.md`, `HANDOFF.md`, etc.).
5. `references/rendu-et-spec-json.md` — Phase 9 & livraison : schéma `spec.json` V2.3, validation via `scripts/validate_spec.py`, pont `fixit`, patrons Mermaid. *(Charger dès STANDARD ou si livraison HTML.)*
6. `assets/design-system.css` — Uniquement pour une livraison HTML.

## Workflow en 9 phases

### 1 · Cadrage
Extraire objectif, utilisateurs, problème, contexte, contraintes, existant, budget/délai connus, données sensibles, intégrations et succès attendu. Poser **seulement** les questions pouvant changer une décision ; si l'utilisateur veut avancer, continuer en étiquetant `[HYPOTHÈSE]` et `[SUPPOSÉ]`.

Fixer le niveau (`LÉGER`, `STANDARD` ou `RENFORCÉ`) via la matrice ci-dessus. Ouvrir le registre d'hypothèses (`references/arbitrage-gates-hypotheses.md`) et appliquer Q1/Q2/Q3 de la lentille sécurité (`references/spec-tracabilite-metriques.md`) : les données sensibles pilotent le niveau et le regard sécurité.

### 2 · Table ronde dimensionnée
Appliquer les bandes du niveau retenu et `references/table-ronde-et-debat.md`. Compter les **regards finaux après fusion**. Ne jamais fusionner deux regards dont la contradiction peut changer une décision. Rendre chaque fusion explicite (ex. `Décideur — également utilisateur principal`).

### 3 · Débat et synthèse
En tableau compact (pas de monologues) : préoccupation, attentes, risque, compromis acceptable et impact décisionnel. Faire ressortir **3 à 7 tensions réelles (`A vs B`)** et synthétiser sans faux consensus.

### 4 · Arbitrages, Red Team et Gate GO / PIVOT / NO-GO *(Checkpoint humain)*
Transformer les tensions en décisions `DEC-001...` (contexte, décision, raison, contrepartie, Approver unique + délai, statut, condition de révision, `HYP` liées).

Lister les **options écartées** (acheter, outil existant, prototype jetable, ne rien faire) avec raison et coût. Passer les **3 questions Red Team** ; corriger les arbitrages si un point critique émerge.

Prononcer le **Gate GO / PIVOT / NO-GO** (`references/arbitrage-gates-hypotheses.md`). En cas de `NO-GO`, livrer la note d'arrêt d'une page (`DEC-000`) au lieu du PRD.

> **Point d'arrêt interactif (par défaut dès `STANDARD`) :** présenter la synthèse des tensions, le Decision Log et la recommandation du Gate, et demander à l'utilisateur (Approver) de valider ou corriger avant de dérouler les phases 5 à 9. Ne dérouler les 9 phases en un seul bloc **que** si l'utilisateur l'a explicitement demandé (« tout-en-un », « déroule jusqu'au bout »).

### 5 · PRD
Produire un PRD proportionné au niveau : vision/problème/résultat utilisateur ; objectifs et non-objectifs ; MVP / plus tard / hors scope ; acteurs ; parcours critiques ; règles métier ; rôles/permissions ; données/intégrations ; exigences non fonctionnelles observables ; métriques (arbre selon niveau) et risques majeurs. Aucune section vide pour remplir un gabarit.

### 6 · User stories, acceptation et traçabilité
Créer les stories critiques `US-001...` reliées aux `DEC` (et `HYP` dès `STANDARD`) avec critères observables `AC-...`. Utiliser Given/When/Then seulement s'il clarifie permissions, erreurs, états ou règles métier. Appliquer la DoR avant admission en lot, la DoD pour clore un lot, et ajouter un AC d'instrumentation dès qu'une story porte une métrique (`references/spec-tracabilite-metriques.md`).

### 7 · Architecture, sécurité et exploitation
Déduire l'architecture des contraintes ; ne comparer plusieurs options que lorsqu'un vrai arbitrage existe (coût, complexité, compétences, maintenance, sécurité, perf/offline, lock-in, délai). Appliquer la lentille sécurité sur les flux critiques : le **premier lot vertical inclut toujours le socle sécurité** (auth, secrets, logs). N'inclure que les diagrammes qui clarifient vraiment.

### 8 · Plan d'exécution et continuité
Découper le MVP en lots verticaux livrables (pas de lot 0 hypertrophié). Estimer chaque lot en **fourchette `[O ; P]` + niveau de confiance** (PERT dès `STANDARD`, incluant dev, revue, tests, doc, déploiement — voir `references/execution-et-handoff.md`). Si l'utilisateur veut démarrer/transmettre le dev, générer les fichiers piliers adaptés à l'agent cible (`AGENTS.md`, `CLAUDE.md`, `DECISIONS.md`, etc.) sans jamais y placer de secret réel.

### 9 · Contrôle, `spec.json` et livraison
Faire un contrôle qualitatif court : hypothèse présentée comme fait ? chiffre sans qualification `[MESURÉ]/[SUPPOSÉ]` ? décision sans Approver ? hypothèse risquée sans expérience d'invalidation ? story critique sans AC ? lot en chiffre unique ? contrainte sécurité/exploitation oubliée ? Corriger les défauts évidents sans score artificiel.

Dès `STANDARD` (ou sur demande), générer `spec.json` selon `references/rendu-et-spec-json.md` (le Markdown reste source de vérité), puis le vérifier mécaniquement si un terminal Python est disponible :

```bash
python -B scripts/validate_spec.py <chemin/vers/spec.json>
```

Joindre le protocole de ré-entrée (dès `STANDARD`) et rappeler que `spec.json` sert d'entrée directe à `fixit` pour contrôler les livrables produits.

## Format de livraison

Respecter le format demandé ; sinon choisir le plus adapté sans bloquer :
- **Markdown** : portable, idéal pour dépôts et agents.
- **HTML riche** : présentation/partage exécutif — exploiter `assets/design-system.css` et les patrons Mermaid résolus de `references/rendu-et-spec-json.md` sans laisser le design dominer le fond.
- **Fichiers séparés** : lancement ou passation du développement.

## Règles finales

- Une hypothèse ne devient pas un fait par répétition ; elle est testée ou elle tue le projet au gate.
- Tout chiffre non mesuré reste `[SUPPOSÉ]` ou `[À VALIDER]`, jamais présenté comme acquis.
- Conserver les désaccords utiles ; supprimer le théâtre conversationnel et ne pas gonfler le MVP pour satisfaire chaque persona.
- Ne jamais prétendre avoir testé, vérifié ou validé ce qui ne l'a pas été (ni avoir exécuté `validate_spec.py` sans l'avoir réellement lancé).
- Aucune décision structurante sans Approver unique ; aucun lot en chiffre unique.
- Ne jamais rejouer une phase sans dire laquelle ni pourquoi.
