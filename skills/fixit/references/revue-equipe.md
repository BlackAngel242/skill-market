# Module ÉQUIPE — contradiction et regards croisés ciblés

**Activer** en présence d'un risque élevé (`C2–C3`), d'un conflit d'interprétation, d'un livrable multidomaine ou si une revue d'équipe est demandée. Ne pas simuler des spécialistes supplémentaires par défaut. **Deux à quatre perspectives maximum**, choisies pour leurs angles réellement distincts.

| Regard possible | Question |
|---|---|
| Expert du domaine | Est-ce exact et fonctionnel ? |
| Senior / durabilité | Est-ce maintenable, réversible, sans effet caché ? |
| Utilisateur novice / lambda | Est-ce compréhensible et utilisable sans jargon ? |
| Preuve / lecteur sceptique | Qu'est-ce qui est démontré (`P2–P3`) et qu'est-ce qui relève de la promesse (`P0–P1`) ? |
| Sécurité / confidentialité | Quel abus ou risque concret reste possible ? |
| Accessibilité / ressources | Fonctionne-t-il avec les contraintes réelles des utilisateurs ? |

## Procédure courte

1. Choisir 2 à 4 regards pertinents, la question exacte de chacun et une preuve inspectable.
2. **Chaque regard** relève les défauts observés, puis formule l'objection la plus solide **contre sa propre conclusion**. Retirer les faux positifs.
3. Arbitrer selon preuve, gravité, coût et objectif. Une majorité n'efface jamais un défaut bloquant démontré ; consigner un désaccord réel avec ses raisons. L'utilisateur ou le responsable désigné tranche la décision métier.
4. Proposer une passe de corrections cohérente et vérifier après modification. Ne prolonger le débat que si une nouvelle preuve peut changer le verdict.

## Honnêteté de l'indépendance

Si un seul agent joue plusieurs rôles, écrire **« perspectives simulées par un même agent »**, jamais « quatre experts indépendants ont audité ». Si plusieurs personnes ou agents ont réellement inspecté des éléments, consigner qui a vérifié quoi et sur quelle version. Les discussions d'équipe n'autorisent ni push, ni merge, ni publication non approuvée.

## Complémentarité avec `prd-table-ronde`

La **Table Ronde PRD** décide ce qui mérite d'être construit, la portée, les hypothèses (`HYP`) et les critères (`AC` / `spec.json`). Le module ÉQUIPE de **Fixit** conteste la qualité **d'un résultat existant** face à ces critères. Ne pas répéter une table ronde complète quand les décisions produit sont déjà prises ; si une preuve de revue invalide une décision ou une hypothèse amont, renvoyer vers le protocole de ré-entrée de `prd-table-ronde`.
