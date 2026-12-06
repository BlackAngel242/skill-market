#!/usr/bin/env python3
"""Validateur déterministe pour spec.json produit par prd-table-ronde V2.3.

Vérifie la structure, l'unicité et l'intégrité référentielle des IDs (HYP -> DEC -> REQ/US -> AC -> LOT),
les garde-fous V2.3 (Gate GO/NO-GO, Approver DACI, expériences d'invalidation, fourchettes PERT + confiance,
unicité de la North Star, absence de cycles et absence de secrets en clair).

Usage :
    python -B scripts/validate_spec.py chemin/vers/spec.json [--strict]
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

NIVEAUX = {"LEGER", "STANDARD", "RENFORCE"}
GATES = {"GO", "PIVOT", "NO-GO"}
RISQUES = {"faible", "moyen", "eleve"}
HYP_STATUTS = {"a_tester", "confirmee", "invalidee"}
DEC_STATUTS = {"CONFIRME", "HYPOTHESE", "A_VALIDER", "BLOQUANT"}
CONFIANCES = {"haute", "moyenne", "basse"}
METRIC_TYPES = {"north_star", "entree", "garde_fou"}

SECRET_PATTERNS = [
    ("clé privée PEM", re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----")),
    ("token GitHub", re.compile(r"\b(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}\b")),
    ("clé AWS Access Key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("clé API secrète (sk-...)", re.compile(r"\bsk-(?:live|test|proj|ant-api)[A-Za-z0-9_-]{16,}\b")),
]


def _non_empty_str(value: Any) -> bool:
    return isinstance(value, str) and bool(value.strip())


def _is_number(value: Any) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _check_cycles(lots_by_id: dict[str, list[str]]) -> list[str]:
    errors: list[str] = []
    state: dict[str, int] = {}  # 0=unvisited, 1=visiting, 2=done

    def dfs(node: str, stack: list[str]) -> None:
        state[node] = 1
        for dep in lots_by_id.get(node, []):
            if dep not in lots_by_id:
                continue
            if state.get(dep, 0) == 1:
                cycle = " -> ".join(stack[stack.index(dep):] + [dep])
                errors.append(f"Cycle de dépendances dans les lots : {cycle}")
            elif state.get(dep, 0) == 0:
                dfs(dep, stack + [dep])
        state[node] = 2

    for lot_id in lots_by_id:
        if state.get(lot_id, 0) == 0:
            dfs(lot_id, [lot_id])
    return errors


def validate_spec(data: Any, strict: bool = False) -> tuple[list[str], list[str]]:
    """Valide un dictionnaire spec.json. Retourne (erreurs, avertissements)."""
    errors: list[str] = []
    warnings: list[str] = []

    if not isinstance(data, dict):
        return (["La racine de spec.json doit être un objet JSON."], [])

    # Détection de secrets potentiels dans la sérialisation brute
    raw = json.dumps(data, ensure_ascii=False)
    for label, pattern in SECRET_PATTERNS:
        if pattern.search(raw):
            errors.append(f"Secret potentiel détecté dans spec.json ({label}) : ne jamais y placer de clé réelle.")

    # Champs racine obligatoires
    if not _non_empty_str(data.get("projet")):
        errors.append("Champ racine manquant ou vide : 'projet'.")

    niveau = data.get("niveau")
    if niveau not in NIVEAUX:
        errors.append(f"Champ 'niveau' invalide ({niveau!r}) : attendu dans {sorted(NIVEAUX)}.")

    gate = data.get("gate")
    if gate not in GATES:
        errors.append(f"Champ 'gate' invalide ({gate!r}) : attendu dans {sorted(GATES)}.")

    if "schema_version" not in data:
        warnings.append("Champ recommandé absent : 'schema_version' (ex. '2.3').")

    # 1. Hypothèses
    hyp_ids: set[str] = set()
    hypotheses = data.get("hypotheses", [])
    if not isinstance(hypotheses, list):
        errors.append("Le champ 'hypotheses' doit être une liste.")
        hypotheses = []
    for idx, hyp in enumerate(hypotheses):
        ctx = f"hypotheses[{idx}]"
        if not isinstance(hyp, dict):
            errors.append(f"{ctx} doit être un objet.")
            continue
        hid = hyp.get("id")
        if not _non_empty_str(hid):
            errors.append(f"{ctx} : 'id' manquant.")
        elif hid in hyp_ids:
            errors.append(f"ID d'hypothèse en double : {hid}.")
        else:
            hyp_ids.add(hid)
        if not _non_empty_str(hyp.get("enonce")):
            errors.append(f"{hid or ctx} : 'enonce' manquant.")
        risque = hyp.get("risque")
        if risque not in RISQUES:
            errors.append(f"{hid or ctx} : 'risque' invalide ({risque!r}), attendu dans {sorted(RISQUES)}.")
        statut = hyp.get("statut")
        if statut not in HYP_STATUTS:
            errors.append(f"{hid or ctx} : 'statut' invalide ({statut!r}), attendu dans {sorted(HYP_STATUTS)}.")
        if risque == "eleve" and statut == "a_tester" and not _non_empty_str(hyp.get("experience")):
            errors.append(f"{hid or ctx} : une hypothèse à risque 'eleve' encore 'a_tester' doit préciser une 'experience' d'invalidation.")

    # 2. Décisions
    dec_ids: set[str] = set()
    decisions = data.get("decisions", [])
    if not isinstance(decisions, list):
        errors.append("Le champ 'decisions' doit être une liste.")
        decisions = []
    if not decisions:
        errors.append("Le champ 'decisions' ne peut pas être vide (au moins DEC-000 pour un NO-GO ou DEC-001 pour un GO).")
    for idx, dec in enumerate(decisions):
        ctx = f"decisions[{idx}]"
        if not isinstance(dec, dict):
            errors.append(f"{ctx} doit être un objet.")
            continue
        did = dec.get("id")
        if not _non_empty_str(did):
            errors.append(f"{ctx} : 'id' manquant.")
        elif did in dec_ids:
            errors.append(f"ID de décision en double : {did}.")
        else:
            dec_ids.add(did)
        for field in ("titre", "decision", "pourquoi", "approver"):
            if not _non_empty_str(dec.get(field)):
                errors.append(f"{did or ctx} : champ obligatoire '{field}' manquant ou vide.")
        statut = dec.get("statut")
        if statut not in DEC_STATUTS:
            errors.append(f"{did or ctx} : 'statut' invalide ({statut!r}), attendu dans {sorted(DEC_STATUTS)}.")
        if niveau in {"STANDARD", "RENFORCE"} and not _non_empty_str(dec.get("delai_tranche")):
            msg = f"{did or ctx} : 'delai_tranche' recommandé/attendu dès STANDARD (DACI)."
            (errors if strict else warnings).append(msg)
        linked_hyps = dec.get("hypotheses", [])
        if not isinstance(linked_hyps, list):
            errors.append(f"{did or ctx} : 'hypotheses' doit être une liste d'IDs.")
        else:
            for ref in linked_hyps:
                if ref not in hyp_ids:
                    errors.append(f"{did or ctx} référence une hypothèse inexistante : {ref!r}.")

    if gate == "NO-GO" and "DEC-000" not in dec_ids:
        warnings.append("Gate 'NO-GO' : la convention V2.3 trace l'arrêt dans la décision 'DEC-000'.")

    # 3. Exigences (optionnelles, utiles en RENFORCE)
    req_ids: set[str] = set()
    exigences = data.get("exigences", [])
    if exigences is not None:
        if not isinstance(exigences, list):
            errors.append("Le champ 'exigences' doit être une liste.")
        else:
            for idx, req in enumerate(exigences):
                ctx = f"exigences[{idx}]"
                if not isinstance(req, dict):
                    errors.append(f"{ctx} doit être un objet.")
                    continue
                rid = req.get("id")
                if not _non_empty_str(rid):
                    errors.append(f"{ctx} : 'id' manquant.")
                elif rid in req_ids:
                    errors.append(f"ID d'exigence en double : {rid}.")
                else:
                    req_ids.add(rid)
                if not _non_empty_str(req.get("enonce")):
                    errors.append(f"{rid or ctx} : 'enonce' manquant.")
                for ref in req.get("decisions", []):
                    if ref not in dec_ids:
                        errors.append(f"{rid or ctx} référence une décision inexistante : {ref!r}.")

    # Si NO-GO, les stories/lots/métriques peuvent être vides
    stories = data.get("stories", [])
    lots = data.get("lots", [])
    metriques = data.get("metriques", [])

    if gate == "GO":
        if not isinstance(stories, list) or not stories:
            errors.append("Gate 'GO' : 'stories' doit contenir au moins une user story.")
        if not isinstance(lots, list) or not lots:
            errors.append("Gate 'GO' : 'lots' doit contenir au moins un lot vertical.")

    # 4. Stories & AC
    story_ids: set[str] = set()
    ac_ids: set[str] = set()
    if not isinstance(stories, list):
        errors.append("Le champ 'stories' doit être une liste.")
        stories = []
    for idx, story in enumerate(stories):
        ctx = f"stories[{idx}]"
        if not isinstance(story, dict):
            errors.append(f"{ctx} doit être un objet.")
            continue
        sid = story.get("id")
        if not _non_empty_str(sid):
            errors.append(f"{ctx} : 'id' manquant.")
        elif sid in story_ids:
            errors.append(f"ID de story en double : {sid}.")
        else:
            story_ids.add(sid)
        if not _non_empty_str(story.get("titre")):
            errors.append(f"{sid or ctx} : 'titre' manquant.")
        linked_decs = story.get("decisions", [])
        if not isinstance(linked_decs, list) or not linked_decs:
            errors.append(f"{sid or ctx} : toute story doit être liée à au moins une décision 'DEC-xxx'.")
        else:
            for ref in linked_decs:
                if ref not in dec_ids:
                    errors.append(f"{sid or ctx} référence une décision inexistante : {ref!r}.")
        acs = story.get("acceptation", [])
        if not isinstance(acs, list) or not acs:
            errors.append(f"{sid or ctx} : au moins un critère d'acceptation 'AC-xxx' est requis.")
        else:
            for aidx, ac in enumerate(acs):
                actx = f"{sid or ctx}.acceptation[{aidx}]"
                if not isinstance(ac, dict):
                    errors.append(f"{actx} doit être un objet.")
                    continue
                aid = ac.get("id")
                if not _non_empty_str(aid):
                    errors.append(f"{actx} : 'id' manquant.")
                elif aid in ac_ids:
                    errors.append(f"ID de critère d'acceptation en double : {aid}.")
                else:
                    ac_ids.add(aid)
                if not _non_empty_str(ac.get("critere")):
                    errors.append(f"{aid or actx} : 'critere' manquant ou vide.")

    # 5. Lots & estimations
    lot_ids: set[str] = set()
    lot_deps: dict[str, list[str]] = {}
    if not isinstance(lots, list):
        errors.append("Le champ 'lots' doit être une liste.")
        lots = []
    for idx, lot in enumerate(lots):
        ctx = f"lots[{idx}]"
        if not isinstance(lot, dict):
            errors.append(f"{ctx} doit être un objet.")
            continue
        lid = lot.get("id")
        if not _non_empty_str(lid):
            errors.append(f"{ctx} : 'id' manquant.")
        elif lid in lot_ids:
            errors.append(f"ID de lot en double : {lid}.")
        else:
            lot_ids.add(lid)
        if not _non_empty_str(lot.get("titre")):
            errors.append(f"{lid or ctx} : 'titre' manquant.")
        lstories = lot.get("stories", [])
        if not isinstance(lstories, list) or not lstories:
            errors.append(f"{lid or ctx} : 'stories' doit référencer au moins une US.")
        else:
            for ref in lstories:
                if ref not in story_ids:
                    errors.append(f"{lid or ctx} référence une story inexistante : {ref!r}.")
        est = lot.get("estimation_jh")
        if not isinstance(est, dict):
            errors.append(f"{lid or ctx} : 'estimation_jh' manquant (attendu {{o, m, p}}).")
        else:
            o, m, p = est.get("o"), est.get("m"), est.get("p")
            if not (_is_number(o) and _is_number(m) and _is_number(p)):
                errors.append(f"{lid or ctx} : 'estimation_jh' doit contenir des nombres o, m, p.")
            else:
                if o <= 0 or p <= 0:
                    errors.append(f"{lid or ctx} : les estimations doivent être strictement positives.")
                if not (o <= m <= p):
                    errors.append(f"{lid or ctx} : ordre invalide dans estimation_jh (attendu o <= m <= p, reçu {o}, {m}, {p}).")
                elif o == p:
                    errors.append(f"{lid or ctx} : estimation en chiffre unique interdite (o == p == {o}) ; fournir une fourchette [O ; P].")
        conf = lot.get("confiance")
        if niveau in {"STANDARD", "RENFORCE"}:
            if conf not in CONFIANCES:
                errors.append(f"{lid or ctx} : 'confiance' obligatoire dès STANDARD ({conf!r}), attendu dans {sorted(CONFIANCES)}.")
        elif conf is not None and conf not in CONFIANCES:
            errors.append(f"{lid or ctx} : 'confiance' invalide ({conf!r}), attendu dans {sorted(CONFIANCES)}.")
        deps = lot.get("dependances", [])
        if not isinstance(deps, list):
            errors.append(f"{lid or ctx} : 'dependances' doit être une liste d'IDs de lots.")
            deps = []
        if _non_empty_str(lid):
            lot_deps[lid] = [d for d in deps if isinstance(d, str)]

    for lid, deps in lot_deps.items():
        for dep in deps:
            if dep == lid:
                errors.append(f"{lid} ne peut pas dépendre de lui-même.")
            elif dep not in lot_ids:
                errors.append(f"{lid} référence un lot dépendant inexistant : {dep!r}.")
    errors.extend(_check_cycles(lot_deps))

    # 6. Métriques
    if not isinstance(metriques, list):
        errors.append("Le champ 'metriques' doit être une liste.")
        metriques = []
    north_stars = 0
    for idx, met in enumerate(metriques):
        ctx = f"metriques[{idx}]"
        if not isinstance(met, dict):
            errors.append(f"{ctx} doit être un objet.")
            continue
        for field in ("nom", "cible", "horizon", "source"):
            if not _non_empty_str(met.get(field)):
                errors.append(f"{ctx} : champ obligatoire '{field}' manquant ou vide.")
        mtype = met.get("type")
        if mtype is not None:
            if mtype not in METRIC_TYPES:
                errors.append(f"{ctx} : 'type' invalide ({mtype!r}), attendu dans {sorted(METRIC_TYPES)}.")
            elif mtype == "north_star":
                north_stars += 1
        elif niveau in {"STANDARD", "RENFORCE"}:
            msg = f"{ctx} : champ 'type' recommandé dès STANDARD ({sorted(METRIC_TYPES)})."
            (errors if strict else warnings).append(msg)
    if north_stars > 1:
        errors.append(f"Une seule métrique 'north_star' autorisée (trouvé : {north_stars}).")

    return errors, warnings


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Valide un fichier spec.json généré par prd-table-ronde V2.3.")
    parser.add_argument("spec_path", type=Path, help="Chemin du fichier spec.json à valider")
    parser.add_argument("--strict", action="store_true", help="Traiter les avertissements comme des erreurs")
    args = parser.parse_args(argv)

    try:
        raw_text = args.spec_path.read_text(encoding="utf-8-sig")
        data = json.loads(raw_text)
    except (OSError, json.JSONDecodeError) as exc:
        print(f"ERREUR lecture/JSON ({args.spec_path}) : {exc}", file=sys.stderr)
        return 1

    errors, warnings = validate_spec(data, strict=args.strict)

    for warn in warnings:
        print(f"AVERTISSEMENT : {warn}", file=sys.stderr)
    for err in errors:
        print(f"ERREUR : {err}", file=sys.stderr)

    if errors:
        print(f"ÉCHEC : {len(errors)} erreur(s), {len(warnings)} avertissement(s).", file=sys.stderr)
        return 1

    print(
        f"OK : {args.spec_path} valide "
        f"(projet={data.get('projet')}, niveau={data.get('niveau')}, gate={data.get('gate')}, "
        f"avertissements={len(warnings)})."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
