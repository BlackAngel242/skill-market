---
name: extraire-style-design
description: Extraire les normes de design d'un site, d'une application ou d'un code source que SmokeSama aime, couleurs, polices, espacements, motifs de composants, et les ficher en référence SlopStop ou en DESIGN.md de projet. Inspiré du skill extract-design-md de Google Labs Stitch, Apache 2.0, version originale pour le skill-market de SmokeSama.
---

# Extraire le style d'un site ou d'un code

## Déclencheurs

- SmokeSama envoie un site, une capture ou un dépôt avec « capture ce style », « je veux ce rendu », #Slopstop, ou demande les normes design d'une page.
- Il veut auditer le langage visuel d'un de ses projets avant refonte.

## Méthode

1. Source en lecture seule. Site en ligne : lire la page et ses styles publics. Code source : lire feuilles de style, configuration Tailwind, fichiers de thème et jetons, sans lancer l'application si ce n'est pas nécessaire.
2. Relever les faits, pas les impressions : couleurs dominantes avec codes hexadécimaux et rôle probable, polices et échelle de tailles, espacements récurrents, rayons, ombres, motifs de composants, boutons, cartes, en-têtes, et ce qui crée l'effet, hiérarchie, contraste, densité.
3. Séparer principes et identité. Retenir les principes transposables, composition, rythme, contraste, hiérarchie. Ne jamais reprendre marque, logo, icônes, textes ni palette signature telle quelle d'un tiers.
4. Livrer une fiche SlopStop dans le bon thème de `~/workspace/slopstop/references/`, format du README : source avec lien direct, date, principe, ce qui est bon, ce qui est à éviter, application pour SmokeSama. Si c'est pour un de ses projets, proposer en plus la mise à jour de son DESIGN.md, feu vert avant écriture durable.
5. Dire les limites : styles calculés non vus, polices non identifiées, parties derrière connexion non lues. Ne pas inventer un code couleur non relevé.

## Garde-fous

- Aucun contournement de connexion, aucun scraping massif, lecture publique seulement.
- Aucun secret, aucune clé, aucun jeton d'accès recopié, même si visible dans un code source.
- Extraction égale inspiration, jamais copie d'identité visuelle.
