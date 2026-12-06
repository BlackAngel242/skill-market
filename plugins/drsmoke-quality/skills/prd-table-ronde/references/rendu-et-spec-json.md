# Manifeste machine `spec.json`, pont `fixit` et patrons Mermaid (Phase 9 & HTML)

## 1. Manifeste machine : `spec.json` (schéma V2.3)

Le Markdown reste la source de vérité humaine. Dès `STANDARD` (quand un agent code ou que `fixit` contrôle le livrable), générer `spec.json` depuis le PRD et le valider avec `scripts/validate_spec.py`. En cas de divergence, le PRD Markdown fait foi jusqu'à régénération.

```json
{
  "schema_version": "2.3",
  "projet": "nom-du-projet",
  "niveau": "LEGER | STANDARD | RENFORCE",
  "gate": "GO | PIVOT | NO-GO",
  "hypotheses": [
    {
      "id": "HYP-001",
      "enonce": "...",
      "risque": "eleve | moyen | faible",
      "experience": "test d'invalidation bon marche",
      "statut": "a_tester | confirmee | invalidee"
    }
  ],
  "decisions": [
    {
      "id": "DEC-001",
      "titre": "...",
      "decision": "...",
      "pourquoi": "...",
      "contrepartie": "...",
      "statut": "CONFIRME | HYPOTHESE | A_VALIDER | BLOQUANT",
      "approver": "Nom ou role unique",
      "delai_tranche": "48h ouvrees",
      "revoir_si": "...",
      "hypotheses": ["HYP-001"]
    }
  ],
  "exigences": [
    {
      "id": "REQ-001",
      "type": "fonctionnelle | securite | performance | conformite",
      "enonce": "Optionnel en STANDARD, recommande en RENFORCE",
      "decisions": ["DEC-001"]
    }
  ],
  "stories": [
    {
      "id": "US-001",
      "titre": "...",
      "en_tant_que": "...",
      "je_veux": "...",
      "afin_de": "...",
      "decisions": ["DEC-001"],
      "acceptation": [
        {
          "id": "AC-001",
          "critere": "...",
          "instrumentation": "nom_evenement ou null"
        }
      ],
      "dor_ok": true
    }
  ],
  "lots": [
    {
      "id": "LOT-1",
      "titre": "...",
      "stories": ["US-001"],
      "estimation_jh": {"o": 3, "m": 5, "p": 9},
      "confiance": "haute | moyenne | basse",
      "dependances": [],
      "dod_ok": false
    }
  ],
  "metriques": [
    {
      "nom": "...",
      "type": "north_star | entree | garde_fou",
      "cible": "... [SPECIFIE]",
      "horizon": "...",
      "source": "..."
    }
  ]
}
```

### Validation déterministe (obligatoire si Python disponible)

```bash
python -B scripts/validate_spec.py <chemin/vers/spec.json>
```

Le script vérifie sans dépendance externe : champs requis, unicité des IDs, intégrité référentielle (`HYP` → `DEC` → `REQ`/`US` → `AC` → `LOT`), absence de cycles dans `lots[*].dependances`, présence d'Approver et délai DACI, expérience d'invalidation sur toute hypothèse `eleve` non close, fourchette réelle `o <= m <= p` avec `o < p` + `confiance`, unicité de la `north_star`, cas `NO-GO` (`DEC-000`), et absence de secrets en clair. Utiliser `-B` pour ne pas créer de `__pycache__`.

### Pont vers `fixit`
- En entrée de contrôle qualité, `fixit` lit `spec.json` pour construire sa grille de preuves `AC-xxx / REQ-xxx / DEC-xxx → preuve (P0–P3) → résultat`.
- En sortie, si `fixit` conclut `REJETÉ` ou prouve qu'une `HYP-xxx` est fausse, l'ID exact sert de déclencheur au protocole de ré-entrée (`references/arbitrage-gates-hypotheses.md`).

---

## 2. Patrons Mermaid (uniquement si un diagramme clarifie vraiment)

### Initialisation thémée (sans `var(--...)` brut dans `themeVariables`)
Mermaid calcule côté JavaScript des variantes de teintes et échoue sur des variables CSS `var(--...)` brutes. Résoudre les tokens via `getComputedStyle` (ou passer des valeurs hexadécimales directes) :

```js
const cs = getComputedStyle(document.documentElement);
const tok = (name, fallback) => cs.getPropertyValue(name).trim() || fallback;

mermaid.initialize({
  startOnLoad: true,
  theme: 'base',
  themeVariables: {
    primaryColor: tok('--primaire-doux', '#13355e'),
    primaryTextColor: '#ffffff',
    primaryBorderColor: tok('--accent', '#c8962a'),
    lineColor: tok('--accent', '#c8962a'),
    secondaryColor: tok('--accent', '#c8962a'),
    tertiaryColor: tok('--clair', '#f6f1e7'),
    fontFamily: 'Sora, sans-serif',
    fontSize: '14px'
  }
});
```

### Patron 1 · Architecture système (`flowchart TB`)
```mermaid
flowchart TB
    subgraph CLIENT["Appareils utilisateurs"]
        A["Visiteur"]
        B["Utilisateur connecte"]
        C["Admin"]
    end
    subgraph APP["Application"]
        P["Pages publiques"]
        E["Espace authentifie"]
        D["Dashboard admin"]
        S["Couche service isolee"]
    end
    subgraph BACK["Backend"]
        AUTH["Auth"]
        DB[("Base de donnees")]
        STO["Stockage"]
        RT["Temps reel"]
    end
    subgraph EXT["Services externes"]
        N["Notifications"]
        PAY["Paiement (phase 2)"]
    end
    A --> P
    B --> E
    C --> D
    P --> S
    E --> S
    D --> S
    S --> AUTH
    S --> DB
    S --> STO
    S --> RT
    RT --> N
    S -.-> PAY
```

### Patron 2 · Modèle de données (`erDiagram`)
```mermaid
erDiagram
    UTILISATEUR ||--o{ COMMANDE : passe
    PRODUIT ||--o{ LIGNE : figure_dans
    COMMANDE ||--o{ LIGNE : contient
    UTILISATEUR {
        uuid id PK
        text nom
        text role
    }
    PRODUIT {
        uuid id PK
        text titre
        bigint prix
        text statut
    }
    COMMANDE {
        uuid id PK
        uuid utilisateur_id FK
        text statut
    }
    LIGNE {
        uuid id PK
        uuid commande_id FK
        uuid produit_id FK
        int quantite
    }
```

### Patron 3 · Pipeline CI/CD (`flowchart LR`)
```mermaid
flowchart LR
    DEV["Branche feature"] --> PR["Pull Request"]
    PR --> HOOK["Hook pre-commit"]
    HOOK --> CI{"Integration continue"}
    CI -->|"echec"| FIX["Retour dev"]
    CI -->|"succes"| PREVIEW["Deploy preview"]
    PREVIEW --> REVIEW["Revue Fixit + beta"]
    REVIEW -->|"valide"| MERGE["Merge"]
    MERGE --> PROD["Deploy production"]
    PROD --> MIG["Migrations"]
    PROD -.->|"incident"| ROLLBACK["Rollback"]
```

### Patron 4 · Parcours critique (`sequenceDiagram`)
```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant A as Application
    participant B as Backend
    participant N as Notifications
    U->>A: Action declenchante
    A->>B: Cree l enregistrement
    B-->>A: Confirmation
    A->>N: Declenche notification
    Note over B: Traitement cote admin
    B->>N: Evenement temps reel
    N->>U: Notification de suivi
```

**Pièges fréquents :** préférer des libellés sans apostrophes brutes ni caractères spéciaux non quotés, scinder un diagramme trop dense, et encadrer chaque diagramme dans un conteneur scrollable horizontalement sur mobile.
