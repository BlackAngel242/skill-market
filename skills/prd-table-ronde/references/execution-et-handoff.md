# Estimation disciplinée et fichiers de continuité (Phase 8)

## 1. Estimation en fourchettes des lots

Jamais un chiffre unique sorti du chapeau. Estimer les **lots verticaux** (pas chaque story séparément, grain trop fin et trompeur) en jours-hommes (ou semaines calendaires si l'équipe est connue).

### Méthode 3 points (PERT dès `STANDARD`)
- **O (optimiste)** : tout se passe bien, aucune surprise.
- **M (médian)** : scénario le plus probable.
- **P (pessimiste)** : les risques connus se matérialisent.
- Estimation PERT : `(O + 4M + P) / 6`, toujours affichée **avec** la fourchette `[O ; P]` (`o <= m <= p` et `o < p`).
- En `LÉGER`, une fourchette simple `[O ; P]` par lot suffit.

### Niveau de confiance obligatoire dès `STANDARD`

| Niveau | Sens |
|---|---|
| `haute` | Déjà fait très proche, risques connus |
| `moyenne` | Technologie et périmètre maîtrisés, incertitudes ordinaires |
| `basse` | Inconnu technique ou périmètre flou → fourchette large + spike time-boxé ou réduction de périmètre avant engagement |

**Règles :**
- Inclure dans chaque lot : dev, revue, tests, documentation minimale et déploiement (un lot « dev only » est un mensonge de planification).
- Tracer les dépendances externes (prestataire, validation métier, accès) comme risques calendaires, pas comme durées.
- Noter le coût d'une semaine d'indécision sur les arbitrages en attente pour justifier le délai DACI.

## 2. Gabarits des fichiers de continuité (uniquement si pertinents)

Ne pas imposer `CLAUDE.md` à tous les environnements : utiliser le fichier d'instructions natif de l'agent cible (`AGENTS.md` en option portable). Adapter chaque gabarit au projet réel ; aucune signature ou convention personnelle n'est imposée par ce skill. Jamais de secret réel dans aucun fichier.

### `AGENTS.md` / `CLAUDE.md` · instructions projet
```md
# [Nom du projet] · [Client]

## Contexte
[Produit, cible, contraintes clés.]

## Stack
- [Framework + langage]
- [Backend / base de données]
- [UI]
- [Déploiement]

## Règles de code et sécurité
- [Typage, architecture, règles d'accès, performance/offline]
- Langue de l'interface : [langue]

## Commandes
- [dev / build / lint / test / migrations]
```

### `DECISIONS.md` · arbitrages structurants (aligné V2.3)
```md
# Décisions · [Nom du projet]

## DEC-001 · [titre]
- Statut : [CONFIRMÉ/HYPOTHÈSE/À VALIDER/BLOQUANT]
- Approver : [nom ou rôle unique] · Délai de tranche : [48 h ouvrées / ...]
- Hypothèses liées : [HYP-001, ...]
- Contexte : ...
- Décision : ...
- Pourquoi : ...
- Contrepartie : ...
- Revoir si : ...
```

### `JOURNAL.md` · journal de bord
```md
# Journal de bord · [Nom du projet]

## [date] · [titre]
- Fait : ...
- En cours : ...
- Bloqué par : ...
- Décisions / ré-entrées : ...
- Prochaine étape : ...
```

### `LESSONS.md` · leçons apprises
```md
# Leçons apprises · [Nom du projet]

## [date] · [Thème]
- Constat : ...
- Cause : ...
- Parade / règle (portée) : ...
```

### `HANDOFF.md` · passation
```md
# Handoff · [Nom du projet]

## Démarrer en local
1. git clone [repo] && cd [projet]
2. [installer les dépendances]
3. cp .env.example .env.local
4. [lancer]

## État actuel
- Phase / Lot : ...
- Ce qui marche : ...
- Ce qui reste : ...

## Accès et secrets
- [Services et emplacement sécurisé des clés ; jamais les valeurs]

## Pièges connus
- Lire LESSONS.md et spec.json avant de modifier les zones sensibles.
```

### Hook avant commit & `.env.example`
Un hook ne bloque que les règles **réellement adoptées par le projet** (`[lint] && [typecheck] && [test]`). `.env.example` ne contient que des placeholders (`SERVICE_URL="..."`, `SERVICE_ROLE_KEY="... (serveur uniquement)"`). Piliers optionnels : `ROADMAP.md`, `SEED.md`, `CONTRIBUTING.md`.
