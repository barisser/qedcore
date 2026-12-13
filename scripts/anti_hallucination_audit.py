#!/usr/bin/env python3
"""
Deterministic Anti-Hallucination & Citation Integrity Audit for QEDCore.

Stage 1 (Citation Resolution):
  - Extracts DOIs and arXiv IDs from .bib, .tex, .md, and manuscript.pdf files.
  - Resolves DOIs via Crossref API and arXiv IDs via arXiv API.
  - Cross-checks .bib titles and years against resolved metadata to catch
    misattributed or hallucinated references.

Stage 2 (LLM Leakage & Artifact Scanner):
  - Scans .tex, .md, .lean, and extracted PDF text for model meta-comments,
    unfilled placeholders ("fill in real numbers", "TODO", "As an AI", etc.),
    and unresolved LaTeX/BibTeX markers ("[?]", "??").

Outputs a machine-readable JSON report and exits non-zero on hard failures.
"""

from __future__ import annotations

import argparse
import datetime
import json
import pathlib
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
import zlib
from difflib import SequenceMatcher

# Files excluded from placeholder/meta-comment scanning (templates & docs about the rules)
EXCLUDED_FILES = {
    "CONTRIBUTING.md",
    "CODE_OF_CONDUCT.md",
    "community/audits/README.md",
    "community/audits/_template.md",
}

SCAN_ROOTS = ("papers", "community", "theorems")

# Patterns indicating LLM meta-comments or unfilled placeholders
LLM_LEAKAGE_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("llm_meta_as_an_ai", re.compile(r"\bas an ai\b|\bas a large language model\b", re.IGNORECASE)),
    ("llm_meta_chatbot_reply", re.compile(r"(?m)^\s*(?:sure,\s+here(?:'s| is)|here is the revised|certainly!\s+here)", re.IGNORECASE)),
    ("llm_placeholder_numbers", re.compile(r"\b(?:fill in (?:the )?(?:real|actual|experimental) numbers|insert (?:real|actual|experimental) (?:numbers|values|results)|replace with (?:real|actual) (?:data|numbers))\b", re.IGNORECASE)),
    ("citation_needed", re.compile(r"\[\s*citation needed\s*\]|\bcite\s*\{\s*(?:todo|tbd|placeholder|xxx)\s*\}", re.IGNORECASE)),
    ("placeholder_token", re.compile(r"\b(?:INSERT_[A-Z_]+|PLACEHOLDER_[A-Z_]+|LOREM IPSUM)\b", re.IGNORECASE)),
    ("todo_marker_in_manuscript", re.compile(r"\b(?:TODO|FIXME|TBD|XXX)\s*[:\]]")),
]

# Unresolved LaTeX/BibTeX markers (applied to .tex and extracted PDF text)
UNRESOLVED_LATEX_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("unresolved_citation_bracket", re.compile(r"\[\?\]")),
    ("unresolved_ref_double_q", re.compile(r"(?:Section|Theorem|Lemma|Proposition|Figure|Table|Eq\.?|Equation)\s+\?\?")),
    ("undefined_control_seq", re.compile(r"Undefined control sequence")),
]

DOI_RE = re.compile(r"\b(10\.\d{4,9}/[-._;()/:<>A-Za-z0-9]+)")
ARXIV_RE = re.compile(
    r"(?:arXiv:|arxiv\.org/(?:abs|pdf)/)(\d{4}\.\d{4,5}(?:v\d+)?)",
    re.IGNORECASE,
)


def clean_doi(raw: str) -> str:
    return raw.rstrip(".,;:)]}>\"'")


def extract_pdf_uris(pdf_path: pathlib.Path) -> list[str]:
    """Extract verbatim /URI (...) link annotations from PDF bytes/streams."""
    try:
        raw = pdf_path.read_bytes()
    except Exception:
        return []
    chunks = [raw]
    for m in re.finditer(rb"stream\r?\n(.*?)\r?\nendstream", raw, re.DOTALL):
        try:
            chunks.append(zlib.decompress(m.group(1)))
        except Exception:
            pass
    uris: list[str] = []
    uri_re = re.compile(rb"/URI\s*\(((?:\\.|[^()\\])*)\)")
    for chunk in chunks:
        for m in uri_re.finditer(chunk):
            s = m.group(1).decode("latin1", errors="ignore")
            s = s.replace(r"\(", "(").replace(r"\)", ")").replace(r"\\", "\\")
            uris.append(s)
    return uris


def extract_pdf_text(pdf_path: pathlib.Path) -> tuple[str | None, str | None]:
    pdftotext = shutil.which("pdftotext")
    if not pdftotext:
        return None, "pdftotext not installed; skipped PDF text extraction"
    try:
        proc = subprocess.run(
            [pdftotext, str(pdf_path), "-"],
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )
        if proc.returncode != 0:
            return None, f"pdftotext failed ({proc.returncode}): {proc.stderr.strip()}"
        return proc.stdout, None
    except Exception as exc:
        return None, f"pdftotext error: {exc}"


def normalize_title(s: str) -> str:
    s = re.sub(r"[{}\\\"'`]", "", s.lower())
    s = re.sub(r"\s+", " ", s).strip()
    return s


def title_similarity(a: str, b: str) -> float:
    return SequenceMatcher(None, normalize_title(a), normalize_title(b)).ratio()


def parse_bib_entries(bib_text: str) -> list[dict[str, str]]:
    entries: list[dict[str, str]] = []
    # Simple BibTeX entry splitter
    for match in re.finditer(r"@(\w+)\s*\{\s*([^,\s]+)\s*,", bib_text):
        start = match.end()
        depth = 1
        i = start
        while i < len(bib_text) and depth > 0:
            if bib_text[i] == "{":
                depth += 1
            elif bib_text[i] == "}":
                depth -= 1
            i += 1
        body = bib_text[start : i - 1]
        entry: dict[str, str] = {"type": match.group(1).lower(), "key": match.group(2)}
        for field_m in re.finditer(
            r"(\w+)\s*=\s*(?:\{((?:[^{}]|\{[^{}]*\})*)\}|\"([^\"]*)\"|(\d+))",
            body,
            flags=re.DOTALL,
        ):
            val = field_m.group(2) or field_m.group(3) or field_m.group(4) or ""
            entry[field_m.group(1).lower()] = re.sub(r"\s+", " ", val).strip()
        entries.append(entry)
    return entries


def resolve_doi(doi: str, timeout: float = 10.0) -> tuple[bool, dict[str, str] | str]:
    url = f"https://api.crossref.org/works/{urllib.parse.quote(doi, safe='')}"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "QEDCore-Audit/1.0 (https://github.com/barisser/qedcore)"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        msg = data.get("message", {})
        titles = msg.get("title") or []
        title = titles[0] if titles else ""
        issued = msg.get("issued", {}).get("date-parts", [[None]])
        year = str(issued[0][0]) if issued and issued[0] and issued[0][0] else ""
        return True, {"title": title, "year": year}
    except urllib.error.HTTPError as exc:
        if exc.code == 404:
            return False, "HTTP 404 (DOI does not exist in Crossref)"
        return False, f"HTTP {exc.code}"
    except Exception as exc:
        return False, f"network error: {exc}"


def resolve_arxiv(arxiv_id: str, timeout: float = 10.0) -> tuple[bool, dict[str, str] | str]:
    base_id = re.sub(r"v\d+$", "", arxiv_id)
    url = f"https://export.arxiv.org/api/query?id_list={urllib.parse.quote(base_id)}"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "QEDCore-Audit/1.0 (https://github.com/barisser/qedcore)"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            xml_bytes = resp.read()
        root = ET.fromstring(xml_bytes)
        ns = {"atom": "http://www.w3.org/2005/Atom"}
        entry = root.find("atom:entry", ns)
        if entry is None:
            return False, "arXiv ID not found"
        title_el = entry.find("atom:title", ns)
        pub_el = entry.find("atom:published", ns)
        id_el = entry.find("atom:id", ns)
        title = re.sub(r"\s+", " ", (title_el.text or "")).strip() if title_el is not None else ""
        if not title or title.lower() == "error":
            return False, "arXiv ID returned Error entry"
        year = (pub_el.text or "")[:4] if pub_el is not None else ""
        if id_el is not None and base_id not in (id_el.text or ""):
            return False, "arXiv API did not return matching ID"
        return True, {"title": title, "year": year}
    except Exception as exc:
        return False, f"network error: {exc}"


def scan_text(rel_path: str, text: str, check_latex: bool) -> list[dict[str, str]]:
    findings: list[dict[str, str]] = []
    for name, pat in LLM_LEAKAGE_PATTERNS:
        for m in pat.finditer(text):
            line_no = text.count("\n", 0, m.start()) + 1
            snippet = text[max(0, m.start() - 30) : min(len(text), m.end() + 40)].replace("\n", " ")
            findings.append(
                {
                    "file": rel_path,
                    "line": str(line_no),
                    "rule": name,
                    "snippet": snippet.strip(),
                }
            )
    if check_latex:
        for name, pat in UNRESOLVED_LATEX_PATTERNS:
            for m in pat.finditer(text):
                line_no = text.count("\n", 0, m.start()) + 1
                snippet = text[max(0, m.start() - 30) : min(len(text), m.end() + 40)].replace("\n", " ")
                findings.append(
                    {
                        "file": rel_path,
                        "line": str(line_no),
                        "rule": name,
                        "snippet": snippet.strip(),
                    }
                )
    return findings


def main() -> None:
    parser = argparse.ArgumentParser(description="QEDCore Anti-Hallucination & Citation Audit")
    parser.add_argument("--output", default="anti_hallucination_report.json", help="Output JSON report path")
    parser.add_argument("--offline", action="store_true", help="Skip live Crossref/arXiv network checks")
    args = parser.parse_args()

    repo_root = pathlib.Path(".").resolve()
    leakage_findings: list[dict[str, str]] = []
    citation_failures: list[dict[str, str]] = []
    warnings: list[str] = []
    checked_dois: dict[str, dict[str, str]] = {}
    checked_arxiv: dict[str, dict[str, str]] = {}
    files_scanned = 0

    found_dois: dict[str, set[str]] = {}
    found_arxiv: dict[str, set[str]] = {}
    bib_entries_all: list[tuple[str, dict[str, str]]] = []

    for root_name in SCAN_ROOTS:
        root = repo_root / root_name
        if not root.exists():
            continue
        for path in sorted(root.rglob("*")):
            if not path.is_file():
                continue
            rel = str(path.relative_to(repo_root))
            if rel in EXCLUDED_FILES:
                continue
            suffix = path.suffix.lower()

            if suffix in {".md", ".tex", ".bib", ".lean"}:
                files_scanned += 1
                text = path.read_text(encoding="utf-8", errors="ignore")
                # For .lean files, only scan comments & docstrings for leakage (not code identifiers)
                if suffix != ".lean":
                    leakage_findings.extend(scan_text(rel, text, check_latex=(suffix == ".tex")))
                else:
                    # Still check explicit LLM meta-comments in Lean files
                    for name, pat in LLM_LEAKAGE_PATTERNS[:5]:
                        for m in pat.finditer(text):
                            line_no = text.count("\n", 0, m.start()) + 1
                            leakage_findings.append(
                                {
                                    "file": rel,
                                    "line": str(line_no),
                                    "rule": name,
                                    "snippet": m.group(0),
                                }
                            )

                if suffix == ".bib":
                    for entry in parse_bib_entries(text):
                        bib_entries_all.append((rel, entry))

                for m in DOI_RE.finditer(text):
                    doi = clean_doi(m.group(1))
                    found_dois.setdefault(doi, set()).add(rel)
                for m in ARXIV_RE.finditer(text):
                    aid = m.group(1)
                    found_arxiv.setdefault(aid, set()).add(rel)

            elif suffix == ".pdf":
                files_scanned += 1
                uri_dois: list[str] = []
                for uri in extract_pdf_uris(path):
                    for m in DOI_RE.finditer(uri):
                        doi = clean_doi(m.group(1))
                        uri_dois.append(doi)
                        found_dois.setdefault(doi, set()).add(rel)
                    for m in ARXIV_RE.finditer(uri):
                        found_arxiv.setdefault(m.group(1), set()).add(rel)
                uri_doi_by_nodash = {d.replace("-", "").lower(): d for d in uri_dois}
                uri_dois_lower = [d.lower() for d in uri_dois]

                pdf_text, err = extract_pdf_text(path)
                if err:
                    warnings.append(f"{rel}: {err}")
                elif pdf_text:
                    leakage_findings.extend(scan_text(rel, pdf_text, check_latex=True))
                    for m in DOI_RE.finditer(pdf_text):
                        doi = clean_doi(m.group(1))
                        doi_nodash = doi.replace("-", "").lower()
                        if doi_nodash in uri_doi_by_nodash:
                            # Prefer verbatim PDF URI over pdftotext's line-wrap de-hyphenated text
                            doi = uri_doi_by_nodash[doi_nodash]
                        elif any(u.startswith(doi.lower()) and len(u) > len(doi) for u in uri_dois_lower):
                            # Skip line-wrapped text prefix when full URI is already captured
                            continue
                        found_dois.setdefault(doi, set()).add(rel)
                    for m in ARXIV_RE.finditer(pdf_text):
                        aid = m.group(1)
                        found_arxiv.setdefault(aid, set()).add(rel)

    # Resolve discovered DOIs & arXiv IDs
    if not args.offline:
        for doi, sources in sorted(found_dois.items()):
            ok, meta = resolve_doi(doi)
            if ok and isinstance(meta, dict):
                checked_dois[doi] = {"status": "resolved", **meta}
            else:
                reason = str(meta)
                if "404" in reason:
                    citation_failures.append(
                        {"identifier": f"doi:{doi}", "files": ", ".join(sorted(sources)), "reason": reason}
                    )
                    checked_dois[doi] = {"status": "not_found", "reason": reason}
                else:
                    warnings.append(f"doi:{doi} could not be verified ({reason})")
                    checked_dois[doi] = {"status": "network_warning", "reason": reason}

        for aid, sources in sorted(found_arxiv.items()):
            ok, meta = resolve_arxiv(aid)
            if ok and isinstance(meta, dict):
                checked_arxiv[aid] = {"status": "resolved", **meta}
            else:
                reason = str(meta)
                if "not found" in reason.lower() or "error entry" in reason.lower() or "matching id" in reason.lower():
                    citation_failures.append(
                        {"identifier": f"arXiv:{aid}", "files": ", ".join(sorted(sources)), "reason": reason}
                    )
                    checked_arxiv[aid] = {"status": "not_found", "reason": reason}
                else:
                    warnings.append(f"arXiv:{aid} could not be verified ({reason})")
                    checked_arxiv[aid] = {"status": "network_warning", "reason": reason}

        # Cross-check .bib entry title/year against resolved metadata
        for rel, entry in bib_entries_all:
            key = entry.get("key", "?")
            bib_title = entry.get("title", "")
            bib_year = entry.get("year", "")
            doi = clean_doi(entry.get("doi", "")) if entry.get("doi") else ""
            eprint = entry.get("eprint", "")

            resolved_meta = None
            id_label = ""
            if doi and doi in checked_dois and checked_dois[doi].get("status") == "resolved":
                resolved_meta = checked_dois[doi]
                id_label = f"doi:{doi}"
            elif eprint and eprint in checked_arxiv and checked_arxiv[eprint].get("status") == "resolved":
                resolved_meta = checked_arxiv[eprint]
                id_label = f"arXiv:{eprint}"
            elif entry.get("type") not in {"book", "misc", "software", "manual"} and not doi and not eprint:
                warnings.append(f"{rel} (@{key}): missing DOI/arXiv eprint for automated citation verification")

            if resolved_meta and bib_title and resolved_meta.get("title"):
                sim = title_similarity(bib_title, resolved_meta["title"])
                if sim < 0.65:
                    citation_failures.append(
                        {
                            "identifier": f"{rel} (@{key}, {id_label})",
                            "files": rel,
                            "reason": f"Title mismatch (sim={sim:.2f}): cited '{bib_title}' vs resolved '{resolved_meta['title']}'",
                        }
                    )
            if resolved_meta and bib_year and resolved_meta.get("year"):
                if abs(int(bib_year[:4]) - int(resolved_meta["year"][:4])) > 1:
                    citation_failures.append(
                        {
                            "identifier": f"{rel} (@{key}, {id_label})",
                            "files": rel,
                            "reason": f"Year mismatch: cited {bib_year} vs resolved {resolved_meta['year']}",
                        }
                    )

    passed = len(leakage_findings) == 0 and len(citation_failures) == 0
    report = {
        "schema_version": "1.0",
        "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "offline_mode": args.offline,
        "files_scanned": files_scanned,
        "dois_found": len(found_dois),
        "arxiv_ids_found": len(found_arxiv),
        "bib_entries_checked": len(bib_entries_all),
        "passed": passed,
        "leakage_findings": leakage_findings,
        "citation_failures": citation_failures,
        "warnings": warnings,
        "resolved_dois": checked_dois,
        "resolved_arxiv": checked_arxiv,
    }

    pathlib.Path(args.output).write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(
        f"Anti-hallucination audit: {'PASS' if passed else 'FAIL'} "
        f"(files={files_scanned}, DOIs={len(found_dois)}, arXiv={len(found_arxiv)}, "
        f"leakage={len(leakage_findings)}, citation_failures={len(citation_failures)}, warnings={len(warnings)})"
    )
    if leakage_findings:
        print("\nLLM Leakage / Placeholder / Unresolved LaTeX Findings:", file=sys.stderr)
        for f in leakage_findings:
            print(f"  - {f['file']}:{f['line']} [{f['rule']}]: {f['snippet']}", file=sys.stderr)
    if citation_failures:
        print("\nCitation Verification Failures:", file=sys.stderr)
        for c in citation_failures:
            print(f"  - {c['identifier']} ({c['files']}): {c['reason']}", file=sys.stderr)

    if not passed:
        sys.exit(1)


if __name__ == "__main__":
    main()
