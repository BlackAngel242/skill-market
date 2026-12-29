---
name: design-md-projet
description: Verrouiller le style d'un projet de SmokeSama dans un fichier DESIGN.md unique, couleurs, polices, espacements et interdits, lu avant toute production d'interface ou de visuel du projet, pour que le style ne dérive plus entre sessions ni entre agents. Inspiré du format DESIGN.md de Google Labs, Apache 2.0, version originale pour le skill-market de SmokeSama.
---

# DESIGN.md par projet

## Déclencheurs

- SmokeSama demande une interface, un flyer, une page ou un visuel pour un projet nommé, DrShop, EngageTrack, DMAM PRO TECH ou autre.
- Il dit que le style dérive, que chaque production ne correspond pas à la précédente.
- Il demande de créer, mettre à jour ou appliquer les normes design d'un projet.

## Règle de base

Un projet, un fichier DESIGN.md, source de vérité unique. Avant de produire quoi que ce soit pour ce projet, lire son DESIGN.md. S'il n'existe pas, le créer d'abord avec SmokeSama, jamais produire sans.

Emplacement : à la racine du dépôt du projet quand il y en a un, sinon dans `~/workspace/slopstop/references/ui-web/design-<projet>.md`.

## Contenu du fichier

Deux parties, comme le format Google Labs, en version simple :

1. Jetons YAML en tête : couleurs nommées avec codes hexadécimaux, polices, tailles, espacements, rayons d'angle. Les jetons font foi.
2. Prose courte : à quoi sert chaque couleur, ton visuel en une phrase, ce qui est interdit dans ce projet, exemples validés et rejetés avec raison.

Interdits par défaut de SmokeSama, à reprendre sauf décision contraire écrite dans le fichier : dégradé violet-bleu, fond crème uniforme, serif italique décorative, cartes identiques, buzzwords, fausse preuve sociale, icônes génériques alignées, effet verre copié tel quel.

## Méthode

1. Lire le DESIGN.md du projet et les références SlopStop du thème.
2. Produire en respectant les jetons, nommer les jetons utilisés dans le prompt ou le code, jamais de couleur inventée hors fichier.
3. Contrôler le rendu réel en Fixit : chaque couleur et police du rendu doit exister dans le fichier.
4. Si SmokeSama valide un écart ou une nouveauté, mettre à jour le DESIGN.md dans la même passe, avec la raison. Si un rendu est rejeté pour style, noter le défaut dans la section rejetés.
5. Ne jamais changer les jetons en silence. Toute modification durable demande son feu vert.

## Limites

- Le format Google est en version alpha, garder la version simple ci-dessus, pas de dépendance à leur outil.
- Un DESIGN.md ne remplace ni Impeccable ni Fixit, il les alimente.
- Ne pas copier le DESIGN.md d'une marque tierce, s'inspirer des principes seulement.
