"""Offline foundation checks. SQL parsing is optional and is not DB execution."""
from __future__ import annotations

import argparse
import json
import re
import tomllib
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
CORE = ["README.md", "TASKS.md"] + [f"docs/{name}.md" for name in (
    "ARCHITECTURE", "DATA_SOURCES", "DATABASE", "MODEL_STRATEGY", "ROADMAP", "SECURITY",
    "PRODUCT_REQUIREMENTS", "FRONTEND", "BACKEND", "API_CONTRACTS", "EVALUATION",
    "DEPLOYMENT_OPERATIONS", "DEVELOPMENT_ENVIRONMENT", "MCP_INTEGRATIONS")]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sql", action="store_true", help="Require pglast syntax parsing")
    args = parser.parse_args()
    errors: list[str] = []
    for name in CORE:
        p = ROOT / name
        if not p.is_file() or p.stat().st_size < 800:
            errors.append(f"Missing or insubstantial core document: {name}")
    docs = [ROOT / "README.md", ROOT / "TASKS.md", *sorted((ROOT / "docs").glob("*.md"))]
    links = 0
    for doc in docs:
        if not doc.exists():
            continue
        text = doc.read_text(encoding="utf-8")
        for target in re.findall(r"\[[^\]]+\]\(([^\s)]+)\)", text):
            if urlsplit(target).scheme:
                continue
            path, _, fragment = unquote(target).partition("#")
            dest = (doc.parent / path).resolve() if path else doc
            links += 1
            if not dest.is_relative_to(ROOT) or not dest.is_file():
                errors.append(f"Broken local link in {doc.relative_to(ROOT)}: {target}")
                continue
            if fragment and dest.suffix == ".md":
                headings = re.findall(r"^#{1,6}\s+(.+)$", dest.read_text(encoding="utf-8"), re.M)
                anchors = {re.sub(r"[^\w\- ]", "", h.lower()).replace(" ", "-") for h in headings}
                if fragment not in anchors:
                    errors.append(f"Unresolved heading in {doc.relative_to(ROOT)}: {target}")
    catalog = json.loads((ROOT / "catalog/sources.json").read_text(encoding="utf-8"))
    sources = catalog["sources"]
    capabilities = catalog["capabilities"]
    ids = {s["id"] for s in sources}
    if len(ids) != len(sources) or len(capabilities) != 20 or len({c["id"] for c in capabilities}) != 20:
        errors.append("Catalog IDs/counts are inconsistent")
    required = {"id", "name", "publisher", "documentation_url", "access_url", "phase",
                "variable_definitions_and_units", "coverage", "cadence_and_latency",
                "authentication_and_access", "licensing_and_attribution", "quality_and_missingness",
                "version_policy", "validation", "product_version", "provenance_requirements", "admission_gate"}
    for source in sources:
        if set(source) != required:
            errors.append(f"Unexpected/missing source fields: {source.get('id')}")
        for key in ("documentation_url", "access_url"):
            u = urlsplit(source[key])
            if u.scheme != "https" or not u.netloc or u.username or u.password:
                errors.append(f"Invalid public URL: {source['id']} {key}")
        validation = source["validation"]
        if validation["ingested"] or validation["scientifically_validated"] or validation["endpoint_tested"]:
            errors.append(f"Foundation catalog overclaims validation: {source['id']}")
        if validation["status"] not in ("documentation_reviewed", "documentation_unavailable"):
            errors.append(f"Unexpected review state: {source['id']}")
    for capability in capabilities:
        if not set(capability["source_ids"]) <= ids or capability["implemented"]:
            errors.append(f"Invalid capability mapping/status: {capability['id']}")
    env = (ROOT / ".env.example").read_text(encoding="utf-8")
    for line in env.splitlines():
        if line and not line.startswith("#") and not re.fullmatch(r"[A-Z][A-Z0-9_]*=", line):
            errors.append("Environment example contains a value or malformed key")
    for p in [*docs, ROOT / "catalog/sources.json", ROOT / ".env.example"]:
        if not p.exists():
            continue
        content = p.read_text(encoding="utf-8")
        if re.search(r"[A-Z]:[\\/]+Users[\\/]", content, re.I):
            errors.append(f"Owner home path in {p.relative_to(ROOT)}")
        if re.search(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b", content):
            errors.append(f"Email address in {p.relative_to(ROOT)}")
        if re.search(r"(?:sk-|hf_|sb_secret_)[A-Za-z0-9_-]{16,}", content):
            errors.append(f"Potential secret in {p.relative_to(ROOT)}")
    migrations = sorted((ROOT / "supabase/migrations").glob("*.sql"))
    if len(migrations) != 1:
        errors.append("Expected one foundation migration")
    table_count = 0
    for p in migrations:
        sql = p.read_text(encoding="utf-8")
        table_count += len(re.findall(r"create table app\.", sql, re.I))
        if re.search(r"\binsert\s+into\b", sql, re.I):
            errors.append("Migration contains seed insertion")
        if args.sql:
            try:
                from pglast import parse_sql, parse_plpgsql
                parse_sql(sql)
                parse_plpgsql(sql)
                test_sql = (ROOT / "tests/database.sql").read_text(encoding="utf-8")
                parse_sql(test_sql)
                parse_plpgsql(test_sql)
            except Exception as exc:
                errors.append(f"SQL parse unavailable/failed: {type(exc).__name__}: {exc}")
    template = tomllib.loads((ROOT / "config/mcp-project.toml").read_text(encoding="utf-8"))
    actual_path = ROOT / ".codex/config.toml"
    if actual_path.exists() and tomllib.loads(actual_path.read_text(encoding="utf-8")) != template:
        errors.append("Project MCP configuration differs from reviewed template")
    nasa = template["mcp_servers"]["nasa_power"]
    hf = template["mcp_servers"]["huggingface_readonly"]
    if "write_zarr_access" in nasa["enabled_tools"] or hf["enabled_tools"] != ["hf_fs"]:
        errors.append("MCP allowlist unexpectedly permits broad tools")
    if errors:
        raise SystemExit("FAIL\n" + "\n".join(errors))
    print(f"PASS: {len(CORE)} core documents; {links} local links; {len(sources)} sources; 20 capabilities; {table_count} empty-schema tables")
    print("SQL: parsed (not executed)" if args.sql else "SQL: parsing not requested; database execution not performed")
    print("External links: not checked by this offline command; see docs/VALIDATION.md")


if __name__ == "__main__":
    main()
