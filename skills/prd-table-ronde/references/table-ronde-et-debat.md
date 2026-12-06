# Table ronde dimensionnée, débat et Red Team (Phases 2–3)

## Principe

Utiliser la plus petite équipe capable de couvrir les risques et perspectives qui peuvent **modifier une décision**. Les bandes comptent les **regards finaux affichés après fusion**, pas les perspectives brutes. Le niveau (`LÉGER / STANDARD / RENFORCÉ`) fixé en phase 1 n'est jamais recalculé ici.

## Bandes par niveau

- **LÉGER** : **3 à 5 regards finaux**, incluant 1 utilisateur novice/non-tech.
- **STANDARD** : **8 à 12 regards finaux**, incluant les 2 users lambda.
- **RENFORCÉ** : **13 à 16 regards finaux** ; jusqu'à 18 uniquement si réglementation ou complexité exceptionnelle justifie chaque regard supplémentaire.

Ce sont des garde-fous, pas des quotas à remplir artificiellement.

## Couverture minimale des perspectives

- **En LÉGER (3–5)** : Décideur/Produit, Tech/Architecture (incluant QA essentielle), UX, Utilisateur novice/non-tech (+ 1 regard métier ou sécurité uniquement si critique).
- **Dès STANDARD** : décideur métier, utilisateurs finaux distincts, produit/pilotage, architecture/développement, UX, QA/test, et **2 users lambda** :
  - *Novice / non-tech* : « Est-ce que je comprends ce qu'on construit et pourquoi ? »
  - *Pragmatique / pressé* : « Est-ce que ceci m'aide à décider ou construire sans blabla ? »

## Fusion de perspectives

Un même persona peut porter plusieurs perspectives cohérentes (ex. `Décideur — également utilisateur principal`).

**Ne jamais fusionner deux regards si l'un doit pouvoir contredire l'autre pour révéler une tension utile** (ex. coût/délai du décideur vs sécurité/maintenabilité technique ; simplification UX vs traçabilité juridique ; vitesse produit vs QA sur un workflow critique). Toute fusion apparaît explicitement dans le nom du regard.

## Rôles conditionnels (ajouter uniquement si le risque existe)

- **Sécurité / pentester** : activé d'office dès que Q1 ou Q2 de la lentille sécurité est non vide (auth, données sensibles, fichiers, paiement, exposition publique).
- **Juridique / conformité** : obligations réglementaires ou contractuelles.
- **Data** : analytics, IA, reporting ou qualité de données structurante.
- **Ops / SRE** : disponibilité, déploiement, reprise ou exploitation critique.
- **Finance** : modèle économique, tarification ou paiements structurants.
- **Accessibilité** : public concerné ou obligation légale associée.
- **Expert métier spécialisé** : règles métier non inférables par une équipe généraliste.
- **Support / growth** : seulement si acquisition, rétention ou support modifient le produit.

## Format d'intervention et synthèse (Phase 3)

Préférer un tableau compact aux monologues ; éviter les biographies fictives et citations décoratives :

`Regard | Préoccupation | Attentes | Risque | Compromis acceptable | Impact sur décision`

En dégager **3 à 7 tensions réelles (`A vs B`)** sans faux consensus.

## Red Team (Phase 4)

La Red Team n'est pas un persona supplémentaire. Après les arbitrages, répondre franchement à trois questions :
1. **Pourquoi ne pas construire ce produit / MVP ?**
2. **Quelle hypothèse peut tuer le projet ?**
3. **Quelle feature séduisante est inutile ou prématurée ?**

Si une réponse révèle un défaut critique, corriger les arbitrages avant de prononcer le Gate.
