"""Check the maintained selection texts of the canonical executable reports."""
from collections import Counter
from pathlib import Path
import re
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ABAP_COMMENTS_AND_LITERALS = re.compile(r"""^\*[^\n]*|"[^\n]*|'(?:''|[^'\n])*'|`(?:``|[^`\n])*`""", re.M)
SELECTION_STATEMENT = re.compile(r"^[ \t]*(?:PARAMETERS|SELECT-OPTIONS)\b\s*:?([^.]*)\.", re.I | re.M)


def check_selection_texts(source, metadata):
    """Match the report's plain and chained declarations to text-pool S keys."""
    code = ABAP_COMMENTS_AND_LITERALS.sub(" ", source)
    fields = {
        declaration.split()[0].upper()
        for statement in SELECTION_STATEMENT.finditer(code)
        for declaration in statement[1].split(",")
    }
    entries = [
        ((item.findtext("KEY") or "").strip().upper(), (item.findtext("ENTRY") or "").strip())
        for item in metadata.findall(".//item")
        if item.findtext("ID") == "S"
    ]
    counts = Counter(key for key, _ in entries)
    problems = {
        "missing": fields - counts.keys(),
        "obsolete": counts.keys() - fields,
        "duplicate": {key for key, count in counts.items() if count > 1},
        "empty": {key for key, label in entries if not label},
    }
    return [
        f"{problem} labels: {', '.join(sorted(keys))}"
        for problem, keys in problems.items()
        if keys
    ]


def main():
    errors = []
    for report in sorted((ROOT / "src").glob("*.prog.abap")):
        source = report.read_text(encoding="utf-8")
        metadata = ET.parse(report.with_suffix(".xml"))
        errors.extend(f"{report.name}: {error}" for error in check_selection_texts(source, metadata))
    if errors:
        raise SystemExit("\n".join(errors))
    print("Canonical program selection texts match report fields.")


if __name__ == "__main__":
    main()
