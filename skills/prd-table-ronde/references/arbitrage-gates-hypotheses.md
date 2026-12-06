# Arbitrages, Gates, Hypothèses et Ré-entrée (Phases 1, 4 & après livraison)

## 1. Registre d'hypothèses et invalidation (Phases 1 & 4)

Les hypothèses taguées `[HYPOTHÈSE]` ne doivent pas survivre par inertie. Chacune porte un score de risque et, pour les plus risquées, une expérience d'invalidation bon marché **avant** le MVP.

| ID | Hypothèse | Conséquence si fausse | Proba d'erreur | Coût si fausse | Risque | Expérience d'invalidation | Statut |
|---|---|---|---|---|---|---|---|
| HYP-001 | ... | ... | F/M/E | F/M/E | faible/moyen/eleve | ... | À tester / Confirmée / Invalidée |

- Traiter en priorité les `Élevée × Élevé` (`eleve`), puis `Moyenne × Élevé`.
- **Expériences bon marché (riskiest assumption first)** : 5 entretiens ciblés hors proches ; page d'attente avec inscriptions réelles ; prototype jetable / Wizard of Oz ; analyse d'un analogue ; test de prix (pré-paiement ou lettre d'intention).
- **Règle de kill** : si une hypothèse mortelle ne peut pas être testée à coût raisonnable, c'est un critère de KILL au Gate.
- **Chaîne de lien** : `HYP-xxx -> DEC-xxx -> US-xxx -> AC-xxx`. Si une hypothèse est invalidée, les décisions et stories liées sont rouvertes via le protocole de ré-entrée.

## 2. Options écartées & DACI light (Phase 4)

### Options écartées
Une option jamais examinée n'est pas un arbitrage. Examiner explicitement : **acheter au lieu de construire**, **outil existant / no-code**, **prototype jetable**, **ne rien faire**. Noter pour chacune : pourquoi écartée et à quel coût (`[MESURÉ]` ou `[SUPPOSÉ]`).

### DACI light : qui tranche
Pour chaque décision structurante `DEC-xxx` :

| Rôle | Sens |
|---|---|
| **D**river | Porte la décision, propose l'arbitrage |
| **A**pprover | **UNE seule personne.** Tranche en cas de désaccord persistant |
| **C**ontributors | Regards consultés (table ronde) |
| **I**nformed | Personnes informées, sans droit de veto |

- Un seul Approver par décision (si deux personnes doivent approuver, découper en deux décisions).
- Approver par défaut : le décideur métier identifié en phase 1, sauf délégation tracée.
- **Délai de tranche** : si aucun consensus après débat, l'Approver tranche sous **48 h ouvrées** (ou délai convenu en phase 1). En `RENFORCÉ`, estimer le coût d'une semaine d'indécision.
- En `LÉGER`, seul l'Approver est nommé (Driver = utilisateur par défaut).

## 3. Gate GO / PIVOT / NO-GO (Phase 4 — Checkpoint humain)

Avant de rédiger le PRD, la table ronde se prononce explicitement. Un PRD qui ne sait pas dire non est un distributeur de features.

### Critères de KILL (un seul suffit pour recommander l'arrêt)
- **Pas de problème réel** : aucun utilisateur ne paierait (argent, temps ou effort) pour le faire disparaître.
- **Hypothèse mortelle non invalidable** à coût raisonnable.
- **Alternative existante strictement meilleure** et accessible.
- **Coût total (build + exploitation + maintenance 12 mois) supérieur à la valeur attendue**, sans chemin crédible vers l'équilibre.
- **Contrainte légale ou réglementaire bloquante** sans contournement licite.

### Issues du Gate
- **GO** : MVP cadré, hypothèses critiques couvertes par un plan d'invalidation.
- **PIVOT** : problème réel mais solution inadaptée → rejouer phases 3–4 sur la nouvelle direction.
- **NO-GO** : on ne construit pas. Livrer une **note d'arrêt d'une page** (problème, exploration menée, motif d'arrêt, conditions de réouverture) tracée en **`DEC-000` `[CONFIRMÉ]`**. Un `NO-GO` tracé est un succès du processus.

### Checkpoint humain par défaut
Dès `STANDARD`, marquer une pause après la phase 4 pour que l'utilisateur (Approver) valide ou ajuste les arbitrages et le verdict du Gate avant d'engager les phases 5 à 9 — sauf demande explicite de mode tout-en-un.

## 4. Protocole de ré-entrée (après livraison ou revue `fixit`)

Quand une information structurante change, ne pas tout recommencer : rejouer uniquement les phases touchées.

| Événement déclencheur | Phases à rejouer |
|---|---|
| Hypothèse invalidée (`HYP-xxx`) — y compris via retour terrain `fixit` | Phases 3–4 (rouvrir tensions/arbitrages), puis 5–6 pour les stories impactées |
| `[BLOQUANT]` levé | Phase 4 (finaliser l'arbitrage), puis 5–8 si le périmètre bouge |
| Nouveau risque majeur (réglementaire, sécu, coût) | Phases 2 (ajouter le regard manquant), puis 4 et 7 |
| `PIVOT` décidé au Gate | Phases 3–4 sur la nouvelle direction, puis 5–8 |
| Verdict `fixit` **`REJETÉ`** ou retour terrain contredisant un arbitrage | Phase 4 (rouvrir la `DEC-xxx` : statut, contrepartie, révision) + phases aval touchées |
| Changement de décideur / d'Approver | Phase 4 (revalider les arbitrages ouverts) |

**Règles :**
- Tracer toute ré-entrée (date, déclencheur, IDs rouverts) dans `DECISIONS.md` ou `JOURNAL.md`.
- Ne jamais rejouer une phase sans dire laquelle ni pourquoi.
- Conserver les IDs existants en versionnant la décision modifiée (`DEC-004 v2`) avec le motif du changement.
- Régénérer et revalider `spec.json` (`python -B scripts/validate_spec.py spec.json`) après chaque ré-entrée.
- Si le PRD boucle en ré-entrée répétée, le problème vient du cadrage (phase 1), pas du protocole.
