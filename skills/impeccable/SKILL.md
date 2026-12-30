---
name: impeccable
description: "Design QA anti AI slop : détecteur impeccable sur tout livrable UI, playbooks polish, critique, typeset, layout, clarify, new-work. Paquet npm impeccable, version suivie 4.13.22 au 30 décembre 2026."
---

# Impeccable, design QA

Source amont : paquet npm impeccable, https://www.npmjs.com/package/impeccable . Version suivie : 4.13.22, vérifiée le 30 décembre 2026. Mettre à jour avec npm install impeccable@latest puis revérifier la version installée dans node_modules, jamais depuis le registre seul.

## Usage

Installer : npm install impeccable. Scanner un fichier, un dossier ou une URL : impeccable detect <chemin-ou-url>. Le détecteur tourne en code, sans modèle IA ni clé API.

Résultats typiques : low-contrast WCAG AA, cream-palette, ai-color-palette dégradés violet et cyan sur sombre, marketing-buzzword, libellés coupés, serif italique, points pulsants, onglets latéraux.

## Règle

Après toute construction ou modification UI, lancer detect avant livraison, corriger les vrais défauts en un lot, classer bloquant, important, optionnel avec Fixit. Un résultat délibéré de marque se met en règle ignore documentée, pas en silence.
