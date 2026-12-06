# Spécification, traçabilité, métriques, DoR/DoD et sécurité (Phases 5–7)

## 1. Statuts de confiance et provenance des chiffres

### Statuts sur décisions et faits structurants
- `[CONFIRMÉ]` : établi par le brief, l'utilisateur ou une vérification fiable.
- `[HYPOTHÈSE]` : plausible mais non établi.
- `[À VALIDER]` : exige une confirmation avant d'être traité comme ferme.
- `[BLOQUANT]` : empêche une décision fiable ou un lot critique.

### Provenance des chiffres et métriques (alignée avec `fixit`)
- `[MESURÉ]` : observé sur un système, un analogue vérifié ou une donnée terrain réelle.
- `[SPÉCIFIÉ]` : cible ou contrainte fixée par le brief ou le PRD.
- `[SUPPOSÉ]` : ordre de grandeur estimé sans mesure directe.
- `[INCONNU]` : donnée absente (ne jamais l'inventer).

## 2. Decision Log et traçabilité

| ID | Décision | Pourquoi | Contrepartie | Approver | Délai | Statut | Hypothèses | Revoir si |
|---|---|---|---|---|---|---|---|---|

- **LÉGER** : `DEC -> US -> AC` minimal.
- **STANDARD** : `HYP -> DEC -> US -> AC`.
- **RENFORCÉ** : `Besoin/Risque -> HYP -> DEC -> REQ -> US -> AC/Test -> Lot`.

Aucune story critique ne reste sans critère observable `AC-...`. Ne pas inventer d'IDs supplémentaires s'ils n'améliorent ni l'exécution ni la vérification.

## 3. Arbre de métriques et instrumentation (Phases 5–6)

Une métrique sans cible ni moyen de mesure est décorative. En `STANDARD`/`RENFORCÉ`, construire un arbre unique :

```text
North Star (1 seule) : valeur centrale livrée à l'utilisateur
├── Métriques d'entrée (2–4) : leviers qui font bouger la North Star
└── Garde-fous (1–3) : ce qu'on refuse de sacrifier (perf, qualité, coût, erreur)
```

- **Une seule North Star** (deux = zéro priorité).
- Chaque métrique indique : définition précise, cible chiffrée (`[SPÉCIFIÉ]` ou `[À VALIDER]`), horizon temporel et source de données.
- Séparer métriques **produit** (usage, valeur) et **projet** (délai, budget). Pas de métriques vaniteuses (inscriptions sans activation, pages vues sans action).
- **Instrumentation obligatoire** : toute US qui porte une métrique ajoute un AC dédié (ex. `AC-042 : l'événement "dossier_valide" est émis avec {dossier_id, duree_s, acteur} et visible dans [outil] sous 5 min`).
- En `RENFORCÉ`, préciser qui consulte le tableau de bord, à quelle fréquence et quelle décision se déclenche si la métrique dévie.

## 4. Definition of Ready (DoR) & Definition of Done (DoD)

### DoR — une story entre en lot si et seulement si
- [ ] Liée à au moins une décision `DEC-xxx`.
- [ ] Critères d'acceptation observables écrits (pas de « doit bien marcher »).
- [ ] Dépendances identifiées (stories, accès, validations externes).
- [ ] Données nécessaires disponibles ou simulables.
- [ ] Aucun `[BLOQUANT]` non levé sur son périmètre.
- [ ] Dès `STANDARD` : description d'interface/maquette suffisante pour coder sans deviner ; AC d'instrumentation si la story porte une métrique.

### DoD — un lot est terminé si et seulement si
- [ ] Tous les `AC` des stories du lot sont vérifiés par preuves réelles (idéalement passés au gate `fixit`).
- [ ] Revue de code réalisée (ou relecture croisée si solo).
- [ ] Tests exécutés sur les chemins critiques et les `AC`.
- [ ] Déployé là où l'utilisateur peut le voir (staging ou production selon le lot).
- [ ] Documentation minimale à jour (`README`, `HANDOFF.md`, `DECISIONS.md`).
- [ ] Métriques du lot effectivement émises et visibles.
- [ ] En `RENFORCÉ` : revue sécurité du lot, plan de rollback connu, sauvegardes vérifiées.

## 5. Lentille sécurité transversale (3 questions à chaque phase)

Poser ces 3 questions dès la phase 1 et tracer les réponses quand elles changent une décision :
1. **Quelles données sensibles apparaissent ou bougent ici ?** (personnelles, financières, auth, métier confidentiel)
2. **Quelle surface d'attaque s'ouvre ou s'agrandit ?** (nouveau point d'entrée, rôle, intégration, fichier)
3. **Que se passe-t-il en cas de fuite, d'abus ou d'indisponibilité ?** (impact, détection, récupération)

- **Phase 1** : l'inventaire des données sensibles pilote `RENFORCÉ` et la composition de la table ronde.
- **Phase 2** : si Q1 ou Q2 est non vide, le regard sécurité/pentester s'active d'office.
- **Phase 4** : toute décision élargissant la surface d'attaque note sa contrepartie sécurité dans le Decision Log.
- **Phase 5** : exigences sécurité en comportements observables (« mots de passe hachés en argon2id », pas « auth sécurisée »).
- **Phase 6** : les `AC` des stories sensibles couvrent les cas d'abus (accès non autorisé, injection, rejeu).
- **Phase 7** : threat modeling léger sur flux critiques ; sauvegarde, reprise, journalisation et détection proportionnées.
- **Phase 8** : **le premier lot vertical inclut toujours le socle sécu** (auth, secrets, logs) — jamais « on verra plus tard ».
- **Phase 9** : vérifier que chaque réponse Q1/Q2/Q3 a une réponse traçable. Si tout est « sans objet », le noter une seule fois en phase 1 sans répéter le rituel à vide.
