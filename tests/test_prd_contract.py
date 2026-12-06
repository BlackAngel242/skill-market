"""Contrats statiques et comportementaux de PRD Table Ronde 2.3 : modules, validateur spec.json et miroir plugin."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "skills" / "prd-table-ronde"
PLUGIN = ROOT / "plugins" / "drsmoke-quality" / "skills" / "prd-table-ronde"
VALIDATOR = SKILL / "scripts" / "validate_spec.py"

EXPECTED_MODULES = {
    "table-ronde-et-debat.md": ["3 à 5", "8 à 12", "13 à 16", "Red Team"],
    "arbitrage-gates-hypotheses.md": ["GO", "PIVOT", "NO-GO", "DEC-000", "Approver", "ré-entrée", "fixit"],
    "spec-tracabilite-metriques.md": ["[MESURÉ]", "[SUPPOSÉ]", "North Star", "DoR", "DoD", "Lentille sécurité"],
    "execution-et-handoff.md": ["PERT", "haute", "DECISIONS.md", "Approver", "Hypothèses liées"],
    "rendu-et-spec-json.md": ["schema_version", "validate_spec.py", "getComputedStyle", "confiance", "fixit"],
}


def valid_standard_spec():
    return {
        "schema_version": "2.3",
        "projet": "demo-app",
        "niveau": "STANDARD",
        "gate": "GO",
        "hypotheses": [
            {
                "id": "HYP-001",
                "enonce": "Les équipes adoptent la validation automatique",
                "risque": "eleve",
                "experience": "5 entretiens utilisateurs + prototype cliquable",
                "statut": "a_tester",
            }
        ],
        "decisions": [
            {
                "id": "DEC-001",
                "titre": "Stockage PostgreSQL",
                "decision": "Utiliser PostgreSQL managé",
                "pourquoi": "Intégrité transactionnelle et sauvegardes automatiques",
                "contrepartie": "Coût mensuel fixe",
                "statut": "CONFIRME",
                "approver": "CTO",
                "delai_tranche": "48h ouvrées",
                "revoir_si": "Volume > 10M lignes/mois",
                "hypotheses": ["HYP-001"],
            }
        ],
        "stories": [
            {
                "id": "US-001",
                "titre": "Créer un dossier validé",
                "en_tant_que": "Opérateur",
                "je_veux": "soumettre un dossier",
                "afin_de": "le valider sans ressaisie",
                "decisions": ["DEC-001"],
                "acceptation": [
                    {
                        "id": "AC-001",
                        "critere": "Un dossier valide retourne HTTP 201 et crée un enregistrement",
                        "instrumentation": "dossier_valide",
                    }
                ],
                "dor_ok": True,
            }
        ],
        "lots": [
            {
                "id": "LOT-1",
                "titre": "Socle sécurité + création dossier",
                "stories": ["US-001"],
                "estimation_jh": {"o": 3, "m": 5, "p": 8},
                "confiance": "moyenne",
                "dependances": [],
                "dod_ok": False,
            }
        ],
        "metriques": [
            {
                "nom": "Dossiers validés par semaine",
                "type": "north_star",
                "cible": "50/semaine [SPÉCIFIÉ]",
                "horizon": "M+3",
                "source": "Base PostgreSQL",
            },
            {
                "nom": "Taux d'erreur serveur",
                "type": "garde_fou",
                "cible": "< 1 % [SPÉCIFIÉ]",
                "horizon": "Continu",
                "source": "Logs HTTP",
            },
        ],
    }


class PrdContractTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.core = (SKILL / "SKILL.md").read_text(encoding="utf-8-sig").replace("\r\n", "\n")
        cls.meta = json.loads((SKILL / "skill.json").read_text(encoding="utf-8"))
        cls.index = json.loads((ROOT / "index.json").read_text(encoding="utf-8"))

    def run_validator(self, payload, *extra_args):
        with tempfile.TemporaryDirectory(prefix="prd-spec-") as tmp:
            path = Path(tmp) / "spec.json"
            path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
            return subprocess.run(
                [sys.executable, "-B", str(VALIDATOR), str(path), *extra_args],
                capture_output=True,
                text=True,
            )

    def test_metadata_version_and_catalogue(self):
        self.assertTrue(self.core.startswith("---\nname: prd-table-ronde\n"))
        self.assertIn("# PRD Table Ronde V2.3", self.core)
        self.assertEqual(self.meta["name"], "prd-table-ronde")
        self.assertEqual(self.meta["version"], "2.3.0")
        entry = next(s for s in self.index["skills"] if s["name"] == "prd-table-ronde")
        self.assertEqual(entry["version"], self.meta["version"])
        self.assertEqual(entry["description"], self.meta["description"])

    def test_consolidated_modules_and_no_broken_mermaid_css_vars(self):
        actual = sorted(p.name for p in (SKILL / "references").glob("*.md"))
        self.assertEqual(actual, sorted(EXPECTED_MODULES.keys()))
        for filename, terms in EXPECTED_MODULES.items():
            with self.subTest(module=filename):
                self.assertIn("references/" + filename, self.core)
                text = (SKILL / "references" / filename).read_text(encoding="utf-8")
                for term in terms:
                    self.assertIn(term, text)
        rendu = (SKILL / "references" / "rendu-et-spec-json.md").read_text(encoding="utf-8")
        self.assertNotIn("primaryColor: 'var(--", rendu)

    def test_light_mode_checkpoint_and_fixit_bridge_present(self):
        for term in ("3 à 5", "Point d'arrêt interactif", "validate_spec.py", "fixit", "[MESURÉ]"):
            with self.subTest(term=term):
                self.assertIn(term, self.core)

    def test_validator_accepts_valid_standard_and_nogo_specs(self):
        res = self.run_validator(valid_standard_spec(), "--strict")
        self.assertEqual(res.returncode, 0, res.stderr)
        self.assertIn("OK :", res.stdout)

        nogo = {
            "schema_version": "2.3",
            "projet": "idee-abandonnee",
            "niveau": "STANDARD",
            "gate": "NO-GO",
            "hypotheses": [],
            "decisions": [
                {
                    "id": "DEC-000",
                    "titre": "Arrêt au Gate phase 4",
                    "decision": "NO-GO",
                    "pourquoi": "Alternative existante 10x moins chère",
                    "contrepartie": "Aucun développement spécifique",
                    "statut": "CONFIRME",
                    "approver": "Direction Produit",
                    "delai_tranche": "Immédiat",
                    "revoir_si": "Tarif éditeur multiplié par 5",
                    "hypotheses": [],
                }
            ],
            "stories": [],
            "lots": [],
            "metriques": [],
        }
        res_nogo = self.run_validator(nogo, "--strict")
        self.assertEqual(res_nogo.returncode, 0, res_nogo.stderr)

    def test_validator_rejects_broken_invariants(self):
        # 1. Estimation en chiffre unique (o == p)
        bad_est = valid_standard_spec()
        bad_est["lots"][0]["estimation_jh"] = {"o": 5, "m": 5, "p": 5}
        r = self.run_validator(bad_est)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("chiffre unique", r.stderr)

        # 2. Confiance manquante en STANDARD
        bad_conf = valid_standard_spec()
        del bad_conf["lots"][0]["confiance"]
        r = self.run_validator(bad_conf)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("confiance", r.stderr)

        # 3. Référence d'ID inexistante
        bad_ref = valid_standard_spec()
        bad_ref["stories"][0]["decisions"] = ["DEC-999"]
        r = self.run_validator(bad_ref)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("DEC-999", r.stderr)

        # 4. Cycle dans les dépendances de lots
        bad_cycle = valid_standard_spec()
        bad_cycle["lots"].append({
            "id": "LOT-2",
            "titre": "Suite",
            "stories": ["US-001"],
            "estimation_jh": {"o": 1, "m": 2, "p": 4},
            "confiance": "haute",
            "dependances": ["LOT-1"],
            "dod_ok": False,
        })
        bad_cycle["lots"][0]["dependances"] = ["LOT-2"]
        r = self.run_validator(bad_cycle)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("Cycle", r.stderr)

        # 5. Deux North Stars
        bad_ns = valid_standard_spec()
        bad_ns["metriques"][1]["type"] = "north_star"
        r = self.run_validator(bad_ns)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("north_star", r.stderr)

        # 6. Hypothèse risquée sans expérience
        bad_hyp = valid_standard_spec()
        bad_hyp["hypotheses"][0]["experience"] = ""
        r = self.run_validator(bad_hyp)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("experience", r.stderr)

        # 7. Secret en clair refusé
        bad_sec = valid_standard_spec()
        bad_sec["decisions"][0]["pourquoi"] = "Token AKIAIOSFODNN7EXAMPLE en dur"
        r = self.run_validator(bad_sec)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("Secret potentiel", r.stderr)

    def test_distribution_mirror_byte_for_byte_and_no_pycache(self):
        src = {p.relative_to(SKILL): p.read_bytes() for p in SKILL.rglob("*") if p.is_file()}
        dst = {p.relative_to(PLUGIN): p.read_bytes() for p in PLUGIN.rglob("*") if p.is_file()}
        self.assertEqual(src, dst)
        self.assertFalse(any("__pycache__" in p.parts for p in SKILL.rglob("*")))
        self.assertIn(Path("scripts/validate_spec.py"), src)


if __name__ == "__main__":
    unittest.main()
