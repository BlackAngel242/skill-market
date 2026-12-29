---
name: accessibilite-fixit
description: Checklist d'accessibilité à passer en boucle Fixit sur toute interface livrée à SmokeSama, contraste, zones cliquables, focus clavier, libellés, lisibilité mobile réelle. Inspirée du skill a11y-debugging de Chrome DevTools, BSD, version originale sans dépendance MCP pour le skill-market de SmokeSama.
---

# Accessibilité en boucle Fixit

## Déclencheurs

- Toute interface, page, Space ou application livrée à SmokeSama, en plus d'Impeccable et Fixit.
- Audit 360 d'un panel ou d'un site, volet accessibilité.
- SmokeSama signale un texte illisible, un bouton dur à toucher, un contraste faible.

## Checklist, sur le rendu réel, mobile d'abord

1. Contraste : texte principal au moins 4,5 pour 1 sur son fond, grand texte au moins 3 pour 1. Vérifier sur capture réelle, pas sur intention.
2. Zones cliquables : au moins 44 par 44 pixels sur mobile, espacées, aucun bouton collé à un autre. Pensé pour un Redmi tenu d'une main.
3. Focus clavier : ordre logique, focus visible sur chaque élément interactif, aucun piège au clavier.
4. Libellés : chaque bouton dit son action, chaque champ a une étiquette visible, les icônes seules ont un texte alternatif ou un libellé accessible.
5. Structure : titres en ordre, listes vraies, HTML sémantique avant ARIA, ARIA seulement quand le HTML ne suffit pas.
6. Lisibilité terrain : taille de texte suffisante en plein soleil, pas de gris clair sur blanc pour l'essentiel, informations jamais portées par la couleur seule.
7. États : erreur, succès et chargement annoncés en texte, pas seulement en couleur ou en animation.

## Méthode

Inspecter le rendu réel, classer chaque défaut BLOQUANT, IMPORTANT ou OPTIONNEL, corriger en une passe, réinspecter, jusqu'à VALIDÉ ou VALIDÉ SOUS RÉSERVE. Un contraste illisible ou une zone cliquable trop petite sur l'action principale est BLOQUANT.

Si un serveur Chrome DevTools MCP ou Lighthouse est disponible, l'utiliser comme preuve en plus, jamais comme condition. Sans outil, la checklist manuelle sur captures suffit, et le dire.

## Limites

- Ne pas promettre une conformité WCAG complète sans audit outillé, dire checklist passée, pas certification.
- L'accessibilité ne casse pas l'identité du projet, corriger dans les jetons du DESIGN.md du projet.
